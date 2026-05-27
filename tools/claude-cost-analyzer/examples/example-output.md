# Example Output

This is what `python analyze.py sample-data.csv` produces with the included sample data.

```
======================================================================
  claude-cost-analyzer · audit report
======================================================================

📊 Total spend analyzed:    $  1,154.30
💸 Estimated monthly waste: $    387.82  (33.6%)
📅 Annualized waste:        $  4,653.84

─── COST BREAKDOWN BY MODEL ───
  claude-opus-4-5              $    853.40  ( 73.9%)  [ 11,440 req]
  claude-sonnet-4-5            $    192.55  ( 16.7%)  [ 12,981 req]
  claude-haiku-4-5             $    108.35  (  9.4%)  [ 32,705 req]

─── FINDING #1 · PROMPT CACHING ───
  Current cache hit rate: 3.7%
  🚨 CRITICAL: Cache hit rate <30%. Most teams hit 60-80% after optimization.
     Potential monthly savings: $284.50
     Action: Add cache_control to repetitive system prompts.

─── FINDING #2 · BATCH API ELIGIBILITY ───
  Non-batched cost: 94.2% of spend
  🚨 OPPORTUNITY: Most workloads are not using batch API.
     IF all eligible workloads moved to batch: $54.30/mo savings
     Action: Identify non-realtime calls (reports, daily jobs, embeddings).

─── FINDING #3 · MODEL RIGHT-SIZING ───
  ⚠️  Opus used for 8,200 short-output requests
     Cost flagged: $583.20
     IF switched to Haiku for these: $49.02/mo savings
     Action: Build eval set, test Haiku quality on flagged workloads.

─── FINDING #4 · SPEND ANOMALIES ───
  🚨 2026-04-06: $583.20 (>3x median daily spend)
     Action: Investigate. Possible bug, loop, or unexpected feature launch.

─── SUMMARY · POTENTIAL IMPACT ───
  Monthly savings opportunity:    $387.82
  Annualized:                     $4,653.84

─── NEXT STEPS ───
  1. Enable cache_control on top 3 most-used system prompts
  2. Migrate non-realtime workloads to batch API
  3. Build a 50-prompt eval set to test cheaper models safely
  4. Set spend guardrails: daily caps + Slack alerts at 50/80/100%

─── WANT A DEEPER AUDIT? ───
  This tool catches the top patterns. A human audit finds:
  - Prompt-level optimization opportunities
  - Context window growth patterns
  - Architecture-level changes (router, fallback, hedging)
  - Multi-tenant cost attribution

  Jorge Aguirre · Senior Cloud + AI Architect
  Audit service: github.com/[your-handle]/claude-cost-analyzer
  Contact: [your-email] · LinkedIn: [your-linkedin]

======================================================================
```

---

## What the output tells you

Reading the example above, the company has:

| Finding | Pattern detected | Action |
|---|---|---|
| Cache hit rate 3.7% | System prompts are NOT being cached. They're paying full input cost on every call. | Add `cache_control` parameter to repetitive system prompts. |
| 94% non-batched | Almost no batch API usage. If any workload is non-realtime (reports, embeddings, summaries) it's overpaying 50%. | Identify daily/scheduled jobs and migrate to Batch API. |
| Opus for 8,200 short outputs | Opus 4.5 used for tasks where the average output is <200 tokens. Likely tagging, classification, simple extraction. | Build eval set; if Haiku passes quality bar, switch and save 90%+ on those calls. |
| Apr 6 anomaly | Daily spend was 20x median that day. Possible bug, runaway loop, or unexpected traffic. | Investigate logs of that date. Add spend guardrails to prevent recurrence. |

---

## What the tool can't see (and why a human audit costs $$$)

The tool catches PATTERN-level issues. It cannot see:

1. **Your actual prompts** — so it can't tell you that your 3kb system prompt could be 800 bytes.
2. **Your conversation flow** — it can't detect that you're sending full transcripts on every turn instead of summaries.
3. **Your quality bar** — switching to Haiku might be fine for you, or might break your product. Only evals tell you.
4. **Your architecture** — maybe you need a router, a fallback chain, or a cache layer between the LLM and your app.
5. **Your business context** — maybe Opus IS the right call because the output quality drives revenue.

For those, you need a human review of code + prompts + product + business model.

That's the gap between this free tool ($0) and a proper audit ($200-$4,500).

---

## Try it yourself

```bash
git clone https://github.com/[your-handle]/claude-cost-analyzer.git
cd claude-cost-analyzer

# Run with sample data
python analyze.py sample-data.csv

# Run with your data (export from Anthropic Console)
python analyze.py your-usage.csv

# JSON output (for piping to other tools)
python analyze.py your-usage.csv --format json
```

---

## Share your savings

If this tool helped you find waste in your bill, I'd love to hear:

- ⭐ Star the repo (helps others find it)
- 💬 Open an issue with your story (anonymized)
- 📧 [Newsletter signup](https://[your-handle].beehiiv.com/) — weekly tips on cloud + AI cost optimization

— Jorge
