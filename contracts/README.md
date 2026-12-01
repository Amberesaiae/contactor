# Contactor contracts — cross-chain allocation contact

| Contract | Where | Role |
|---|---|---|
| `RuleRegistry` | origin chain | user signs `setRule(heavy, park, maxBps, midBps, cooldown, slippageBps)`; emits `RuleSet` |
| `TrimVault` | each chain (Base Sepolia, Unichain Sepolia, ...) | custody; reports ABSOLUTE balances (`HoldingSet`); executes `trim` callback; never reverts on business rules (`Skipped(code)`); user can always withdraw / pause |
| `AllocationContact` | Reactive Lasna | mirrors holdings from every vault, values them from oracle events, trims the heaviest chain to the band middle when one asset exceeds `maxBps` of the whole portfolio |
| `mocks/Mocks.sol` | testnet only | open-mint ERC-20, price oracle, oracle-priced swapper |

Why absolute reports instead of `Transfer` deltas: see `research/05-field-synthesis.md` §2.

## Build and test
Foundry 1.5+, solc 0.8.29, Omni lib vendored in `lib/reactive-lib-omni` (`reactive-lib-omni` HEAD, 2026-12-01).
```bash
cd contracts
forge test            # add --offline --use <path-to-solc-0.8.29> if the solc download host is blocked
```
`test/AllocationContact.t.sol` feeds real emitted logs into `react()` through a mock system contract (etched at `0x8888…8888`) and executes the callback the way the proxy does (first payload argument is `address(0)`).

## Status (2026-12-01)
Local loop green (16 tests incl. a 256-run fuzz: mirrored tally == vault balances). NOT yet deployed; no testnet transaction hashes exist yet.
