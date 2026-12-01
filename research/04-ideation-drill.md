# 04 — Ideation drill: what should Contactor's first contact be?

> **CORRECTION (2026-12-01, after re-reading the official /tracks page and the organiser blog word for word):**
> Set It and Forget It is about **you, the crypto holder, and your own on-chain money and positions**. It is not about
> business, and not about coordinating a group. The official wording is "build something useful **for yourself**",
> "solves a problem **for you**", "a clear **personal** purpose", "is this something **you'd** actually leave running?".
> The official example ideas are a **portfolio tracker**, an **LP position price alert**, and **custom rebalancing rules**.
> research/01's list (payday splitter, savings skim, recurring payment, refill) was a wrong paraphrase, now fixed.
> **Effect on §5:** the group pot (rent, gifts) depends on other people taking part, so it fits "for yourself" and
> "you'd leave it running" weakly. Its strength, closing on a *combination* of events instead of one, still holds,
> but it should be pointed at the user's **own portfolio across chains**. §5 is superseded until a re-run; see §7.

Date: 2026-12-01 · Deadline: 2026-12-05 20:00 UTC (~4 days) · Track: Set It and Forget It
Inputs: PLAN.md, research/01–03, and a fresh field sweep through public GitHub repos and dev.to posts.
DoraHacks itself is still behind an AWS WAF "Human Verification" wall (HTTP 405 to scripted fetches), so the field
below is what's visible on GitHub, not all 236 BUIDLs.

---

## 0. The headline finding: the planned first contact is already taken

The README's first contact is *"money lands in a watched wallet on Base Sepolia → a pre-set payment fires on Unichain
Sepolia."* At least two **strong, finished** entries in our own track already ship that loop:

| Entry | What it ships | Why it beats a 4-day build of the same thing |
|---|---|---|
| **Steward** (Alpha-Hackathon-Grinding-Society/steward) | Paycheck lands → % moves to vault; vesting auto-claim; cross-chain dead-man's switch | **Running on Base mainnet since 2026-11-26 on real income**, live app, JUDGES.md, `check-live` script, measured cost per day (~1.3 REACT), 3-hash tables for every rule, plus an address-poisoning negative test |
| **Proceeds Auto-Forward** (gmlokie) | Sale or transfer lands in a hot wallet → forwarded to cold wallet, on Sepolia and Base | Two origin chains, 4 subscriptions, dedupe, min-amount skip, 2:50 demo video already made |

Add the page-1 cluster (PayYourself, AutoPay, AutoSplit, Payday Splitter ×2, PaydaySplit, LowWater Refill) and
"inbound money triggers outbound money" is the most crowded idea in the track. **Taking this to judges four days
late would land us in the middle of that cluster.** The name, brand and switchboard framing hold up. The *first contact*
has to change.

## 1. What judges score (verbatim cues from /tracks and /detail)

- Gate: **Execution**. Reactive txs and their callbacks must be on-chain, or the entry isn't scored further.
- **Integration**: "Does the reactive contract do real work, or is it bolted on?"
- **Usefulness**: "Does it solve a problem real users have?"
- **Craft**: readable code, working demo, followable docs.
- Set It and Forget It's own cues: **"A tool you'd actually keep running"**, **"A clear personal purpose"**,
  **"A creative take on event-driven logic"**, and the brief's open slot: *"An automation nobody's thought of yet."*

Kill gates applied to every idea below:
1. **Collision**: is a visible entry already doing it well?
2. **Personal**: would one person or a small group really leave it running?
3. **Load-bearing RSC**: does it need Reactive's statefulness across chains, or would one contract on one chain do?
4. **4-day buildable**: one tight loop by day 2, with the rest as polish.
5. **Legible in <3 min**: can a judge see the "aha" with two or three tx hashes?

## 2. Field map: what's taken (GitHub-visible, 2026-12-01)

| Mechanism | Taken by |
|---|---|
| Inbound money → split / save / forward | Steward, Proceeds Auto-Forward, PayYourself, AutoSplit, Payday Splitter ×2, PaydaySplit |
| Recurring payment on a cron | AutoPay (Cron100), 2024 winner Crypto AutoPay, NFT SUB |
| Silence → release (dead-man's switch) | Heirloom (edycutjong, 169 tests, dev.to write-up), Steward's Guardian |
| Burner → cold sweep, gasless | SAPU-REACTIVE |
| Drain / velocity freeze on a treasury | Reactive Sentinel Omni, NeuralGuard, Antibody Guard |
| Low-balance refill | LowWater Refill, Reactivate (2025 winner) |
| Stop-loss / take-profit | Ripcord, OmniStop, Reactive Guard, Stop-Loss Sentinel, MeowGuard, Sentinel (AI) |
| Two-party cross-chain settlement | **Pact** (PhiBao, ESC track): both legs release or both refund |
| Withdrawal queue / LVR fee / arb / bridge guard | Instant Withdrawal Queue, queue-vault, FeeReflex, SUBSECOND, Ledgerlock |
| Waitlist auto-admit / Morpho exit / range keeper | SeatRelay, Proviso, Rangekeeper |

**Open ground:** automations among *several people* (everything above serves one wallet or two counterparties),
and contacts that close on a **combination** of signals instead of one event.

## 3. Divergent slate: twelve contacts, generated from how a real contactor works

The brand already commits us to the electrical device, so the drill mined that device's real wiring patterns for
event logic. Each one is a different way a circuit can close.

| # | Wiring pattern | Contact (personal use) | Collision | Personal | RSC load-bearing | 4-day | Legible | Verdict |
|---|---|---|---|---|---|---|---|---|
| 1 | Normally-open, single coil | Money lands → payment fires (current plan) | ✗ Steward, Proceeds, 6+ | ✓ | ~ | ✓ | ✓ | **KILL**: collided |
| 2 | **Coils in series (AND / two-hand control)** | **Group pot: nobody's money moves until everyone's is in, across chains, then it pays out by itself; deadline missed → everyone refunded** | ~ Pact is a 2-party trade (other track) | ✓ rent, gifts, trips | ✓✓ state across N chains, multi-destination callbacks, cron | ✓ | ✓ | **SURVIVES** |
| 3 | Normally-closed (opens on silence) | Pay a freelancer only while their delivery signals keep arriving | ~ silence logic reads as Heirloom | ~ | ✓ | ✓ | ~ needs waiting on camera | Hold |
| 4 | Normally-closed | Dead-man's switch | ✗ Heirloom, Steward | | | | | **KILL** |
| 5 | Interlock (A blocks B) | Cross-chain weekly budget: once spend hits X anywhere, the other contacts lock | ~ Sentinel velocity freeze | ✓ | ✓ | ~ | ~ | Hold |
| 6 | Latching relay | Arm once, stays armed after firing until you reset it | not a use case on its own | | | | | Becomes a **feature** of #2 (monthly re-arm) |
| 7 | On-delay timer | Debounce: act only if a condition holds for T | thin use case | ~ | ✓ | ✓ | ✗ | KILL |
| 8 | Overload relay (cumulative) | Fire when inflows across all chains add up to a goal | ~ savings cluster | ✓ | ✓ | ✓ | ✓ | Becomes a **feature** of #2 (pot target) |
| 9 | Cascade (one contact's output is the next one's coil) | Multi-step routine across chains | no clear user story | ~ | ✓✓ | ✗ scope | ✗ | KILL |
| 10 | Auxiliary contact (feedback) | Confirm-back: origin learns the action landed | plumbing, not product | | | | | Becomes a **feature** (receipt event) |
| 11 | Remote control | Mirror a wallet's move on another chain | copy-trade is DeFi, ESC-adjacent | ✗ | ✓ | ✓ | ✓ | KILL: wrong track |
| 12 | Switchboard (many contacts, one panel) | No-code IFTTT builder | ✗ Ruleline, Steward rules | ✓ | ~ | ✗ scope | ✗ | KILL as the product; keep as the **frame** |

## 4. Score of the survivors (estimates, 1–5)

| Concept | Execution | Integration | Usefulness | Craft potential | Differentiation | Risk |
|---|---|---|---|---|---|---|
| **#2 Group pot / AND contact** | 4 | **5** | 4 | 4 | **5** | Medium: multi-chain funding, one release per chain |
| #3 Pay-while-delivering | 4 | 4 | 3 | 4 | 3 | Low |
| #5 Cross-chain budget interlock | 4 | 4 | 3 | 3 | 2 | Medium |
| #1 Current plan (reference) | 5 | 3 | 3 | 4 | **1** | Low build risk, high placement risk |

Why #2 leads on Integration: the RSC has to **remember** contributions arriving from different chains, **count**
them against shares, **decide** the moment the last one lands, **fan out** callbacks to every chain at once, and
**watch a clock** (cron) for the refund path. None of that fits on one chain or in a stateless relay. That answers
Circuit's own test, "would it be simpler without us?", with a clear no.

## 5. Recommendation: ONE proposal for Rafael

### Contactor: the all-in contact
*"Nobody's money moves until everybody's is in."*

**The personal problem.** Three housemates split rent. Every month somebody pays first and then chases the rest, or
someone pays late and the whole payment is late. Group gifts, trip deposits and shared bills fail the same way. Today
the fix is trust, a spreadsheet, or one person holding everyone's money. In crypto it's worse, because each friend's
money sits on a different chain.

**What Contactor does.** You wire a contact with N coils: one per person, each with a share and the chain they pay
from. Each person pays their share into Contactor's pot **on their own chain**, whenever they like. The reactive
contract on Lasna watches every pot. **When the last share lands, the contact closes**: every pot pays its share out to
the recipient in the same reactive transaction, one callback per chain. If the deadline passes with a coil still
dead, the contact opens: every pot refunds its own contributors. Then the contact **re-arms for next month**
(latching), which is what makes it a standing order you'd leave running.

**The loop (demo-sized):**
```
Base Sepolia      Pot.pay(share) ─ Contributed(pot, who, amt) ─┐
Unichain Sepolia  Pot.pay(share) ─ Contributed(pot, who, amt) ─┤
                                                               ▼
Reactive Lasna    AllInContact.react(): tally[cycle][who] += amt
                    all coils energised? ── yes ──► requestCallback(Base:  release)
                                                    requestCallback(Unichain: release)
                    Cron tick past deadline? ─────► requestCallback(each chain: refund)
                                                               │
Base / Unichain   Pot.release() → recipient   or   Pot.refund() → each contributor
                  Pot re-checks its own balance before moving anything (harmless no-op otherwise)
```

**Why it's a creative take on event-driven logic:** every other entry closes on *one* event. This one closes on a
**combination** of events from **different people on different chains**, with a timed fallback. The original first
contact isn't lost either: it's the 1-coil case of the same contract.

**Contracts (4):**
- `AllInContact.sol` (Lasna): subscriptions per pot (topic0 = `Contributed`, contract = pot), per-cycle tally,
  close / open decision, Cron100 deadline watch (legacy system address emits cron, so pin it exactly), multi-destination
  `requestCallbackV_1_0` with `address(0)` as the first payload argument.
- `Pot.sol` on each chain (AbstractCallback): `pay`, `release`, `refund`, guarded by `onlyServiceProvider` and
  `onlyCallbackSender`. It never reverts on a business rule: it emits `Skipped(reason)` instead, so the callback isn't billed as a failure.
- MockUSD per chain (open mint), as the other finished entries do.
- Thin switchboard UI: one panel, coils light up as shares land and the contact visibly closes. The brand's
  device study (two terminal rows, the moving carrier bar) **is** this screen.

**Demo storyboard (<3 min):** wire a 3-coil rent contact (0:00–0:30) → housemate A pays on Base, coil 1 lights up, nothing
moves (0:30–0:55) → housemate B pays on Unichain, coil 2 lights up, nothing moves → housemate C pays on Base, the contact
closes, rent lands on both chains within seconds, and we show the three hash pairs (0:55–1:50) → a second contact misses its
deadline and refunds everyone (1:50–2:25) → it re-arms for next month, with cost per cycle and the repo (2:25–2:55).

**4-day build plan:**
- **Day 1 (Dec 1–2):** faucet + funding; 1-coil loop Base → Lasna → Base verified on Reactscan (Execution gate cleared early).
- **Day 2:** N coils across Base + Unichain; multi-destination release; Foundry tests via reactive-test-lib Omni adapter.
- **Day 3:** cron deadline refund + re-arm; switchboard panel reading events from public RPCs.
- **Day 4 (to Dec 5 ~16:00 UTC):** tx-hash table, JUDGES.md, README, video. Four hours of buffer before 20:00 UTC.

**Known risks and how each is handled:**
- *Not atomic across chains.* The release to chain A can succeed while chain B's callback fails. Each pot only ever moves
  its own contributors' money, so nobody can lose another person's share. Worst case the recipient is partly paid and
  the RSC re-announces the release. Say this openly in the README, as Pact and Ledgerlock do.
- *Silent stop on debt.* Fund every party before the first event, expose `coverDebt()`, and show a status check in the UI.
  Heirloom's own write-up describes losing a switch to exactly this.
- *Cron is emitted by the legacy system address.* Copy the topic0 values and address exactly from the docs page. Use the
  longest interval that works (Cron100 ≈ 2 min) so the demo deadline can be minutes.
- *Base Sepolia's 200 ms blocks.* Deadlines use timestamps, never block counts (a ground rule).
- *Closeness to Pact.* Different track, N parties instead of 2, a personal use case instead of a trade, and a recurring
  re-arm. Name Pact as prior art in the README rather than hope judges miss it.

**What we drop:** the generic switchboard builder (scope), AI (wrong track), mainnet (only if day 3 finishes early;
Steward set the bar there, and we won't match it in 4 days).

## 6. Decisions only Rafael can make

1. **Accept the pivot of the first contact** to the all-in (group pot) contact. The fallback is #3, pay-while-delivering.
2. **The hero use case for the demo:** rent among housemates (most relatable), a group gift, or a trip deposit.
3. **Naming:** "all-in contact" is a working description only. It has **not** been through the search-before-proposing
   gate. If the feature needs a name, it gets a searched shortlist first.

## Sources (fresh this pass)

- Steward: https://github.com/Alpha-Hackathon-Grinding-Society/steward (README, docs/SUBMISSION.md, docs/PRD.md)
- Proceeds Auto-Forward: https://github.com/gmlokie/proceeds-auto-forward
- Heirloom write-up: https://dev.to/edycutjong/a-0-transfer-can-fake-your-proof-of-life-building-a-dead-mans-switch-that-reads-silence-2aca
- Pact: https://githubhelp.com/PhiBao/pact (mirror of PhiBao/pact)
- SAPU: https://github.com/0xyudz/SAPU-RAECTIVE · Sentinel Omni: https://github.com/cocvn157/reactive-sentinel-omni
- Ledgerlock: https://github.com/edycutjong/ledgerlock · FeeReflex: https://github.com/parthpawar1117/feereflex
- Instant Withdrawal Queue: https://github.com/emilhuseyn/reactive-omni · queue-vault: https://github.com/debugzhao/reactive-hackathon
- Sentinel (AI): https://github.com/Badutitem/sentinel-reactive · SUBSECOND: https://github.com/Zerxxz/subsecond
- Reactive Guard: https://github.com/oktayudha05/reactive-guard · OmniStop: https://nassami1.github.io/omnistop/
- Track brief: https://dorahacks.io/hackathon/reactive-omni-buildathon/tracks (search-indexed copy)

## 7. Re-centred direction (pending a collision check)

Keep Contactor's edge (a contact that closes on a *combination* of signals across chains), and aim it at the
brief's own ideas: **your portfolio, spread over several chains, managed as one.**
- **Lead candidate: cross-chain portfolio contact.** The reactive contract keeps a running tally of your positions on
  Base, Unichain and Ethereum from their own events (portfolio tracker). When your *total* exposure breaks a rule you set,
  e.g. "ETH above 60% of everything I hold", it trims on whichever chain is heaviest (custom rebalancing). One chain
  can't see the whole portfolio, which makes the RSC load-bearing.
- **Second candidate: LP position contact.** Your LP on Unichain leaves its range, liquidity is pulled and parked
  automatically (the alert plus the action). Rangekeeper is already close to this.
- Both still need the collision check against the field before Rafael decides.
