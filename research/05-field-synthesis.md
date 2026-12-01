# 05 — Field synthesis: what 259 public repos and ~340k lines say about Contactor

Date: 2026-12-01 (T-4 days to 2026-12-05 20:00 UTC). Replaces the group-pot proposal in research/04 §5 (already superseded by its correction).

## 0. Method and honest limits
- DoraHacks lists 236 BUIDLs and is WAF-blocked to scripts. We instead found **259 public GitHub repos whose README names the Omni Buildathon** (a few are templates/study notes, not entries; some entries have no public repo yet) via GitHub search, then read READMEs (4 agents) and first-party Solidity (8 agents). Per-slice notes: `research/field/`.
- **Coverage is partial and self-reported by the agents.** README slices: A, D read in full; B and C read the first ~20 / ~19 in full and the rest condensed. Code slices: g0, g1, g2, g5 claim every listed file; g3 ~7.0k/17.5k lines, g4 ~9.4k/22k, g6 ~11.9k/23.3k, g7 ~9.7k/22k (reactive contracts read, destination contracts/mocks mostly not). **No agent opened any test file.** Nothing was compiled or run. Treat "none found" as "none found in what was read".
- Agent quality scores are estimates, not judge scores. Entries are not yet submitted/final; the field can still change before Dec 5.

## 1. Bottom line
1. **Our lead concept is open ground.** Across all 12 slices, no repo tallies a user's own holdings across chains from events and acts on a percent-of-total rule. No repo trims on a heaviest chain.
2. **LP-range ("leaves range -> pull and park") is NOT safe.** Real, strong twins: araxis33/lp-guard (Reactive+Base mainnet), Itodo-S/rangekeeper, emmanuelist/ripcord, hari-hara-sudharsan/Insomniac, dev-doji/respool, bashir1738/cadra. Drop it as a lead.
3. **Judges will compare us to entries that sum state across chains**, so the difference must be stated up front: Hob (hobhq; household spend caps, TIGHT/FROZEN broadcast), Pocket Money (DrVelvetFog; shared budget, CCTP refill), Redoxwork/agent-budget-guard (combined spend, freeze all), kairos (levithefirst; target-weight rebalance, single chain, pooled vault), Till (bck-stack), Rulebook (zaikaman; custom rule programs, Unichain mainnet), Sluice/Lien (cross-chain state). Ours differs on: **balances not spend; percent-of-total rule; corrective trim on the heaviest chain; per-user rule set by the user's own transaction.**
4. **Crowded, avoid:** payday/savings splits (~14), price stop-loss/TP (~26+12), cron payments (~8), inheritance switches (~8), wallet-security sweeps (~8).
5. **The bar is high on craft/evidence.** Top entries ship: JUDGES.md with a 30-60 s path, read-only verifier script, evidence CSV/JSON of origin->react->callback rows, refusals shown on-chain, mutation + invariant tests, honest "what broke / limits", generated numbers, cost-per-day. Several top SIAFI entries (Steward, Rulebook, lp-guard, tripwire) have **mainnet** runs.

## 2. The trap nobody solves (our make-or-break correctness problem)
`Transfer` logs carry **deltas, not balances**. A tally started from zero gives wrong percentages. Also: the tally must be **value-normalised** (one entry summed raw amounts across different tokens and got nonsense), logs can arrive **duplicated/out of order**, and one log can match **two subscriptions** (in and out; self-transfers).
Design response (all from patterns already seen in the field):
- Seed: user's `setRule` tx on an origin-chain registry emits `RuleSet(user, tokens, bands)` plus a `Snapshot(user, token, balance)` per chain (constructor-style pinned seed as Reserve Circuit Breaker does).
- Apply deltas with `seen[keccak(chainId,txHash,logIndex)]` and a per-(chain,token) `(block<<64)|logIndex` watermark; never revert on malformed logs (emit `MalformedLog`).
- **Reconcile from the destination:** after every trim the vault emits an absolute `Holdings(user, token, balance)`; the RC overwrites its cache (Sluice `_onState` pattern) and exposes `resync()`. Drift is self-healing and measurable.
- Value in USD via a price input we control for the demo (mock/oracle events, or a real V2 `Sync`/Chainlink aggregator — subscribe to the **aggregator, not the proxy**). Be explicit in the README that testnet prices are demo feeds.

## 3. Re-scored candidates
| Concept | Collision | Personal/"keep running" | RSC load-bearing | 4-day risk | Verdict |
|---|---|---|---|---|---|
| **A. Cross-chain allocation contact (lead)** | none at code level; compared to Hob/Pocket Money/kairos/Rulebook (differentiate as above) | strong (my own bags across chains) | strong: no one chain sees the whole | medium: tally correctness, price source, fee float | **Recommend** |
| B. LP leaves range -> park | 6 strong twins | strong | medium | medium | Drop |
| C. Group pot / all-in (research/04 §5) | Pact (ESC), weak fit to "for yourself" | weak | strong | medium | Drop (fallback only) |
| D. Personal depeg exit (stablecoin holdings) | Reserve CB is issuer-side; pegshield/pegreflex are protocol-side | strong | medium | low | Backup option |
| E. Bridge-arrival action (forward/rebalance on arrival) | none seen | medium | strong | medium | Backup option |
| F. Health-factor top-up on chain A from funds on chain B | only a simulated OmniPulse claim; Rebound/Tandem are single-protocol | strong | strong | high (needs lending integration) | Stretch |
(Other gaps nobody covers: idle-cash yield routing, reward claim+compound, airdrop/vesting -> auto-diversify, stale-approval auto-revoke, ENS renewal, realised-gains ledger.)

## 4. What to build (candidate A), minimal full loop first
Contracts (4): `RuleRegistry` (origin chains: setRule/snapshot events, user-signed), `AllocationContact` (Lasna RC), `TrimVault` per chain (AbstractCallback; holds user's trim-able balance or acts via allowance — decide on day 1), mock tokens/price feed.
Rule: `(token, maxBps, bandMidBps, cooldown)`; trigger when token value / total value > maxBps; trim **to the band middle** (hysteresis, no flapping); act on the chain holding most of that token; `trimPending[user]` cleared by destination `Trimmed/Skipped`, with timeout; one trim in flight per user; cron only while pending; alert at `limit - largestSingleChainMove` (Hob's early-trip idea).
Day plan: **D1** faucet + 1-chain loop verified on Reactscan (Execution gate), registry + snapshot seed. **D2** 3-chain tally + dedupe/watermark + USD value + trim callback + Holdings reconcile. **D3** negative cases on-chain ("58%: no trim", cooldown, dust, stale), debt/float handling, `previewAllocation()` view, drill(), tests (invariant: tally == sum of mirrored balances; mutation if time). **D4** JUDGES.md + `check-live` script + evidence CSV + switchboard UI (3 chains' bars, rule, trim receipt) + video; 4 h buffer.
Safety must-haves (each seen failing in the field): **both** `onlyServiceProvider` and `onlyCallbackSender` on destination (gastank drain, paysplit); first payload arg `address(0)`; no revert in `react()`; callback gas >= 500k, start at 1M and measure (sources conflict: 300k failed for pool-touching callbacks, 250-300k worked for simple ones); `block.timestamp` not block counts on Base; keep a fee float separate from user funds (seed-canary drained its float into debt); expose `coverDebt()` + `debt()`/`fundedUntil()`; deploy order RC -> destination -> wire (no setter for callbackSender); Sourcify verify (v2 endpoint); `cast send --create` for RCs (forge script can't).

## 5. Steal list, ranked by value to us
1. Evidence & judge path: JUDGES.md 30-s path + copy-paste `cast call` reads (Heirloom, Pitstop, apeirs/tripwire); `check-live` PASS/FAIL (Heirloom, Steward); `evidence/triples.csv` (Heirloom); generated README numbers (kairos); claims table file:line -> test (Heirloom, Insomniac CLAIMS/REFUSALS).
2. Refusals on-chain: "ETH 58% -> no trim", cooldown, dust (Rangekeeper, SplitPilot, heyxyz11, Heirloom spoof refusal).
3. Latency: same-chain timestamp deltas, p50/p95 over many runs, table generated from CSV, on-chain latency record (kairos, faduuuu1, Insomniac).
4. Cost: REACT/day and `fundedUntil()` (silence-watch, Undying RC, Rangekeeper `cronActive()`).
5. Tryout: permissionless `arm()/skew()` so a judge can fire a loop with gas only (Insomniac, Ripcord).
6. Spoof/spam defence for Transfer tallies: token allowlist, zero-value/dust floor, spam brake, address-poisoning threat model (Heirloom, silence-watch); `opCode==3`, `data.length==32`.
7. Closed loop + resync (Sluice, Lien, Kairos, LeDenti) and CallbackFailure watch + gas-step retry (Rhenium, Tripwire/Saber1Y, Ledgerlock; ignore spoofed CallbackFailure).
8. UI: bars per chain, "what would my switchboard do?" view-function sliders (wwaterfall2027), `?mock=1` replay labelled simulated (apeirs), DEMO MODE without wallet (Flowlet); tightening instant, loosening explained first (Pocket Money).
9. Docs: "How this maps to the judging criteria" (imran8490, Lien), "What broke" + honest limits (Ankita, Heirloom, Arisan).
10. Ops: demo instance + production-settings instance left running (Heirloom); consider a small **mainnet** contact (Steward, Rulebook, lp-guard, tripwire, Ballast all have one).

## 6. Open items / decisions for Rafael
1. Approve candidate A (cross-chain allocation contact) as the first contact; fallback D or E.
2. Name: "allocation contact" is a working term only — not through the search-before-naming gate.
3. Mainnet stretch: yes/no (needs real funds and risk acceptance; not authorised).
4. DoraHacks Builds tab still needs a human browser pass for entries with no public repo.
5. Before building, open the test files of kairos, Insomniac, Lien, Hob and Till (no agent read tests) and verify the Omni lib remapping via the Reactive MCP `get_rc_template` (research/02 marks it UNVERIFIED).
