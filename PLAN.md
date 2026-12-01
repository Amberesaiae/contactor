# Reactive Omni Buildathon — PLAN
Owner chat: bb326047-87bd-4643-ad7b-4ca0d4cc191a · Started 2026-12-01
Start page: https://dorahacks.io/hackathon/reactive-omni-buildathon/build

## The deadline that governs everything
**Submission deadline: 2026-12-05 20:00 UTC** — ~4 days from research day (2026-12-01).
This is a sprint, not a month. Ideation must close fast; build must be a single tight full loop.

## Hard facts (verified live, see research/01)
- $5,500 pool, paid in REACT. Tracks: Every Second Counts ($2,000 + $250 RU), Set It and Forget It ($2,000 + $250 RU), Reactive Meets AI ($1,000, no RU).
- Judged by Reactive team, 1–5 on Execution / Integration / Usefulness / Craft, equally weighted.
- **Execution is a gate:** no on-chain reactive tx + callback hashes = not scored further.
- Submission: public repo, deployed contract addresses, full-loop tx hashes, demo video < 3 min.
- Field: **236 BUIDLs, 503 hackers** already (2026-12-01).

## Tech verdict (see research/02)
- Reactive = EVM automation layer; RSCs (Solidity ^0.8.29) subscribe to event logs on origin chains, network calls react(), contract requests callbacks to destination chains. No keeper/bot.
- "Omni" = the new Reactive Network version (mainnet 2026-10-28): CometBFT, ~1s blocks, instant finality (was ~7s).
- Testnet: Reactive Lasna 5318007; origins/destinations: Base Sepolia 84532, Ethereum Sepolia 11155111, Unichain Sepolia 1301. Faucet: no web faucet — send Sepolia ETH to faucet contracts for lREACT (1 ETH → 100 lREACT).
- **Trap:** legacy vs Omni patterns coexist in docs/demos (legacy system address / RVM / emit Callback vs Omni onlySystem / requestCallbackV_1_0, first payload arg must be address(0)). Mixing fails silently.
- **Demo-day failure #1 risk:** contract debt > 0 = silently stops reacting. Two-sided funding must be managed.
- Buildable: yes — Foundry, AbstractReactive/AbstractCallback, Reactive MCP + Test Lib available.

## Prior editions (see research/03 — winners from organiser blog, NOT /winner-verified; DoraHacks winner tabs unfetchable via text fetch, live-browser check still owed)
- Arc: 74 subs (2024) → 31 finalists (2025) → spec sprints → 6 callback-verified (UHI9). Organiser increasingly rewards *proven loops* over form submissions.
- Winning test (Reactive Circuit programme): RSC must be load-bearing — "would the project have been simpler without us?" — plus public repo and a verifiable reactive tx + callback.
- Past winners: relay-free cross-chain bridge (GoBridge), RSC auto-refill (Reactivate), NFT subscriptions, cross-chain lending automation, auto-looper with clearest tx demonstration.
- No prior "Omni" edition — this is the first.

## Field gaps (preliminary, page-1 sample of 236)
- Saturated: payday/savings splitters, stop-loss/liquidation guards (both are the brief's own example ideas, cloned).
- Thin: non-finance personal automations, non-price cross-chain triggers, consumer polish.

## Phases
- [x] Phase 1 — deep research (01 facts/census, 02 tech, 03 prior editions/agenda)
- [~] Phase 1.5 — depth-read strongest competing BUIDLs: GitHub-visible field read 2026-12-01 (research/04 §2). DoraHacks still WAF-blocked for scripted fetch.
- [~] Phase 2 — ideation drill done (research/04): planned first contact COLLIDES with Steward (mainnet-live) + Proceeds Auto-Forward. Proposal: the all-in (group pot / AND) contact. SUPERSEDED: Set It and Forget It is about personal automations for YOURSELF; group pot dropped. See research/05 (field synthesis of 259 repos): LP-range is crowded; lead = cross-chain allocation contact (balances, percent-of-total, trim heaviest chain). AWAITING Rafael's verdict.
- [ ] Phase 3 — stack/architecture verdict for the chosen concept
- [~] Build — Day 1 (2026-12-01): contracts/ scaffold + 16 local tests green (research/05 design). NEXT: fund keys, deploy to Lasna + Base/Unichain Sepolia, record real tx hashes. Env: personal 'contactor' cloud environment allows Lasna/Base/Unichain RPCs.
- [ ] Build (original line) — single full loop first (origin event → RSC → callback, verified on Lasna), then product surface
- [ ] Submission — Rafael's go required (owner-only)

## Naming — SEARCH BEFORE PROPOSING (Rafael's rule, 2026-12-01)
- Tripwire: DEAD — already a competitor in THIS buildathon (bars26/tripwire, Set It and Forget It, deployed addresses published).
- Pawl: DEAD — searched after proposing (the mistake): PAW Chain/PAWSwap/PAWS pet-meme cluster, PAWL Inc trademark, pawl-tools CI "quality ratchet" using the same metaphor.
- Next name comes only from a searched shortlist, each candidate checked against: this hackathon's 236 BUIDLs, crypto projects, and major brands — with the search reasoning shown.
- NAME SETTLED (Rafael, 2026-12-01 ~02:34 GMT): **CONTACTOR** — "i go with yours". Kontuct was the runner-up survivor; not chosen.
- KONTUCT (Rafael's coinage, searched 2026-12-01): SURVIVES the collision gate — the exact string is essentially unused (no crypto project, no company, no DoraHacks BUIDL). Read as Contact-with-a-K: in electrical engineering a *contact* is the exact point where a circuit closes when the signal arrives — the product's moment (two chains touch, circuit closes, action fires); also readable as Conduct (carries the signal across). Neighbourhood noise: KONECT (Pipit Global remittance token), Konnect (KCT), KDE Kontact (long-standing open-source suite) — sound-neighbours, not the same string. Trade vs Contactor: Kontuct wins on ownability (unique string, brand-register like SpritePay), loses on self-explanation and spellability (heard aloud, nobody types Kontuct first try). Rafael's call between the two survivors.
- CONTACTOR (Muse proposal, searched 2026-12-01, AWAITING Rafael's verdict): SURVIVES the gate. A contactor is an electrically-controlled switch: a small control signal energises a coil and it instantly closes a much bigger circuit, then does it unattended for years — the RSC loop exactly (small origin event → callback closes the big action on the destination chain; no keeper, no human). Clean: no crypto project, no token, no DoraHacks BUIDL, no app/startup actually named Contactor (searches return only the electrical component generically + the different word Contractor). Fits all three tracks. Known weakness: in print it sits one letter from Contractor (spoken it is unambiguous: con-TACT-or). Also killed in the same searched sweep (2026-12-01): Flytrap (FLYTRAP tokens incl. a flagged honeypot), Riposte (Escher's postal platform + a live SaaS), Carom (CAROM token), Flinch (fln token + NFT project; also semantically a recoil = failure to act), Escapement (watch-timing apps + Escapement LLCs), Mimosa (MIMO token uses the exact plant-reaction story), Factotum (spoken collision with Factom blockchain), Domino (Domino blockchain projects + the pizza brand), Nightshift (active crypto projects with the exact autonomous-work concept, $SHIFT), Janus (Janus Protocol/DeFi + Janus Network JNS), Vigilo (live Polymarket watcher app + the whole Vigil cluster), Ferryman (ferryman.io SaaS + MCP server + StakeStone's "omnichain ferryman"), Daemon (Daemon Protocol security platform + DAEMON token on Base), Mantis (Composable's cross-chain intent platform), Eidolon (multiple EIDOLON tokens/protocols).
- BisChain (Rafael asked, searched 2026-12-01): DEAD — exact spoken name Bischain (BSH) is an existing Solana token (Coinranking/Solscan, 1.84T supply); sound-alike Bizchain Token (BIZ) is a Layer-1 chain since 2021 with a reported 2023 exploit; inherits the whole BIS cluster. Fit failure: *Chain* claims we ARE a blockchain — we build on Reactive, not a chain; Reactive's own judges would read it as a confused/competing L1.
- BiSon (Rafael asked, searched 2026-12-01): DEAD — capitalisation doesn't change the spoken name. BISON is Börse Stuttgart's regulated crypto trading app (1M+ active users, 70+ countries, MiCAR-licensed, since 2019); BISON is also BiShares' multi-chain DeFi governance token + multiple memecoins. Fit failure: a bison is a big, slow herd animal — the opposite of Omni's ~1s instant-reaction pitch, and it says nothing about the loop. Clean only on DoraHacks.
- Biscoin (Rafael asked, searched 2026-12-01): DEAD — exact-name Solana token already exists (Biscoin/BSC, CoinSniper + CoinMooner, Raydium); older Biscoin "Global Bank Settlement Currency" (BitcoinTalk, bsc.uno); one-letter Biscoint = Brazilian crypto exchange (founded 2016, acquired 2022); BIS = Bank for International Settlements + Bismuth ticker; Biscoin is also a registered EU trademark for a "Baked — Not Mined" cookie brand. Fit failure too: name says *coin*, the build is an automation, not a token. Clean only on DoraHacks (no BUIDL found).

## Standing constraints
- Nothing pushed/submitted until verified; final BUIDL submission needs Rafael's explicit go.
- Assets background-free, proofed light + dark. Animation = generated video from refined stills (video gen blocked on this account — plan stills here).
- Scope: this chat's lane only; new tracks via explicit offer + his word.
