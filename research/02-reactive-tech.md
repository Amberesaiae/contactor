# 02 — Reactive Network Tech Stack Verification

Research date: 2026-12-01. Sources: PRIMARY only — `dev.reactive.network` (current Omni docs unless labelled Legacy), `blog.reactive.network`, `reactive.network`, and `github.com/Reactive-Network/*`. Every factual claim below carries its source URL. Anything not stated on a primary source is marked **UNVERIFIED**. Do not reuse numbers from secondary explainers (Gate, Bybit, etc.) — they describe the pre-Omni network (7s blocks, RVM, `emit Callback`) and are stale.

> ⚠️ **The single biggest build trap:** the docs contain two generations side-by-side.
> - **Omni (current, use this for the Buildathon):** system contract `0x8888888888888888888888888888888888888888`, `react(...) external onlySystem`, callbacks via `SYSTEM.requestCallbackV_1_0(...)`, no RVM.
> - **Legacy (do NOT copy):** system/service contract `0x0000000000000000000000000000000000fffFfF`, `react(...) external vmOnly`, callbacks via `emit Callback(...)`, dual RVM + Reactive deployment.
> Legacy demos on GitHub still use the legacy pattern. Mixing them compiles into a contract that never reacts / never calls back.
> Sources: https://dev.reactive.network/ (Legacy vs Omni section) ; https://dev.reactive.network/legacy/origins-and-destinations

---

## 1. What is Reactive Network?

- "An EVM automation layer built around reactive contracts, event-driven smart contracts for cross-chain, on-chain automation. It runs on CometBFT consensus, providing instant finality and roughly 1-second block times while maintaining full EVM compatibility." — https://dev.reactive.network/
- "Reactive contracts subscribe to event logs across EVM chains and execute Solidity logic automatically when matching events occur. Instead of relying on users or off-chain bots to trigger transactions, they decide autonomously when to send cross-chain callback transactions, providing on-chain if-this-then-that automation." — https://dev.reactive.network/
- Buildathon framing: "A reactive contract is an 'if this happens there, do that here' rule that lives on-chain. It watches for events on other blockchains … and responds by sending a transaction wherever it's needed. Nobody has to keep a bot running to watch for the event." — https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/
- Origin: built by the PARSIQ team (PRQ → REACT 1:1 migration). This is stated on Reactive's own blog, not just secondary sources: https://blog.reactive.network/prq-to-react-migration/ ; https://blog.reactive.network/react-tokenomics-unveiled-powering-the-future-of-reactive-network/

### 1.1 Reactive Smart Contracts (RSCs) / Reactive Contracts (RCs)

Current docs shorten the name to **Reactive Contracts (RCs)**:

- "A reactive contract is an ordinary Solidity contract with one extra ability: it can subscribe to events on any chain Reactive Network monitors. When a matching log appears, the system contract calls `react()`, where the contract can update its state, request a callback on another chain, or change its own subscriptions." — https://dev.reactive.network/reactive-contracts
- Language/version in current examples: `pragma solidity ^0.8.29;`, inheriting `AbstractReactive` + `IReactive`, importing `ISystemContract` for the callback struct. — https://dev.reactive.network/reactive-contracts
- `react()` receives a normalised `LogRecord { chainId, contractAddress, topic0..topic3, data, blockNumber, opCode, blockHash, txHash, logIndex }`. `opCode` = how many topics the original log had; `data` = ABI-encoded non-indexed params only. Route multi-subscription contracts on `topic0` first, check `opCode` before decoding. — https://dev.reactive.network/reactive-contracts
- Reverting in `react()` as a filter is a mistake: "the system contract catches it, emits `ReactiveContractReverted`, and still bills you for the gas burned." Non-matching logs should fall through silently. — https://dev.reactive.network/reactive-contracts
- Stateful: RCs keep ordinary contract storage and update it in `react()` (legacy explanatory framing, still consistent with current docs): https://blog.reactive.network/reactivity-and-inversion-of-control-key-concepts-of-reactive-smart-contracts/

### 1.2 Inversion of Control (IoC)

- Traditional contracts are passive: an EOA / user / bot must call a function. RSCs invert that: the contract subscribes to events and the network calls *it* when a matching log appears — "enabling RSCs to 'subscribe' to specific blockchain events … autonomously triggers its embedded logic … without external invocation" and avoiding "hosting additional entities that emulate humans signing transactions." — https://blog.reactive.network/reactive-network-the-inversion-of-control-662a418b9b152d001a7cd006/ ; https://blog.reactive.network/reactivity-and-inversion-of-control-key-concepts-of-reactive-smart-contracts/
- Current-docs restatement of the same principle: contracts "decide autonomously when to send cross-chain callback transactions" instead of relying on users/bots. — https://dev.reactive.network/

### 1.3 Origin vs Destination chains

- "**Origin** — the chain where events happen and event logs are read from (the event source). **Destination** — the chain where Reactive Network delivers a callback transaction (the chain where state changes happen)." — https://dev.reactive.network/origins-and-destinations
- "Origins and destinations don't have to be the same. A single reactive contract can subscribe to events from multiple origin chains, and it can send callbacks to one or more destination chains. Your Solidity logic can also choose the destination conditionally." — https://dev.reactive.network/origins-and-destinations
- "Mainnets and testnets must not be mixed: if the origin is a mainnet, the destination must also be a mainnet" (same for testnets). — https://dev.reactive.network/origins-and-destinations
- Callbacks are delivered by "Reactive Signer" through a **callback proxy** on the destination chain in Omni docs. — https://dev.reactive.network/origins-and-destinations

### 1.4 ReactVM — LEGACY ONLY in Omni

- Legacy model: contracts executed inside private, deployer-scoped ReactVMs, with `vm` / `vmOnly` guards and dual state. — https://dev.reactive.network/legacy/events-&-callbacks
- Omni removes it: "Reactive Network no longer runs RVMs, so every transaction executes in a single network and contracts no longer carry dual state… Drop the `vm` modifier… `function react(LogRecord memory log_) external onlySystem` [replaces] `vmOnly`." Custom RVM RPC methods / trace inspection and RC precompiles are also gone; standard Foundry `cast`, Hardhat, Remix, Blockscout work out of the box. — https://dev.reactive.network/ ; https://blog.reactive.network/reactives-next-chapter-starts-testnet-launch-team-news/

---

## 2. What does "Omni" mean here?

**Verified: "Omni" is the name of the new version of Reactive Network — NOT a separate omnichain protocol/brand, and NOT primarily a marketing synonym for "cross-chain".**

- "Omni is the new version of Reactive Network. It's faster, and the buildathon is about seeing what that speed makes possible." — https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/
- "Reactive Omni has been live on mainnet since October 28th." (2026, in context of the Nov 5–Dec 5 Buildathon post published 2026-11-04.) — same source
- What changed technically: previous version ~7s blocks → Omni **CometBFT consensus, ~1s blocks, instant finality** ("Once a block is committed, it's final, with no waiting for confirmations"). Consensus layer moved "from Geth+Prism to CometBFT. This is not a new chain: all balances, deployed contracts, and storage carry over." — https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/ ; https://dev.reactive.network/
- Lasna Omni fork went live first as testnet on 2025-05-25: "the first testnet built on Reactive Network's new CometBFT-based architecture." — https://blog.reactive.network/reactives-next-chapter-starts-testnet-launch-team-news/
- The library for Omni is referenced in docs/MCP as `reactive-lib-omni` (templates are "built on reactive-lib-omni"). — https://dev.reactive.network/reactive-mcp
- Cross-chain *is* the underlying capability (one RC can watch/send to many chains), so "omni" colloquially fits "react everywhere" — tagline: "Build once — react everywhere!" — https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/ . But any claim that "Omni = omnichain interoperability protocol" as its definition is **UNVERIFIED / not how the organiser defines it**.

### Buildathon tracks that define what "Omni" must prove (organiser blog, primary)

Source for all of this subsection: https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/

| Track | Brief | Chains mandated |
|---|---|---|
| **Every Second Counts** | Time-sensitive DeFi: arbitrage on price gaps, stop-loss/take-profit, vault rebalancing, withdrawal queues that settle when they can. "Strongest entries will show their latency numbers measured across the full loop, not just one leg." Unichain Sepolia = 1s blocks; Base Sepolia (post-Denim) = 200ms blocks. Tip: on Base Sepolia use **timestamps, not block counts**, for timers/cooldowns/deadlines. | Unichain Sepolia and/or Base Sepolia, **Lasna testnet in the middle; this track runs on Lasna only** |
| **Set It and Forget It** | Personal automations anyone can build (portfolio tracker, LP price alert, custom rebalancing). Speed matters less than usefulness: "is this something you'd actually leave running?" Explicitly welcomes non-contract developers using AI coding tools. | Any chain Reactive supports; **mainnet or Lasna** |
| **Reactive Meets AI** | A neural network / model in the loop: model decides what the RC does next, interprets events, or is triggered by them. **Hard rule: AI must be part of the running system, not just the coding tool** — AI-only-helped-build projects belong in Set It and Forget It. | Mainnet or Lasna |

- Dates/prizes/judging (blog; DoraHacks page is the parent agent's source of record): Nov 5 – Dec 5, $5,500 denominated in USD and **paid in REACT** (Every Second Counts $2,000 + $250 runner-up; Set It and Forget It $2,000 + $250; Reactive Meets AI $1,000, no runner-up stated). Judged by Reactive team, 1–5 on four equally-weighted criteria: **Execution** (must show reactive txs + callbacks on-chain; "Entries without them aren't scored further"), **Integration** (RC does real work, not bolted on), **Usefulness**, **Craft** (readable code, working demo, followable docs).
- Submission must include: public/open-source repo link, deployed contract addresses, "a few transaction hashes showing the full loop from origin event to callback", demo video **under 3 minutes**. Everything built during the event; prior work only as a dependency.

---

## 3. Chains, chain IDs, RPCs, explorers, faucets

### 3.1 Reactive's own networks (current Omni docs)

Source: https://dev.reactive.network/reactive-mainnet

| Network | Chain ID | RPC | Currency | Explorer | System contract |
|---|---|---|---|---|---|
| Reactive Mainnet | 1597 | `https://mainnet-rpc.rnk.dev/` | REACT | https://reactscan.net/ | `0x8888888888888888888888888888888888888888` (both networks) |
| Reactive Lasna (testnet) | 5318007 | `https://lasna-rpc.rnk.dev/` | lREACT | https://lasna.reactscan.net/ | `0x8888888888888888888888888888888888888888` |

Notes / conflicts to be aware of:
- The May 2025 Omni-fork blog listed Lasna RPC as `https://lasna-omni-rpc.rnk.dev` and explorer `https://lasna-omni.reactscan.net` — https://blog.reactive.network/reactives-next-chapter-starts-testnet-launch-team-news/ . **Current docs supersede this** with `lasna-rpc.rnk.dev` / `lasna.reactscan.net`. Treat the `-omni-` hostnames as stale unless re-verified live.
- Reactscan notes Omni keeps **two system-contract proxies live**: legacy `0x0000000000000000000000000000000000fffFfF` (note: docs render this in two casings/lengths in different pages — copy exactly from the page you use) and Omni `0x8888…8888`; pre-Omni contracts keep reserves/debt on the legacy proxy, Omni-native on the Omni proxy, and Reactscan sums debt across both. Paying the wrong proxy leaves debt in place. — https://dev.reactive.network/reactscan
- CRON events are still emitted by the **legacy** system address (see §4.4), even in Omni contracts. — https://dev.reactive.network/reactive-contracts

### 3.2 Supported origin / destination chains — CURRENT Omni table

Source (verbatim, opened 2026-12-01): https://dev.reactive.network/origins-and-destinations
All listed chains are ✅ for **both** origin and destination. RPC column in the docs is just "Chainlist" for non-Reactive chains — **no explicit RPC URL is stated there, so any specific RPC URL for these chains is UNVERIFIED from Reactive docs; take it from Chainlist / the chain itself.**

**Mainnet**

| Chain | Chain ID | Callback proxy (Omni) |
|---|---|---|
| Ethereum | 1 | `0xFCE1F192F489c988392aBC16E91e359d540d94Fe` |
| BSC | 56 | `0xfc41eE9d3A836b41399BEcce83b06B3e5650f3BB` |
| Unichain | 130 | `0x754120EC7a6eF81E4c5c835AA603C63Da64693E6` |
| HyperEVM | 999 | `0x754120EC7a6eF81E4c5c835AA603C63Da64693E6` |
| Reactive | 1597 | `0x8888888888888888888888888888888888888888` |
| Robinhood (Chain) | 4663 | `0x476F44b11F5C942c58f4c8E3d0300E5710743585` |
| Base | 8453 | `0xCc780DdE33f56f55dE778D42c930959374a4a068` |
| Arbitrum | 42161 | `0xaee8d2deBaB5bE353bfec167C58a549923892e11` |
| Avalanche | 43114 | `0x8bdfC7e564B90b31c49Cf1079d4c44400F4e14B4` |

Explorers are linked from the docs table to each chain's canonical explorer (Etherscan, BscScan, BaseScan, Arbiscan, Avascan, Uniscan, HyperEVMScan, Robinhood Chain Blockscout, Reactscan) — same source.

**Testnet**

| Chain | Chain ID | Callback proxy (Omni) |
|---|---|---|
| Unichain Sepolia | 1301 | `0x775c9B990ADe401060B78D0e98684eEf8d2466C1` |
| Reactive Lasna | 5318007 | `0x8888888888888888888888888888888888888888` |
| Base Sepolia | 84532 | `0x476F44b11F5C942c58f4c8E3d0300E5710743585` |
| Ethereum Sepolia | 11155111 | `0xAa14d9Cd0f788Ca23d11805986C1d8bd035D23b4` |

> ⚠️ **Legacy table is different.** https://dev.reactive.network/legacy/origins-and-destinations lists the same chain IDs but **different callback proxy addresses** (e.g. Base Sepolia legacy `0xa6eA49Ed671B8a4dfCDd34E36b7a75Ac79B8A5a6`, Ethereum Sepolia legacy `0xc9f36411C9897e7F959D99ffca2a0Ba7ee0D7bDA`, Reactive legacy proxy = the `0xfffFfF` system address). For an Omni Buildathon submission, use the **current** table above. Copying a proxy from a legacy demo / old tutorial is a silent-failure risk.

### 3.3 Faucet — Lasna lREACT (the only faucet in current docs)

Source: https://dev.reactive.network/reactive-mainnet

- There is **no web faucet URL stated** in current docs. The mechanism is a faucet *contract* swap: send Sepolia ETH to a faucet contract and receive lREACT at **1 ETH → 100 lREACT**, max 5 ETH per tx (max 500 lREACT; amounts above 5 ETH are lost).
  - Ethereum Sepolia faucet contract: `0x9b9BB25f1A81078C544C829c5EB7822d747Cf434`
  - Base Sepolia faucet contract: `0x2afaFD298b23b62760711756088F75B7409f5967`
- Terminal route: `cast send <faucet> "request(address)" $WALLET_ADDR --value 0.1ether` on the corresponding Sepolia RPC (full commands on the source page).
- You therefore need Sepolia ETH first (from any standard Sepolia faucet — Reactive docs do **not** name one; specific Sepolia faucet URLs are **UNVERIFIED** from primary sources here).
- Destination-chain gas is separate: callback contracts are funded in the destination chain's native token (ETH on Sepolia/Base Sepolia, etc.), not REACT. — https://dev.reactive.network/callback-contracts
- The Buildathon blog only says "Testnet REACT is available from [Reactive Lasna faucet]" linking into the docs — same mechanism as above. — https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/

---

## 4. Developer workflow

### 4.1 Stack / languages / tooling

- **Solidity only** for contracts in the docs (`^0.8.29` in Omni examples; legacy demos use `>=0.8.0`). No other contract language is documented — any Rust/Move/etc. claim is **UNVERIFIED**. — https://dev.reactive.network/reactive-contracts ; https://dev.reactive.network/callback-contracts
- **Foundry is the documented workflow**: `forge create`, `forge verify-contract --verifier sourcify`, `cast` for funding/debt checks. Hardhat / Remix / Blockscout are stated to "work out of the box" in Omni, but all worked examples are Foundry. — https://dev.reactive.network/ ; https://dev.reactive.network/reactive-contracts ; https://dev.reactive.network/debugging
- Verification is via **Sourcify**, with `--chain-id 1597` (mainnet) or `5318007` (Lasna). — https://dev.reactive.network/reactive-contracts
- Library:
  - Legacy install documented as: `forge install Reactive-Network/reactive-lib` — https://dev.reactive.network/legacy/reactive-library
  - Omni templates/MCP are "built on **reactive-lib-omni**" and Omni code imports from `@reactive/src/...` (`@reactive/src/interfaces/ISystemContract.sol`, `@reactive/src/base/AbstractReactive.sol`, etc.). The exact Omni `forge install` command / remapping is **not stated on the pages opened** — **UNVERIFIED**; get it from the MCP `get_rc_template` output or the reactive-lib-omni repo before scaffolding. — https://dev.reactive.network/reactive-contracts ; https://dev.reactive.network/reactive-mcp
- **Reactive MCP server** (official, v0.1, public, no auth): `https://mcp.rnk.dev/mcp` — tools include `plan_rc` (exact `subscribe()` + topic0, LogRecord mapping, `requestCallbackV_1_0` struct, proxy, deployment order, funding commands), `get_rc_template` (compilable RC or RC+callback pair + Foundry setup + `forge create` commands), `get_network_info`, docs search, and live diagnosis (subscriptions, debt, why a callback didn't arrive). It never takes private keys and never sends transactions. This is the fastest sanctioned scaffolding route. — https://dev.reactive.network/reactive-mcp
- **Reactive Test Lib** for local testing (legacy docs page; Omni adapter status **UNVERIFIED** — at least one Buildathon-era repo vendors an "Omni adapter" around it): `forge install Reactive-Network/reactive-test-lib`, inherit `ReactiveTest`, `triggerAndReact()` runs emit → match → `react()` → callback entirely in `forge test`, with `MockSystemContract` / simulator / `MockCallbackProxy`. — https://dev.reactive.network/legacy/testing

### 4.2 Writing a reactive contract (Omni pattern)

Source: https://dev.reactive.network/reactive-contracts

1. Inherit `AbstractReactive` (supplies `SYSTEM`, `REACTIVE_IGNORE`, `onlySystem`, and `AbstractPayer` payment logic).
2. In the constructor, subscribe:
   ```solidity
   SYSTEM.subscribe(originChainId_, originContract_, topic0_,
                    REACTIVE_IGNORE, REACTIVE_IGNORE, REACTIVE_IGNORE);
   ```
   `subscribe(chainId, contract, topic0, topic1, topic2, topic3)` — each criterion is exact-match only; wildcards: `chainId = 0` (any chain), `contract = address(0)` (any contract), `REACTIVE_IGNORE` (any topic). At least one criterion must be specific. No ranges/comparisons/OR in one subscription — call `subscribe()` once per combination. Subscriptions live in the node, **not in contract storage**, and cannot be read back on-chain.
3. Implement `react(LogRecord memory log_) external onlySystem` — `onlySystem` checks `msg.sender == SYSTEM (0x8888…8888)`, reverting `NotAuthorized` otherwise (without it anyone can feed a fabricated log).
4. Keep it funded (payable constructor / inherited payable `receive()` / `depositTo()`): "What matters is that funds are there before the first event arrives."

Subscriptions can also be added/removed at runtime, including from inside `react()`; `unsubscribe()` must match all six arguments exactly or it "fails silently" and the subscription stays. — same source

### 4.3 Requesting a callback (Omni pattern) + callback contract

Sources: https://dev.reactive.network/reactive-contracts ; https://dev.reactive.network/callback-contracts

```solidity
bytes memory payload = abi.encodeWithSignature("myCallback(address,uint256)", address(0), value_);
SYSTEM.requestCallbackV_1_0(ISystemContract.CallbackConfiguration_V_1_0({
    chainId: destinationChainId, recipient: recipient_,
    gasLimit: CALLBACK_GAS_LIMIT, payload: payload }));
```
- **Reserve the first payload argument as `address`, passed as `address(0)`.** The network overwrites the first 160 bits with the requesting reactive contract's address for authentication. "Forgetting it is the most common way to break a callback." — https://dev.reactive.network/reactive-contracts
- `requestCallbackV_1_0` is the typed wrapper; generic `requestCallback(CallbackVersion, bytes)` exists, `V_1_0` is the only version today. Emitting a legacy `Callback` event "still works … but it's deprecated."
- Minimum callback gas limit **100,000** (requests below are ignored, never delivered); docs examples use 1,000,000. Too-low limits surface as `CallbackFailure` / `InsufficientGas`, not a catchable revert. — https://dev.reactive.network/reactive-contracts ; https://dev.reactive.network/debugging ; https://dev.reactive.network/callback-contracts
- Destination side: inherit `AbstractCallback(callbackProxy_, callbackSender_)` (both immutable), guard every callback method with **both** `onlyServiceProvider` (caller is the proxy) **and** `onlyCallbackSender(reactive_)` (injected address is your RC). A contract cannot be both reactive and callback (single immutable `_SERVICE_PROVIDER` — won't compile). — https://dev.reactive.network/callback-contracts
- **Deployment order is forced:** (1) deploy RC, (2) deploy callback contract with proxy + RC address, (3) set recipient on RC via owner-only setter, (4) fund both. Getting `callbackSender_` wrong is unrecoverable — no setter, redeploy. — https://dev.reactive.network/callback-contracts

### 4.4 CRON (scheduled reactivity)

Source: https://dev.reactive.network/reactive-contracts

- Legacy system contract (`0x0000000000000000000000000000000000fffFfF`) emits `Cron1 / Cron10 / Cron100 / Cron1000 / Cron10000` at every 1 / 10 / 100 / 1,000 / 10,000 blocks (~1s / ~10s / ~2min / ~17min / ~3h at Omni block times), with topic0s listed verbatim on the source page. Subscribe with `chainId = block.chainid`, `contract = LEGACY_SYSTEM_ADDR`.
- Every tick bills you whether or not `react()` does anything; overlapping intervals double-bill (Cron1+Cron10 = two reactive txs every 10th block). "Pick the longest interval that fits, and build in a way to switch it off."

### 4.5 Economy — who pays for what

Sources: https://dev.reactive.network/economy ; https://dev.reactive.network/callback-contracts ; https://dev.reactive.network/reactive-contracts

- Three numbers per contract: **balance** (contract itself), **reserves** (pre-paid credit held by system contract / callback proxy), **debt** (fees owed). Charges consume reserves first; deposits clear debt before adding reserves.
- **Any debt > 0 blocks execution completely** — system contract won't call `react()`, proxy won't deliver callbacks — it goes quiet, not loud. Direct transfers raise balance but do **not** clear debt; use `depositTo()` on the system contract / proxy (works on any contract without its cooperation).
- Reactive side pays in **REACT / lREACT**; callback side pays in the **destination chain's native token, never REACT**, and is billed to the **recipient**, including for failed callbacks. Fee formula, defaults (coefficient 1000, 100k gas surcharge, 50k payment gas budget) and max reactive-tx gas (900,000) are on the Economy page — query on-chain values rather than trusting defaults, as the owner can change them.
- Reactscan shows balance/reserves/debt, subscriptions, triggering origin event, and callback progress per RC — the natural place to evidence the "full loop" tx hashes for submission. — https://dev.reactive.network/reactscan

### 4.6 Demos / examples (official)

- Docs demo index (legacy docs tree — patterns are legacy unless ported): Basic Demo, Uniswap V2 Stop Order, Uniswap V2 Stop-Loss & Take-Profit, Aave Liquidation Protection, Leverage Loop (Aave V3), Automated Prediction Market, Gasless Cross-Chain Atomic Swap, Approval Magic, Hyperlane Demo, CRON Demo. — https://dev.reactive.network/legacy/demos
- GitHub org: `Reactive-Network/reactive-smart-contract-demos`, `Reactive-Network/reactive-lib`, `Reactive-Network/reactive-test-lib`. — https://github.com/Reactive-Network/reactive-smart-contract-demos ; https://dev.reactive.network/legacy/reactive-library ; https://dev.reactive.network/legacy/testing
- No official "starter template repo" is named on the Getting Started page beyond the MCP `get_rc_template` flow — a standalone Omni starter repo is **UNVERIFIED**.

---

## 5. REACT token role

Sources: https://reactive.network/token ; https://blog.reactive.network/react-tokenomics-unveiled-powering-the-future-of-reactive-network/ ; https://dev.reactive.network/economy

- **Gas / transaction fees:** "REACT is used to pay gas fees for executing Reactive transactions" / "pay for all network transactions."
- **Event-log processing fees:** RCs pay in REACT for reactive execution (see §4.5); this is the token's core utility, not a generic gas story.
- **Staking:** "Validators stake $REACT to participate in consensus and earn rewards"; fixed-duration 1/2/3-month pools via the Token Portal per reactive.network/token.
- **Fee burn:** "Network fees are burned" — blog specifies 100% of transaction/processing fees burned, with new REACT minted as validator block rewards, net-deflationary once daily burn exceeds daily mint.
- **Ecosystem incentives:** allocated to dApp development, liquidity, ecosystem programs — and this Buildathon's prizes are paid in REACT.
- Supply figures conflict across Reactive's own pages over time (500M total / 310,256,872 initial circulating in the launch tokenomics post vs "Max Supply 2400M" rendered on the current token page) — **do not quote supply in a submission without re-checking https://reactive.network/token live**. Wrapped REACT (ERC-20, Ethereum) address stated on Reactive blog: `0x817162975186d4D53dBF5a7377dd45376e2D2fc5` — https://blog.reactive.network/react-tokenomics-staking-inflation-rewards-apy-explained/

---

## 6. Is it actually buildable today?

**Verdict: Yes — for a testnet Buildathon loop, with current docs + Foundry + MCP templates, provided you build Omni-native from page one.**

Evidence for:
- Omni mainnet live since 2026-10-28 and Lasna is the mandated Buildathon testnet; current docs are complete for the core loop (subscribe → react → requestCallback → authenticated callback), with debugging and economy pages covering the known failure modes. — https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/ ; https://dev.reactive.network/debugging
- Standard EVM tooling in Omni (no custom RPC/trace hacks), Sourcify verification, Blockscout-based Reactscan with RC-specific views. — https://dev.reactive.network/
- Local simulation exists via Reactive Test Lib (`forge test` full cycle). — https://dev.reactive.network/legacy/testing
- Faucet path is deterministic (Sepolia ETH → lREACT contract swap), not a rate-limited web form. — https://dev.reactive.network/reactive-mainnet

Gaps / risks (all sourced above):
1. **Docs bifurcation (legacy vs Omni)** — different system address, callback mechanism, guards, and proxy addresses. Most tutorials, the GitHub demos, and the legacy docs tree teach the old pattern. Mitigation: scaffold from MCP `get_rc_template` / current docs only; treat every `vmOnly` / `emit Callback` / `0xfffFfF` sighting as legacy.
2. **Omni library packaging is under-documented on the web pages** — `reactive-lib-omni` is named, but the exact install/remapping was not on the pages opened (**UNVERIFIED**). Confirm from the MCP template or repo before estimating build time.
3. **Small supported testnet surface:** only 4 testnets (Lasna, Base Sepolia, Ethereum Sepolia, Unichain Sepolia). Every Second Counts is narrower still: Base/Unichain Sepolia only.
4. **Funding is a two-sided, ongoing obligation:** RC in lREACT + callback contract in destination native token, reserves vs debt semantics, silent halt on any debt. Demo-day failure mode #1 will be an unfunded / in-debt contract, not code.
5. **Latency claims need measuring, not assuming:** organiser demands full-loop latency numbers for Every Second Counts; Base Sepolia is 200ms, Lasna ~1s — the Reactive leg dominates. No end-to-end latency SLA is published in docs (**UNVERIFIED**).
6. **MCP is v0.1** — "expect tools and report formats to evolve." Useful accelerator, not a dependency to trust blindly; verify generated contracts against the docs pages. — https://dev.reactive.network/reactive-mcp
7. **No-code route exists but is legacy-adjacent:** "Reactor" no-code automation (blog) and the Set It and Forget It track lower the bar, but a judged submission still needs a public repo, deployed addresses, and loop tx hashes — a pure no-code entry's eligibility to evidence all three is **UNVERIFIED** from primary sources opened. — https://blog.reactive.network/reactor-no-code-automation-for-defi-cross-chain-workflows-and-beyond/
8. Testnet status pages / uptime SLAs: **UNVERIFIED** — no status page was found in primary docs opened. Sequencer ingestion state is queryable via MCP `get_network_info` ("whether the sequencer is ingesting origin-chain events right now"). — https://dev.reactive.network/reactive-mcp

### Hard parts, ranked for a hackathon build

1. Getting the Omni-vs-legacy pattern right (system address, `onlySystem`, `requestCallbackV_1_0`, current proxy addresses).
2. The first-argument payload reservation + dual-guard callback authentication.
3. Deployment-order cycle (RC → callback → setter) and immutable `callbackSender_` (mistake = redeploy).
4. Two-sided funding / reserves / debt babysitting through judging — judges re-running a demo days later will hit a dead contract if reserves drain; over-fund and expose `coverDebt()` / document `depositTo()` top-ups.
5. Subscription precision: exact-match topics only, no ranges — price-threshold logic must live *inside* `react()` decoding logs (e.g. Uniswap `Sync` reserves), not in the subscription filter.
6. Evidencing the loop: capturing origin tx → reactive tx → callback tx hashes (Reactscan) plus measured latency, as the Execution criterion gates all other scoring.

---

## Source index (primary only)

- Docs home / Legacy-vs-Omni: https://dev.reactive.network/
- Reactive Contracts: https://dev.reactive.network/reactive-contracts
- Callback Contracts: https://dev.reactive.network/callback-contracts
- Origins & Destinations (Omni): https://dev.reactive.network/origins-and-destinations
- Origins & Destinations (Legacy): https://dev.reactive.network/legacy/origins-and-destinations
- Mainnet / Lasna + faucet: https://dev.reactive.network/reactive-mainnet
- Economy: https://dev.reactive.network/economy
- Debugging: https://dev.reactive.network/debugging
- Reactscan: https://dev.reactive.network/reactscan
- Reactive MCP: https://dev.reactive.network/reactive-mcp
- Legacy library / testing / demos: https://dev.reactive.network/legacy/reactive-library ; https://dev.reactive.network/legacy/testing ; https://dev.reactive.network/legacy/demos
- Buildathon (organiser): https://blog.reactive.network/reactive-omni-buildathon-thirty-days-to-find-out-what-one-second-buys/
- Omni Lasna launch: https://blog.reactive.network/reactives-next-chapter-starts-testnet-launch-team-news/
- IoC explainers: https://blog.reactive.network/reactivity-and-inversion-of-control-key-concepts-of-reactive-smart-contracts/ ; https://blog.reactive.network/reactive-network-the-inversion-of-control-662a418b9b152d001a7cd006/
- Token: https://reactive.network/token ; https://blog.reactive.network/react-tokenomics-unveiled-powering-the-future-of-reactive-network/
- GitHub demos: https://github.com/Reactive-Network/reactive-smart-contract-demos
