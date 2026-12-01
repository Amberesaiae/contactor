# 01 — Hackathon facts + BUIDL census
Verified from live DoraHacks pages, 2026-12-01 ~02:12-02:14 GMT (cloud browser, Env 1).
Pages: /build, /detail, /tracks, /announcements, /hackers, bare slug (redirects to /build).
Source: https://dorahacks.io/hackathon/reactive-omni-buildathon/

## Hard facts
- Title: Reactive Omni Buildathon. Organiser: Reactive Network. Virtual. No sponsors/partners list shown — Reactive-funded/judged alone (corroborated by blog research in 03).
- Timeline (UTC, as shown): Pre-registration 2026-11-04 12:00 · Submission opens 2026-11-05 12:00 · **Deadline 2026-12-05 20:00 UTC** (= 20:00 GMT same day, Accra). Page showed "4 days left" on 2026-12-01.
- No judging period or winner-announcement date shown. No winner tab exists. Announcements tab empty.
- Prize pool: **$5,500 USD, paid in REACT**.
  - Every Second Counts: 1st $2,000, runner-up $250
  - Set It and Forget It: 1st $2,000, runner-up $250
  - Reactive Meets AI: 1st $1,000 (no runner-up)
- Judges: Reactive team; guest judges TBA, none named.

## Tracks (paraphrased briefs; full text on /tracks)
1. **Every Second Counts** — time-sensitive DeFi on Unichain Sepolia and/or Base Sepolia (+ Ethereum Sepolia as origin). Reactive contract on Lasna watches origin events, callbacks in seconds. Must work with no off-chain keeper/bot/relayer. Brief ideas: stop-loss/take-profit, liquidation guard, cross-chain arbitrage, liquidity rebalancer.
2. **Set It and Forget It** — CORRECTED 2026-12-01 from the live /tracks page and the organiser blog (the earlier paraphrase listed payday splitter / savings skim / recurring payment / low-balance refill; those ideas are NOT on the official page). Official: "Build something useful for yourself, on any supported chain … build a reactive contract that solves a problem for you. Latency matters less here than usefulness." Ideas: a portfolio tracker; an alert when a liquidity position hits a price; custom rebalancing rules; an automation nobody's thought of yet. Looking for: a tool you'd actually keep running; a clear personal purpose; a creative take on event-driven logic. Blog test: "is this something you'd actually leave running?"
3. **Reactive Meets AI** — neural net + reactive contract. Model must actually do work (called from app or deployed accessibly); contract remains the enforcer/boss, model advises/scores.

## Judging — 1 to 5, four equally weighted criteria
- **Execution** (gate): on-chain reactive txs + callbacks must be shown; entries without them aren't scored further.
- **Integration**: reactive contract does real work, not bolted on (per-track definition).
- **Usefulness**: solves a problem real users have.
- **Craft**: readable code, working demo, followable docs.

## Submission requirements
- Sidebar: GitHub/Gitlab/Bitbucket link required; demo video required.
- Submit with: public repo link, deployed contract addresses, tx hashes showing the full loop (origin event → callback), demo video **under 3 minutes**.
- Ground rules: repo public/open-source by submission; built during the event (prior work only as dependency); on Base Sepolia use timestamps not block counts (200ms blocks).
- BUIDL form fields beyond this could NOT be verified — Submit Build redirects to login; not signed in. UNVERIFIED: exact form fields.

## Census — the field is CROWDED
- **Builds 236 · Hackers 503** (tab counts, 2026-12-01). First page = 24 cards (load-more pagination); full 236 not individually read — sample below is page 1, in order shown.
- Page-1 sample by track: Set It and Forget It 11/24, Every Second Counts 7/24, Reactive Meets AI 6/24.

Page-1 entries: Ruleline (AI, plain-language rules → cross-chain actions), MeowGuard (ESC, cross-chain price guard), PayYourself (SIAFI, 20% savings skim), AutoPay (SIAFI, recurring, Cron100), AutoSplit (SIAFI, payment splits), Dwindle (ESC), NeuralGuard (AI, in-contract NN flags drain-like transfers), Ripcord (ESC, Uniswap v4 stop-loss/take-profit), Proviso Reactive (SIAFI, Morpho vault exit on governance change), SeatRelay (SIAFI, waitlist auto-admit), Payday Splitter ×2 separate BUIDLs same name (SIAFI), PulseGuard (ESC), PaydaySplit (SIAFI, income waterfall), LowWater Refill (SIAFI), Parallax (ESC, Base→Unichain arb), BasisGuard (ESC, basis/liquidation sentinel), DAO Autopilot (AI), Stop-Loss Sentinel (ESC), Heirloom (SIAFI, dead man's switch), Reactive Circuit-Breaker with AI verdict (AI), MandateForge (AI), Antibody Guard (AI), Rangekeeper (SIAFI, Uniswap v3 range keeper).

## Clusters / saturation (from page-1 sample + track briefs)
- **Payday/savings splitters: saturated.** At least 4 near-identical entries on page 1 alone (PayYourself, Payday Splitter ×2, PaydaySplit, AutoSplit adjacent). This is the brief's own example idea — the field copied it.
- **Stop-loss / liquidation guards: saturated.** Ripcord, Stop-Loss Sentinel, MeowGuard, PulseGuard, BasisGuard — again the brief's example ideas, heavily cloned.
- **AI guards/circuit-breakers: forming cluster** (NeuralGuard, Circuit-Breaker, Antibody Guard).
- Gaps visible in sample: non-DeFi personal automations beyond money-splitting (SeatRelay, Heirloom stand out precisely because they aren't finance clones); cross-chain *non-price* events; anything consumer-facing with real product polish.
- Strength read: most page-1 descriptions are generic one-liners; differentiation will come from a verifiable full loop + a specific, non-brief-example use case. Depth check on strongest individual BUIDLs still owed in Phase 2 (read their own pages/repos before ideation finalises).
