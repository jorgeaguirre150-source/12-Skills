# claude-cost-analyzer

> Audit your Anthropic Claude API spend in 60 seconds.
> Open source. MIT. No tracking. No signup.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Python 3.8+](https://img.shields.io/badge/python-3.8+-blue.svg)](https://www.python.org/)
[![Made by Jorge Aguirre](https://img.shields.io/badge/made_by-Jorge_Aguirre-7a9e7a)](https://linkedin.com/in/[your-handle])

---

## What it does

Drop your **Anthropic Console usage CSV export** and get an audit report identifying:

- 💰 **Cost breakdown** by model and endpoint
- 📊 **Cache hit rate** — and waste estimate if it's <60%
- 🎯 **Model right-sizing opportunities** — Opus used where Haiku works
- ⚡ **Batch API eligibility** — non-realtime workloads paying 50% extra
- 🚨 **Spend anomalies** — days where you got billed 3x+ the median
- 📈 **Estimated monthly waste** in absolute $ and %

Most teams running production Claude workloads find **30-60% reduction opportunities** on first audit.

---

## Quick start

```bash
# 1. Get your usage CSV
#    Anthropic Console → Settings → Usage → Export
#    (or use the included sample-data.csv to try the tool)

# 2. Run the analyzer
python analyze.py usage.csv

# 3. (optional) JSON output for piping/dashboards
python analyze.py usage.csv --format json --output report.json
```

No installation. Just Python 3.8+ and the standard library.

---

## Sample output

```
======================================================================
  claude-cost-analyzer · audit report
======================================================================

📊 Total spend analyzed:    $  4,237.18
💸 Estimated monthly waste: $  1,892.43  (44.7%)
📅 Annualized waste:        $ 22,709.16

─── COST BREAKDOWN BY MODEL ───
  claude-opus-4-5              $  2,450.82  ( 57.8%)  [ 14,200 req]
  claude-sonnet-4-5            $  1,180.36  ( 27.9%)  [ 42,800 req]
  claude-haiku-4-5             $    606.00  ( 14.3%)  [108,500 req]

─── FINDING #1 · PROMPT CACHING ───
  Current cache hit rate: 12.3%
  🚨 CRITICAL: Cache hit rate <30%. Most teams hit 60-80% after optimization.
     Potential monthly savings: $1,247.50
     Action: Add cache_control to repetitive system prompts.

─── FINDING #2 · BATCH API ELIGIBILITY ───
  Non-batched cost: 89.4% of spend
  🚨 OPPORTUNITY: Most workloads are not using batch API.
     IF all eligible workloads moved to batch: $642.18/mo savings
     Action: Identify non-realtime calls (reports, daily jobs, embeddings).

─── FINDING #3 · MODEL RIGHT-SIZING ───
  ⚠️  Opus used for 3,200 short-output requests
     Cost flagged: $812.40
     IF switched to Haiku for these: $782.75/mo savings
     Action: Build eval set, test Haiku quality on flagged workloads.

─── NEXT STEPS ───
  1. Enable cache_control on top 3 most-used system prompts
  2. Migrate non-realtime workloads to batch API
  3. Build a 50-prompt eval set to test cheaper models safely
  4. Set spend guardrails: daily caps + Slack alerts at 50/80/100%
```

---

## CSV format expected

Anthropic Console export currently provides these fields:

| Column | Type | Notes |
|---|---|---|
| `date` | YYYY-MM-DD | UTC day |
| `model` | string | e.g. `claude-opus-4-5`, `claude-haiku-4-5` |
| `input_tokens` | int | Non-cached input |
| `output_tokens` | int | Generated tokens |
| `cache_creation_tokens` | int | Tokens that created cache entries |
| `cache_read_tokens` | int | Tokens served from cache (5-min TTL) |
| `requests` | int | API calls in that bucket |
| `batch` | yes/no | Whether the call used Batch API |

If your export differs slightly, adjust `load_csv()` in `analyze.py`.

---

## What this tool DOES catch

Pattern-level findings that don't require seeing your prompts:

- ✅ Low cache hit rate (system prompt not reused properly)
- ✅ Expensive model used for short / simple tasks
- ✅ Batch-eligible workloads paying full price
- ✅ Daily spend anomalies (bugs, runaway loops)
- ✅ Cost concentration by model

## What this tool does NOT catch

Prompt-level and architecture-level findings that need a human review:

- ❌ Specific prompt verbosity (3k tokens where 800 would do)
- ❌ Context window growth patterns in long conversations
- ❌ Multi-tenant cost attribution
- ❌ Fallback / hedging strategy gaps
- ❌ Specific eval design for your use case
- ❌ Architectural changes (router, queue, cache layer)

For those, you need a deeper audit. See [Author services](#author-services) below.

---

## Why this exists

I'm a Senior Cloud Architect specialized in FinOps for cloud + AI infrastructure.

Auditing LLM bills manually is repetitive — the same patterns show up in 9 of 10 audits.
So I packaged the pattern detection into a tool anyone can run.

If the tool flags significant waste in your bill, you have two paths:
1. **Fix it yourself** — every finding includes the action to take
2. **Hire someone** — for the deeper findings the tool doesn't catch

I'd rather give the basic audit away free and earn trust than gatekeep it.

---

## Pricing accuracy disclaimer

Pricing tables in `analyze.py` reflect public Anthropic pricing as of 2025-2026.
Anthropic adjusts pricing periodically. Verify with `anthropic.com/pricing`
before relying on absolute $ values.

Patterns and ratios remain accurate even when absolute prices shift.

---

## Author services

If your bill is > $1.5k/mo and the tool flagged real waste, you might want
a deeper audit:

**Fiverr Gig**: AI Bill Optimization
[`fiverr.com/[your-handle]`](https://fiverr.com/[your-handle])

Tiers from $200 (bills <$3k/mo) to $1,200 (bills >$15k/mo).
Includes: PDF report + Loom walkthrough + 30-60 min call + 30 days Q&A.

**Deep dive audit**: €4,500 fixed price, 5-7 days delivery.
For bills >$15k/mo or multi-cloud (Claude + GPT + others).
Guarantee: 4x savings identified or 50% refund.
[Book discovery call](https://calendly.com/[your-handle]/cloud-audit-discovery)

**Anthropic Service Partner candidate** · application in review.

---

## Contributing

PRs welcome. Areas where help is most valuable:

- [ ] OpenAI usage CSV support (similar tool, parallel format)
- [ ] HTML/PDF report generation
- [ ] Dashboard mode (multi-month trends)
- [ ] Integration with LiteLLM cost callbacks
- [ ] OpenTelemetry exporter for cost spans

Open an issue or PR.

---

## License

MIT · use it however you want, no attribution required (but appreciated).

---

## Stay in touch

If this tool saved you money or helped you understand your bill:

- ⭐ Star this repo (it helps others find it)
- 📧 [Newsletter "Cloud Cost Files"](https://[your-handle].beehiiv.com/) — weekly, free
- 💼 [LinkedIn Jorge Aguirre](https://linkedin.com/in/[your-handle]) — AI + Cloud FinOps content

— Jorge
