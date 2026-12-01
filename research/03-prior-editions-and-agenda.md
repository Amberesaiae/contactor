# Reactive — Prior Editions + Organiser Agenda

Research date: 2026-12-01. Sources: primary only — DoraHacks (current edition), blog.reactive.network (organiser's official blog), reactive.network/docs via blog footers. Secondary sources are flagged and never used for winners.

## ⚠️ Verification status — read first (HSK lesson applied)

- **DoraHacks /winner tabs for prior Reactive editions could NOT be fetched** in this pass: `browser.open` on `https://dorahacks.io/hackathon/reactive-bounties-2/detail` and on a DoraHacks BUIDL page (`https://dorahacks.io/buidl/18355`) both returned HTTP 405 from the fetcher. The current edition's detail page DID load (cached crawl 2026-11-06): https://dorahacks.io/hackathon/reactive-omni-buildathon/detail
- Therefore **no prior-edition winner below is marked "verified on DoraHacks /winner tab"**. Winners are taken from the **organiser's own official blog** (blog.reactive.network), which links each winning project to its DoraHacks BUIDL page. That is a primary organiser source, but it is **not** the DoraHacks winner tab. A live-browser pass should re-check the /winner tabs before any winner claim is quoted externally.
- No secondary winners list was found circulating for Reactive (unlike the false HSK India list), so there is nothing to debunk — but also nothing secondary was trusted.

---

## 1. Prior editions — the programme arc

Reactive's own history, in its own words (Reactive Circuit post, 2026-10-29): *"Over the past two years we have run a hackathon, a mainnet build campaign, and three bounty sprints."*
Source: https://blog.reactive.network/reactive-circuit-incentive-program-for-working-integrations/

The arc matters more than any single edition: **74 submissions (2024) → 31 final submissions (2025 campaign) → 23 submissions (Bounties 2.0 Sprint 1) → 6 callback-verified projects (UHI9)**. Reactive explicitly reads this as progress, not decline: *"What shrank is the set of things we were willing to count, and what grew is what each counted thing proves. A submission proves someone filled in a form. A fired callback proves the subscribe, react and callback loop survived contact with a real chain."*

### 1.1 Reactive Hackathon 2024 — the first, open-brief edition

- **Title / dates:** Reactive Hackathon, 9 Sep – 4 Nov 2024, 8 weeks, on DoraHacks.
- **Scale:** 397 registered hackers, 74 submitted projects (both the winners post and the 2026 Circuit retrospective agree).
- **Prize pool:** $50,000 announced = $15,000 cash + $35,000 grants for mainnet-launch projects. Note discrepancy in denominations across organiser posts: announcement says cash in PRQ-era terms; winners post pays in USDT amounts below.
- **Tracks:** Open; Magic Approve Service Application; Template Deployer Application; No-Code; plus a Pangolin (DEX) track named in the Goals/Tracks post, and 3 bi-weekly challenges.
- **Judging (announced):** creativity, technical execution, real-world impact. Judges named: Abhinav Sharma (Intract), Kevin Callahan (Uniblock), Artem Zaitsev (Idealogic/QSTN), Lam Trinh, Idris Olubisi (Axelar), Andy Cho (IQ/Frax), AK (Burve), Peter Prado (Lekker).
- **Stated goals (Goals, Tracks & Bounties post):** (1) discover new RSC use cases, (2) get good reusable code examples, (3) engage active developers, (4) improve tech + docs from feedback, (5) have fun.

**Winners — organiser blog only, NOT DoraHacks-/winner-verified:**
Source: https://blog.reactive.network/the-best-of-reactive-hackathon-2024/ (2024-12-19)

| Track | Winner | Prize | What it built |
|---|---|---|---|
| Open 1st | Non-Locking FlashLoan Protocol — Maniveer | 5,000 USDT | Flash loans without locking liquidity; RSCs update liquidity dynamically on approve/transfer events, LPs keep custody |
| Open 2nd | Dynamic NFT Royalty System — Harsh Kasana | 2,000 USDT | RSCs enforce/adjust NFT royalties dynamically across chains/marketplaces |
| Open 3rd* | Flash-Profit-Extractor — Prakhar Srivastava | 1,000 USDT (per Goals post Open prizes 5k/2k/1k; winners post heading for 3rd place is truncated in extraction — treat prize as inferred) | Automated arbitrage: RSC-driven swaps, route optimisation, real-time approvals |
| Template Deployer 1st | Reactor — Harsh Kasana | 2,000 USDT | No/low-code template platform for deploying RSCs (bridges, live-data patterns). Note: this "Reactor" later appears as a no-code automation product in Reactive's blog ecosystem coverage |
| No-Code 1st | Crypto AutoPay — BTCAlchemist & Mattprime | 800 USDT | Decentralised recurring payments (subscriptions/donations/billing) via RSCs, pitched vs Gelato/Chainlink Keepers |
| No-Code 2nd | Content Verification Platform — Vagish Dilawari | 400 USDT | Async content/NFT verification workflow, modular verification modules |
| No-Code 3rd | Token Turnover Tracker — Aldo Lata Soba | 200 USDT | Real-time ERC-20 turnover monitoring/analytics |
| Bi-weekly 1 | Reactive Bridge — Salman Dev | 700 USDT | Two-way RSC token bridge |
| Bi-weekly 2 | Cross-Chain Lending — Harsh Kasana | 700 USDT | Borrow across chains, ETH collateral / MATIC loans |
| Bi-weekly 3 | Approval Magic — Prakhar Srivastava | 700 USDT | Automated token approvals for arbitrage (extension of Flash-Profit-Extractor) |

Sources: https://blog.reactive.network/reactive-hackathon-hacking-the-next-generation-of-smart-contracts/ ; https://blog.reactive.network/reactive-hackathon-goals-tracks-and-bounties/

Pattern: Kasana and Srivastava each won multiple times — Reactive rewarded repeat, compounding builders even then.

### 1.2 BUIDL With REACT Campaign — Sep 2025, mainnet build campaign

- **Dates/scale:** September 2025; judging closed early Nov 2025. 154 registered builders, 31 final submissions, **2,971 tracked transactions** — first edition where Reactive headlines an on-chain count, not a signup count.
- **Prize pool:** $50,000 in prizes + developer-fund grants (winners post). Partners: **Quill Audits, FinFarm, Stake Capital**. Ecosystem tracks: Hyperlane, Avalanche C-Chain, Arbitrum, Base, BNB, Sonic.
- **Finalists (organiser blog, 2025-11-03):** React.Fun (multi-chain token launchpad), Reactivate, FluxVault (cross-chain yield optimiser), LeaseChain (NFT rentals with automatic expiry/return). Note the finalists post mislabels React.Fun's description with NFT SUB's SDK text — organiser copy error, flagged, not repeated as fact.
  Source: https://blog.reactive.network/buidl-with-react-the-finalists/

**Winners — organiser blog only, NOT DoraHacks-/winner-verified:**
Source: https://blog.reactive.network/buidl-with-react-the-winners/ (2025-11-06)

| Winner | Prize | What it built |
|---|---|---|
| GoBridge (gobridge.xyz) | Innovation Track 1st $2,500 REACT + Arbitrum Track $500 REACT = $3,000 | Relay-free cross-chain bridge: swap to goUSD on origin, burn, RSC on destination mints/swaps to target token. No relayers/multisigs/custodians; multi-PSM (USDC/USDT/DAI), assembly gas optimisation |
| Reactivate (reactivat.app) | Innovation 2nd $1,500 REACT + Base Track $500 REACT = $2,000 | Keeps Reactive/callback contracts alive: monitors balances, auto-refills REACT/native gas, debt-recovery reactivation of inactive contracts |
| NFT SUB (nftsub.app) | Avalanche Track $500 REACT | SDK for on-chain recurring payments via ERC-1155 NFTs; merchant registration, multi-token payment, RSC auto-renewals. TypeScript |

Only these three winners are detailed in the winners post despite the $50k headline — the rest of the pool was grants/fund, not named track prizes in that post. Do not inflate this into a full $50k winner table.

### 1.3 Reactive Bounties 2.0 — three 2-week sprints, Nov 2025 – 13 Jan 2026

- **Format:** Three back-to-back two-week sprints, each a written spec with real constraints, aimed at junior/mid devs moving "from tutorials to real systems". One dev could win multiple sprints. Run on DoraHacks: https://dorahacks.io/hackathon/reactive-bounties-2 (URL as printed in organiser blog; direct fetch failed 405 in this pass).
- **Sprint specs:** #1 Cross-Chain Price Feed Oracle (mirror a Chainlink feed origin→destination, AggregatorV3-compatible FeedProxy; 23 submissions; deadline 30 Nov 2025; $1,500 + $500 REACT). #2 Auto-Looper / looping strategy automation (16 submissions; $1,500 + $500). #3 Cross-Chain Lending Automation / yield-routing vault (deadline 28 Dec 2025, extended 1 week for a DoraHacks UTC/UTC+4 deadline mismatch; $1,500 + $500).

**Winners — organiser blog only, NOT DoraHacks-/winner-verified:**
Sources: https://blog.reactive.network/1st-bounty-winners-2nd-bounty-finished-3rd-bounty-starts/ (2025-12-15); https://blog.reactive.network/2nd-bounty-winners-3rd-bounty-finished/ (2026-01-05); https://blog.reactive.network/third-reactive-bounty-winners-revealed/ (2026-01-13)

| Sprint | 1st ($1,500 REACT) | Runner-up ($500 REACT) | Honourable mentions |
|---|---|---|---|
| #1 Cross-Chain Oracle | Echo — named as a winner only in the Sprint-3 recap ("projects like Echo and ReactiveAggregator showed how Reactive Contracts can power reliable cross-chain data flows"); the Sprint-1 announcement post itself names only the runner-up in fetched text, so Echo-as-1st is **organiser-recap-sourced, not announcement-sourced** | ReactiveAggregator | ReactiveLink; Cross Chain Oracle by Armaan Ansari; Cross Chain Oracle by hacker54a01b9 |
| #2 Auto-Looper | Auto-Looper by petrovm — "most comprehensive implementation with the clearest demonstration of its workflow (transactions)" | ReactiveLooper by NatX223 | — |
| #3 Cross-Chain Lending Automation | Reactive Lending Vault — listens to yield changes across chains, moves capital automatically, no keepers/bots | Zenith: Cross-Chain Yield Optimization Vault — rebalances between Aave v3 / Compound v2 on Ethereum Sepolia, production-grade framing | Vaultus; ReactiveVault; Siduan Protocol |

Judging signal in their own words: Sprint 2's winner won on **clearest demonstrated transaction workflow**; Sprint 3 praised a "step up in maturity — less toy demos, more systems you could imagine running with real value".

### 1.4 UHI9 Hookathon (Uniswap Hook Incubator cohort 9) — not Reactive-run, Reactive-verified

- Reactive did not organise UHI9; it audited Reactive usage there. Judges checked **whether each project's reactive contract actually fired a callback on-chain. Six passed.**
- The six: **EvenFlow** (reactive cron releases LP surcharge reserve during quiet periods — "a hook can't rescue capital during a quiet spell, because it is exactly when a hook is asleep"), **Unistrata** (epoch-close tranche settlement, no keeper/bot/oracle, volatility read from pool's own ticks), **TrancheShield** (reactive control plane adjusting fee / IL coverage / deposit gate cross-chain), **lambda** (Unichain LP positions auto-hedged on Hyperliquid via RSC, no off-chain bot; LVR capture), **Maestro** (RSC as autonomous pool manager, subscribes to Pyth ETH/USD, re-centres liquidity on Unichain, Harberger-auction manager rights), **Veritas** (Lasna RSC watches attestation events on Unichain Sepolia, raises dilution score on near-duplicates, feeds LP fee protection).
- These are **callback-verified projects, not prize winners** — do not report them as winners. No prizes for them are stated in Reactive's coverage.
Source: https://blog.reactive.network/reactive-contracts-uniswap-hooks-the-first-wave-from-the-uhi9-hookathon/ (2026-07-15) + per-project follow-ups on blog.reactive.network.

### 1.5 Earlier still

- A **Reactive Developers Bounty Program** concluded Aug/Sep 2024, immediately before the 2024 hackathon (organiser announcement). No winner details verified in this pass.
- The **$3M Reactive Developer Fund** (PARSIQ-era) is a separate grants programme, now superseded at its old URL by Reactive Circuit (per grants.watch summary of the organiser page — secondary index, organiser terms not re-fetched here). Backers named in launch coverage: CertiK, QuillAudits, Mobula, RedStone, API3, Axelar, Hyperlane, Stake Capital Group, Asia8 Ventures, Digital Finance Group, Stratified Capital. Treat as historical context, not a live door.

### 1.6 Current edition in this lineage — Reactive Omni Buildathon

For context (full teardown is in the sibling research files): 5 Nov – 5 Dec 2026, $5,500 paid in REACT, 3 tracks (Every Second Counts $2,000/$250; Set It and Forget It $2,000/$250; Reactive Meets AI $1,000), judged by Reactive team on Execution / Integration / Usefulness / Craft (1–5 each, equal weight; **entries without reactive transactions + callbacks "aren't scored further"**). Omni = new Reactive version, CometBFT, ~1s blocks, instant finality, mainnet live 28 Oct 2026; previous version was ~7s blocks.
Sources: https://dorahacks.io/hackathon/reactive-omni-buildathon/detail ; https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/

There is **no prior "Omni" edition** — Omni itself launched Oct 2026, so this buildathon is the first under that name. Prior-edition mining therefore means the 2024 hackathon + 2025 campaign + Bounties 2.0 above.

---

## 2. Organiser agenda — what Reactive is actually trying to seed

### 2.1 The product thesis

Reactive Network (built by the PARSIQ team, founded 2018; PRQ → REACT 1:1) is **not trying to be a general-purpose L1**. Its own positioning, repeated verbatim across posts: *"an EVM automation layer built around reactive contracts — event-driven smart contracts for cross-chain execution."* Tagline: **"Build once — react everywhere!"**

Mechanism: a Reactive Smart Contract (RSC) **subscribes to event logs on other EVM chains**, runs Solidity logic in ReactVM when a matching log appears, and **fires a callback transaction to a destination chain by itself** — inversion of control vs normal contracts that sit idle until called. The pitch is deleting the off-chain layer: no keeper bot, no server cron, no centralised relayer to run, fund, or trust.

### 2.2 The gap they name — in their own framing

1. **Smart contracts are passive.** Everything that must happen *between* user transactions (rebalance, liquidate, settle at epoch close, release funds when quiet, refill a drained contract) currently needs a bot/server. UHI9 framing: a Uniswap hook "only wakes up when someone trades" — the whole class of problems that occur in stillness is unserved on-chain.
2. **Cross-chain is relayer/multisig-dependent.** GoBridge was rewarded precisely for removing centralised relayers/multisigs from bridging.
3. **Speed was the blocker for a whole class.** ~7s blocks "ruled out anything where a few seconds decide the outcome, like catching a price gap before it closes." Omni (~1s, instant finality, CometBFT) is explicitly an experiment: *"Some ideas that didn't fit in seven seconds should fit in one. Which ones? That's what the next month is for."*
4. **Submissions ≠ working systems.** Their deepest stated lesson: they no longer trust demos/claims; they count **fired callbacks and tracked transactions** (2,971 in BUIDL With REACT; 6 verified at UHI9). Reactive Circuit codifies it: bonus only if "a reactive transaction on Lasna or mainnet plus the callback it produced on the destination chain" checks out.

### 2.3 Use cases they push, repeatedly

From the Omni brief, the Transformative Applications series, and what actually won:

- **Time-sensitive DeFi (Omni Track 1, the flagship):** cross-pool arbitrage on price gaps, stop-loss/take-profit for DEX positions, vaults that rebalance as conditions shift, withdrawal queues that settle the moment they can. Built on Unichain Sepolia and/or Base Sepolia with Lasna in the middle; strongest entries "show their latency numbers measured across the full loop".
- **Cross-chain oracles / data mirroring:** Chainlink feed mirrored to a chain with no native feed (Bounties Sprint 1 spec — a deliberately foundational primitive they still lack broad coverage of).
- **Cross-chain lending & yield routing:** vaults that move capital to the best yield across chains/protocols automatically (Sprint 3; FluxVault; Reactive Lending Vault; Zenith).
- **Looping / leveraged automation:** Auto-Looper (Sprint 2).
- **Personal "set and forget" automation (Omni Track 2):** portfolio trackers, LP price alerts, custom rebalancing, recurring payments (Crypto AutoPay, NFT SUB). Explicitly opened to non-contract-developers via AI coding tools — *"is this something you'd actually leave running?"* is the test.
- **AI in the loop (Omni Track 3):** a model that decides what an RSC does next, interprets its events, or is triggered by them — **AI must be part of the running system, not just the coding tool** (AI-assisted-only projects are redirected to Track 2).
- **Uniswap v4 hooks + Reactive as the "other half":** hooks handle swap-time logic; RSCs handle everything that must happen when nobody trades (all six UHI9 projects).
- **Longer-tail named cases:** automated buyback-and-burn on revenue thresholds, one-step swaps (Magic Approve), dynamic NFT royalties, NFT rentals with auto-return, governance execution on quorum, dynamic/gaming NFTs, escrow, gasless cross-chain swaps, contract self-maintenance (Reactivate — keeping RSCs funded is a real ecosystem pain they rewarded twice-tracked).

### 2.4 What would matter beyond the event — their post-hackathon machinery

- **Reactive Circuit (launched 29 Oct 2026)** is the successor model: instead of hosting, Reactive pays a **10/20/30% bonus in REACT on top of a prize you win at someone else's listed hackathon** (2 awards/event max, claim within 14 days, demo + public repo + verified reactive tx/callback required; testnet counts same as mainnet). Listed at launch: ETHGlobal Mumbai (5–7 Nov 2026) and Uniswap Hook Incubator cohorts; ETHDenver 2027 to be added when dated. Lesson for Omni builders: a strong Omni project that also wins elsewhere, or a strong integration carried into a listed event, has a second payout door — and Reactive says even non-winners with a genuinely interesting integration should submit.
  Source: https://blog.reactive.network/reactive-circuit-incentive-program-for-working-integrations/
- **Integration expansion as strategy:** recent organiser posts add chains as both origin and destination (e.g. Robinhood Chain for tokenised RWAs, Soneium, Hyperlane to 50+ chains with REACT as universal gas). Each new chain widens the origin/destination matrix an RSC can automate — builders who use a newly integrated chain are building the demo that chain launch needs.
- **Developer tooling they are seeding now:** Reactive MCP (live diagnosis for reactive contracts) appears in recent blog coverage — tooling/diagnostics for RSCs is an open, organiser-endorsed gap, not a saturated one.

**Net agenda read:** Reactive does not need more idea-stage dApps. It needs **proof, counted in callbacks, that (a) 1-second Omni unlocks latency-sensitive DeFi that 7s could not do, (b) ordinary users will leave personal automations running, and (c) AI + RSC is a real pattern, not a slogan** — one track per unproven claim. The winning build is the one whose on-chain loop is undeniable, whose RSC is load-bearing (the project is simpler/better *because* of it, per Circuit's test: "whether the project would have been simpler without us"), and which they can cite afterwards the way they cite EvenFlow, GoBridge and Reactivate.

---

## 3. Sponsors / partners — recurring vs one-off

| Partner | Where seen | Recurring? |
|---|---|---|
| QuillAudits / Quill Audits | BUIDL With REACT partner (2025); $3M Developer Fund backer; audited Reactive Bridge (Feb 2025) | **Yes — closest recurring partner** |
| Stake Capital (Group) | BUIDL With REACT partner; Developer Fund backer/VC support | **Yes** |
| FinFarm | BUIDL With REACT partner; claims (own site) it ran Reactive's global hackathon end-to-end incl. dev onboarding | Partner for 2025 campaign; hackathon-management role is FinFarm's own claim, not Reactive's wording |
| Hyperlane | BUIDL With REACT ecosystem track; Developer Fund backer; integrated as cross-chain messaging paid in REACT (50+ chains) | **Yes — infrastructure partner** |
| Axelar | 2024 hackathon partner/judge affiliation; Developer Fund backer | Yes (2024-era) |
| Avalanche / Arbitrum / Base / BNB / Sonic | BUIDL With REACT ecosystem tracks (prize tracks, not necessarily sponsors) | Track ecosystems, 2025 only so far; **Base recurs** as Omni Track 1 chain (Base Sepolia) |
| Uniswap ecosystem (Unichain + Hook Incubator/UHI) | UHI9 hookathon (Reactive as verifying participant); Reactive Circuit listed event; Omni Track 1 built on Unichain Sepolia | **Yes — and growing; the current centre of gravity** |
| Pangolin, IQ.wiki, Frax Finance, Burve, Intract, Manta Network | 2024 hackathon partners (Pangolin had its own track) | 2024 only in sources checked |
| CertiK, Mobula, RedStone, API3, Asia8 Ventures, Digital Finance Group, Stratified Capital | $3M Developer Fund backers only | Fund-era, not hackathon-track partners |
| ETHGlobal (Mumbai) | Reactive Circuit listed event only | Not an Omni sponsor |
| DoraHacks | Platform for 2024 hackathon, Bounties 2.0, Omni Buildathon | **Platform throughout** |
| ETHPanda | Reactive Builder Camp (2-week study camp feeding Omni submissions, 16–29 Nov 2026, with Reactive) — community/education partner for the current edition | Current edition |

**Current Omni Buildathon itself lists no external sponsors/partners on its DoraHacks detail page or organiser blog post** — prizes are Reactive's alone, judged by the Reactive team (guest judges TBA on DoraHacks). Do not carry 2024/2025 partner logos into Omni assumptions.

---

## Source index (primary)

- Current edition (DoraHacks, fetched): https://dorahacks.io/hackathon/reactive-omni-buildathon/detail
- Omni announcement: https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/
- Programme retrospective + Circuit: https://blog.reactive.network/reactive-circuit-incentive-program-for-working-integrations/
- 2024 winners: https://blog.reactive.network/the-best-of-reactive-hackathon-2024/
- 2024 announcement/tracks/judges: https://blog.reactive.network/reactive-hackathon-hacking-the-next-generation-of-smart-contracts/
- 2024 goals/tracks/prizes: https://blog.reactive.network/reactive-hackathon-goals-tracks-and-bounties/
- BUIDL With REACT winners: https://blog.reactive.network/buidl-with-react-the-winners/
- BUIDL With REACT finalists/scale: https://blog.reactive.network/buidl-with-react-the-finalists/
- Bounties 2.0 Sprint 1 spec: https://blog.reactive.network/reactive-bounties-2-0-sprint-build-cross-chain-oracle-and-more/
- Bounty winners 1: https://blog.reactive.network/1st-bounty-winners-2nd-bounty-finished-3rd-bounty-starts/
- Bounty winners 2: https://blog.reactive.network/2nd-bounty-winners-3rd-bounty-finished/
- Bounty winners 3 (wrap): https://blog.reactive.network/third-reactive-bounty-winners-revealed/
- UHI9 six callback-verified: https://blog.reactive.network/reactive-contracts-uniswap-hooks-the-first-wave-from-the-uhi9-hookathon/
- Use-case series: https://blog.reactive.network/transformative-applications-of-reactive-smart-contracts/
- No-code 2024 deep dives: https://blog.reactive.network/no-code-use-cases/

## Open verification debt

1. DoraHacks /winner and /build tabs for: 2024 Reactive Hackathon (slug not confirmed in this pass), BUIDL With REACT campaign (slug not confirmed), reactive-bounties-2 — all need a live-browser check; fetcher returned 405.
2. Sprint 1 first-place name (Echo) rests on the Sprint-3 recap sentence, not the Sprint-1 announcement's fetched text.
3. 2024 Open 3rd-place prize amount inferred from the Goals post prize ladder, not a winners-post heading.
