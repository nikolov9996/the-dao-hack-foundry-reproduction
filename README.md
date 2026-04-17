# The DAO Reentrancy

## This is created to show the new Web3 developers and/or security researchers the first significant hack that causes loses of ~50M.

## There is 2 paths in this repo:

1. `The historic reproduction` of the DAO hack on a mainnet fork
2. `Local Lab` where you can experiment with the rounds and amounts of the hack.

## Strait to the point now - Core Concepts

**The Vulnerability**: The DAO's `splitDAO()` function transferred ETH before zeroing the caller's balance, enabling reentrancy attacks.

**The Bug Pattern**:

```
1. External call sends ETH
2. Attacker code re-enters during transfer
3. Vulnerable function executes again against unsettled state
4. Attacker drains funds repeatedly
```

## Historical Reproduction

A mainnet fork replay using real historical contracts and state from June 2016 (blocks 1718494-1718497). The test advances to the exact pre-exploit state and executes the attack through the original attacker contract.

**Key addresses**:

- The DAO: `0xBB9bc244D798123fDe783fCc1C72d3Bb8C189413`
- Attacker helper: `0xC0ee9dB1a9E07cA63E4fF0d5FB6F86Bf68D47b89`
- Exploit tx: `0x0ec3f2488a93839524add10ea229e773f6bc891b4eb4794c3337d4495263790b`
- Expected drain: `2,322.509082843435582024 ETH`

## Local Lab Implementation

A simplified, editable version with the core bug isolated. Perfect for experimentation and understanding how recursion depth affects fund drainage.

**Adjustable parameter**: `rounds` controls re-entry attempts. Example outcomes:

- `rounds = 3` drains `3 ETH` (from `1 ETH` seed)

## Setup & Execution

```bash
forge install
```

**Note** Here is the part where you need to add your API key for the mainnet fork, I'm using `alchemy` as you can see from the `.env.example`

```bash
cp .env.example .env
source .env
```

Run historical reproduction:

```bash
forge test --match-test testFork_ExecuteTheDaoHack -vvvv
```

Run local lab tests:

Enjoy inspecting how classic reentrancy works :)

```bash
forge test --match-test testLab_MultipleRounds -vvvv
```

## File References

- Historical test: `test/TheDaoHack.t.sol`
- Local lab: `src/LocalDaoLab.sol`, `src/LocalDaoAttacker.sol`, `test/LocalDaoLab.t.sol`
- Helper: `src/HistoricalDaoAttackHelperReadable.sol`

## Observables

The test intentionally keeps runtime output minimal. It logs only:

- The DAO balance before the attack
- the stolen funds in that exploit round
- The DAO balance after the attack
