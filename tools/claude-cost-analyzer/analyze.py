"""
claude-cost-analyzer · Audit your Anthropic Claude API spend in 60 seconds.

Drop your Anthropic Console usage export (CSV) and get:
- Cost breakdown by model + endpoint
- Cache hit rate (and waste estimate if low)
- Model right-sizing recommendations (Opus where Haiku works)
- Batch API eligibility (and savings if migrated)
- Anomaly detection (sudden spikes)
- Estimated 30-day waste in $ and %

Author: Jorge Aguirre · github.com/[your-handle]
License: MIT
"""

import argparse
import csv
import json
import os
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path

# ─── PRICING (USD per 1M tokens, as of 2025-2026) ──────────────
# Source: anthropic.com/pricing (verify before relying on absolute values)
PRICING = {
    "claude-opus-4-5":   {"input": 15.00, "output": 75.00, "cache_write": 18.75, "cache_read": 1.50},
    "claude-opus-4":     {"input": 15.00, "output": 75.00, "cache_write": 18.75, "cache_read": 1.50},
    "claude-sonnet-4-5": {"input":  3.00, "output": 15.00, "cache_write":  3.75, "cache_read": 0.30},
    "claude-sonnet-4":   {"input":  3.00, "output": 15.00, "cache_write":  3.75, "cache_read": 0.30},
    "claude-haiku-4-5":  {"input":  1.00, "output":  5.00, "cache_write":  1.25, "cache_read": 0.10},
    "claude-haiku-4":    {"input":  0.80, "output":  4.00, "cache_write":  1.00, "cache_read": 0.08},
    "claude-3-opus":     {"input": 15.00, "output": 75.00, "cache_write": 18.75, "cache_read": 1.50},
    "claude-3-5-sonnet": {"input":  3.00, "output": 15.00, "cache_write":  3.75, "cache_read": 0.30},
    "claude-3-5-haiku":  {"input":  1.00, "output":  5.00, "cache_write":  1.25, "cache_read": 0.10},
    "claude-3-haiku":    {"input":  0.25, "output":  1.25, "cache_write":  0.30, "cache_read": 0.03},
}

BATCH_DISCOUNT = 0.50  # Anthropic batch API: 50% off

# ─── HELPERS ─────────────────────────────────────────────────


def load_csv(path):
    """
    Expected CSV columns (Anthropic Console export format):
    date, model, input_tokens, output_tokens, cache_creation_tokens,
    cache_read_tokens, requests, batch (yes/no)
    """
    rows = []
    with open(path, "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            # Cast numeric fields
            for k in ["input_tokens", "output_tokens", "cache_creation_tokens",
                      "cache_read_tokens", "requests"]:
                row[k] = int(row.get(k, 0) or 0)
            row["batch"] = (row.get("batch", "no").lower() == "yes")
            rows.append(row)
    return rows


def calc_row_cost(row):
    """Calculate cost in USD for a single row."""
    model = row.get("model", "").lower()
    if model not in PRICING:
        # Unknown model → use sonnet pricing as conservative estimate
        p = PRICING["claude-sonnet-4-5"]
    else:
        p = PRICING[model]

    input_cost = (row["input_tokens"] / 1_000_000) * p["input"]
    output_cost = (row["output_tokens"] / 1_000_000) * p["output"]
    cache_w = (row["cache_creation_tokens"] / 1_000_000) * p["cache_write"]
    cache_r = (row["cache_read_tokens"] / 1_000_000) * p["cache_read"]

    total = input_cost + output_cost + cache_w + cache_r
    if row["batch"]:
        total *= (1 - BATCH_DISCOUNT)
    return total


# ─── ANALYZERS ───────────────────────────────────────────────


def cost_by_model(rows):
    agg = defaultdict(lambda: {"cost": 0.0, "requests": 0, "input_tokens": 0,
                                "output_tokens": 0, "cache_read": 0, "cache_create": 0})
    for r in rows:
        m = r["model"]
        agg[m]["cost"] += calc_row_cost(r)
        agg[m]["requests"] += r["requests"]
        agg[m]["input_tokens"] += r["input_tokens"]
        agg[m]["output_tokens"] += r["output_tokens"]
        agg[m]["cache_read"] += r["cache_read_tokens"]
        agg[m]["cache_create"] += r["cache_creation_tokens"]
    return dict(agg)


def cache_hit_rate(rows):
    """% of input tokens that came from cache reads."""
    total_input = sum(r["input_tokens"] for r in rows)
    total_cached = sum(r["cache_read_tokens"] for r in rows)
    if total_input + total_cached == 0:
        return 0.0
    return (total_cached / (total_input + total_cached)) * 100


def batch_eligibility(rows):
    """% of cost that's currently NOT batched but could be."""
    non_batched_cost = sum(calc_row_cost(r) for r in rows if not r["batch"])
    total_cost = sum(calc_row_cost(r) for r in rows)
    if total_cost == 0:
        return 0.0, 0.0
    return (non_batched_cost / total_cost) * 100, non_batched_cost * BATCH_DISCOUNT


def opus_for_simple_tasks(rows):
    """Flag Opus usage on rows with short outputs (likely simple tasks)."""
    flagged_cost = 0.0
    flagged_requests = 0
    for r in rows:
        if "opus" in r["model"].lower():
            avg_output = r["output_tokens"] / max(1, r["requests"])
            if avg_output < 200:  # heuristic: <200 tokens output = likely simple task
                flagged_cost += calc_row_cost(r)
                flagged_requests += r["requests"]
    # Approximate savings if switched to Haiku
    haiku_p = PRICING["claude-haiku-4-5"]
    opus_p = PRICING["claude-opus-4-5"]
    haiku_ratio = (haiku_p["input"] + haiku_p["output"]) / (opus_p["input"] + opus_p["output"])
    potential_savings = flagged_cost * (1 - haiku_ratio)
    return flagged_cost, flagged_requests, potential_savings


def detect_anomalies(rows):
    """Days where daily spend is >3x the median."""
    daily = defaultdict(float)
    for r in rows:
        daily[r["date"]] += calc_row_cost(r)
    if not daily:
        return []
    values = sorted(daily.values())
    median = values[len(values) // 2]
    threshold = median * 3
    return [(d, c) for d, c in sorted(daily.items()) if c > threshold and c > 5]


# ─── REPORT GENERATION ───────────────────────────────────────


def generate_report(rows, output_format="text"):
    total_cost = sum(calc_row_cost(r) for r in rows)
    by_model = cost_by_model(rows)
    cache_pct = cache_hit_rate(rows)
    batch_uncovered_pct, batch_savings = batch_eligibility(rows)
    opus_flagged_cost, opus_flagged_reqs, opus_savings = opus_for_simple_tasks(rows)
    anomalies = detect_anomalies(rows)

    # ─── WASTE ESTIMATE ──────────────────────────────────────
    cache_potential_savings = 0.0
    if cache_pct < 50:
        # Estimate: if cache was at 80% instead, savings on input tokens
        # would be ~80% of input portion of cost
        input_portion = sum(
            (r["input_tokens"] / 1_000_000) * PRICING.get(
                r["model"].lower(), PRICING["claude-sonnet-4-5"]
            )["input"] for r in rows
        )
        # Naive: at 80% cache vs current, savings ≈ input_portion × (0.8 - cache_pct/100) × 0.9
        if cache_pct < 80:
            cache_potential_savings = input_portion * ((80 - cache_pct) / 100) * 0.9

    total_waste = cache_potential_savings + batch_savings + opus_savings
    waste_pct = (total_waste / total_cost * 100) if total_cost > 0 else 0

    if output_format == "json":
        return {
            "summary": {
                "total_cost_usd": round(total_cost, 2),
                "estimated_waste_usd": round(total_waste, 2),
                "waste_pct": round(waste_pct, 1),
            },
            "by_model": {m: {"cost": round(d["cost"], 2), "requests": d["requests"]}
                         for m, d in by_model.items()},
            "cache_hit_rate_pct": round(cache_pct, 1),
            "batch_eligibility": {
                "uncovered_cost_pct": round(batch_uncovered_pct, 1),
                "potential_savings_usd": round(batch_savings, 2),
            },
            "opus_for_simple_tasks": {
                "flagged_cost_usd": round(opus_flagged_cost, 2),
                "flagged_requests": opus_flagged_reqs,
                "potential_savings_usd": round(opus_savings, 2),
            },
            "anomalies": [{"date": d, "cost_usd": round(c, 2)} for d, c in anomalies],
        }

    # Text output
    lines = []
    lines.append("=" * 70)
    lines.append("  claude-cost-analyzer · audit report")
    lines.append("=" * 70)
    lines.append("")
    lines.append(f"📊 Total spend analyzed:    ${total_cost:>10,.2f}")
    lines.append(f"💸 Estimated monthly waste: ${total_waste:>10,.2f}  ({waste_pct:.1f}%)")
    lines.append(f"📅 Annualized waste:        ${total_waste * 12:>10,.2f}")
    lines.append("")
    lines.append("─── COST BREAKDOWN BY MODEL ───")
    for m, d in sorted(by_model.items(), key=lambda x: -x[1]["cost"]):
        pct = (d["cost"] / total_cost * 100) if total_cost > 0 else 0
        lines.append(f"  {m:<28} ${d['cost']:>10,.2f}  ({pct:5.1f}%)  [{d['requests']:>7,} req]")
    lines.append("")

    lines.append("─── FINDING #1 · PROMPT CACHING ───")
    lines.append(f"  Current cache hit rate: {cache_pct:.1f}%")
    if cache_pct < 30:
        lines.append("  🚨 CRITICAL: Cache hit rate <30%. Most teams hit 60-80% after optimization.")
        lines.append(f"     Potential monthly savings: ${cache_potential_savings:,.2f}")
        lines.append("     Action: Add cache_control to repetitive system prompts.")
    elif cache_pct < 60:
        lines.append("  ⚠️  WARNING: Cache hit rate could be higher.")
        lines.append(f"     Potential monthly savings: ${cache_potential_savings:,.2f}")
        lines.append("     Action: Review which system prompts are not cached.")
    else:
        lines.append("  ✅ GOOD: Cache hit rate is healthy.")
    lines.append("")

    lines.append("─── FINDING #2 · BATCH API ELIGIBILITY ───")
    lines.append(f"  Non-batched cost: {batch_uncovered_pct:.1f}% of spend")
    if batch_uncovered_pct > 30:
        lines.append("  🚨 OPPORTUNITY: Most workloads are not using batch API.")
        lines.append(f"     IF all eligible workloads moved to batch: ${batch_savings:,.2f}/mo savings")
        lines.append("     Action: Identify non-realtime calls (reports, daily jobs, embeddings).")
    else:
        lines.append("  ✅ GOOD: Batch coverage looks reasonable.")
    lines.append("")

    lines.append("─── FINDING #3 · MODEL RIGHT-SIZING ───")
    if opus_flagged_requests > 0:
        lines.append(f"  ⚠️  Opus used for {opus_flagged_requests:,} short-output requests")
        lines.append(f"     Cost flagged: ${opus_flagged_cost:,.2f}")
        lines.append(f"     IF switched to Haiku for these: ${opus_savings:,.2f}/mo savings")
        lines.append("     Action: Build eval set, test Haiku quality on flagged workloads.")
    else:
        lines.append("  ✅ GOOD: No obvious Opus-for-simple-task patterns.")
    lines.append("")

    if anomalies:
        lines.append("─── FINDING #4 · SPEND ANOMALIES ───")
        for d, c in anomalies:
            lines.append(f"  🚨 {d}: ${c:,.2f} (>3x median daily spend)")
        lines.append("     Action: Investigate. Possible bug, loop, or unexpected feature launch.")
        lines.append("")

    lines.append("─── SUMMARY · POTENTIAL IMPACT ───")
    lines.append(f"  Monthly savings opportunity:    ${total_waste:,.2f}")
    lines.append(f"  Annualized:                     ${total_waste * 12:,.2f}")
    lines.append("")
    lines.append("─── NEXT STEPS ───")
    lines.append("  1. Enable cache_control on top 3 most-used system prompts")
    lines.append("  2. Migrate non-realtime workloads to batch API")
    lines.append("  3. Build a 50-prompt eval set to test cheaper models safely")
    lines.append("  4. Set spend guardrails: daily caps + Slack alerts at 50/80/100%")
    lines.append("")
    lines.append("─── WANT A DEEPER AUDIT? ───")
    lines.append("  This tool catches the top patterns. A human audit finds:")
    lines.append("  - Prompt-level optimization opportunities")
    lines.append("  - Context window growth patterns")
    lines.append("  - Architecture-level changes (router, fallback, hedging)")
    lines.append("  - Multi-tenant cost attribution")
    lines.append("")
    lines.append("  Jorge Aguirre · Senior Cloud + AI Architect")
    lines.append("  Audit service: github.com/[your-handle]/claude-cost-analyzer")
    lines.append("  Contact: [your-email] · LinkedIn: [your-linkedin]")
    lines.append("")
    lines.append("=" * 70)
    return "\n".join(lines)


# ─── CLI ─────────────────────────────────────────────────────


def main():
    parser = argparse.ArgumentParser(
        description="Audit your Anthropic Claude API spend.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python analyze.py usage.csv
  python analyze.py usage.csv --format json
  python analyze.py usage.csv --output report.txt

Get sample data:
  Anthropic Console → Settings → Usage → Export CSV
  Or use the included sample-data.csv to test the tool.
""",
    )
    parser.add_argument("csv_path", help="Path to Anthropic Console usage CSV export")
    parser.add_argument("--format", choices=["text", "json"], default="text",
                        help="Output format (default: text)")
    parser.add_argument("--output", "-o", help="Write report to file instead of stdout")
    args = parser.parse_args()

    if not Path(args.csv_path).exists():
        print(f"Error: CSV file not found: {args.csv_path}", file=sys.stderr)
        sys.exit(1)

    rows = load_csv(args.csv_path)
    if not rows:
        print("Error: CSV is empty or unreadable.", file=sys.stderr)
        sys.exit(1)

    report = generate_report(rows, output_format=args.format)

    if args.format == "json":
        report_str = json.dumps(report, indent=2)
    else:
        report_str = report

    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            f.write(report_str)
        print(f"Report written to: {args.output}")
    else:
        print(report_str)


if __name__ == "__main__":
    main()
