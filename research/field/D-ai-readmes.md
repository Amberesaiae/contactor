# Field slice D — Reactive Meets AI (37 READMEs, read in full)

**Collision with Contactor's portfolio contact:** none tallies a user's holdings across chains; no LP-range automation.
Structurally close:
- **Redoxwork/agent-budget-guard (HIGH):** one RC aggregates spend across Base+Unichain wallets, trips at a cap, fans out freeze callbacks; plain-English policy → bounded rules → `--apply`; live, CI self-test vs live contracts, site, video. Contactor must differ visibly: USD-valued holdings (not spend), allocation % (not cap), corrective trim on heaviest chain (not freeze).
- **kk11121/sentinel-vault (MED):** same 3 chains, cross-chain rate counter, freeze-all fan-out, buffers out-of-order cross-chain events.
- **samuel025/catena (MED):** per-wallet passport across Base+Unichain, pushes limits to all chains; cuts instant, raises rate-limited.
- Low: Dreyshantel/pegreflex (multi-chain depeg swap-out), imran8490/guardian-vault (volatile↔stable de/re-risk with hysteresis).

**Top 3:** vet402/reactive-delivery-court (on-chain re-score, reason codes, cron refund, docket from RPC, p50/p95 over 30 runs) · QuyTu9868/dao-autopilot (best UX: live app, "try in 3 min", example policies, per-proposal tx trail, lazy Cron10 queue) · Redoxwork/agent-budget-guard.

**Steal/adapt:**
- Rule composer with parsed preview + limits before signing (Redoxwork); presets + 3-step setup (QuyTu9868); optional veto window + lazy cron subscribe/unsubscribe (QuyTu9868, ixroo).
- Reason codes on every decision, `Skipped(reason)` (vet402); per-chain contribution logging (catena); contact log rebuilt from RPC event pairs, never counters (tegar07257).
- Destination re-checks condition and refuses (imran8490, halfabillion); hysteresis + cooldown + staleness, trim to band middle (imran8490); versioned tallies + resync (catena); out-of-order buffering (kk11121); replay key chainId+txHash+logIndex (boowenchen); owner can always withdraw (emilpz320); who-can-do-what table (matrixneo).
- Docs: "maps to judging criteria" section; 60-second judge path at top.
- Gotchas: `depositTo` clears debt, a plain transfer doesn't, missed events aren't replayed; opCode = topic count; Chainlink: subscribe to the aggregator not the proxy; callback proxy withholds ~130k gas; Lasna rejects 0 priority fee.
- Demo: view-function "what would my switchboard do?" sliders (wwaterfall2027); CI self-test against live contracts publishing JSON (Redoxwork); one reactive tx → N callbacks; self-watchdog switch for RC debt/silence (coo001).
