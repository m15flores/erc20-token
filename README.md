# MyToken (MTK) — ERC20 Smart Contract

A simple ERC20 token built with [Foundry](https://book.getfoundry.sh/), featuring owner-restricted minting and token burning.

Built as a hands-on exercise to practice the Foundry toolchain (Forge, Anvil, Cast) and Solidity fundamentals: inheritance, access control, and OpenZeppelin standard contracts.

## Features

- **ERC20 standard** — implements the standard token interface (transfers, allowances, balances) via [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/).
- **Access Control** — only the contract owner can mint new tokens, enforced via OpenZeppelin's `Ownable`.
- **Burnable** — any token holder can burn their own tokens (or tokens they've been approved to spend), via `ERC20Burnable`.

## Tech Stack

- [Solidity](https://soliditylang.org/) `^0.8.20`
- [Foundry](https://book.getfoundry.sh/) (Forge, Anvil, Cast)
- [OpenZeppelin Contracts](https://github.com/OpenZeppelin/openzeppelin-contracts)

## Project Structure

```
├── src/
│   └── MyToken.sol          # ERC20 + Ownable + Burnable token contract
├── script/
│   └── MyToken.s.sol        # Deployment script
├── test/
│   └── MyToken.t.sol        # Test suite (Forge)
├── foundry.toml
└── remappings.txt
```

## Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed (`forge`, `anvil`, `cast`)

### Install dependencies

```bash
forge install
```

### Build

```bash
forge build
```

### Run tests

```bash
forge test -vv
```

The test suite covers:
- Initial supply and token metadata (name, symbol, decimals)
- Owner-only minting (success and unauthorized-caller revert)
- Transfers and `transferFrom` / allowance flow
- Burning own tokens and `burnFrom`
- Edge case: minting to the zero address

### Deploy locally (Anvil)

Start a local blockchain in one terminal:

```bash
anvil
```

In another terminal, deploy using one of the pre-funded Anvil accounts:

```bash
forge script script/MyToken.s.sol \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast \
  --private-key <anvil-private-key>
```

### Interact with the deployed contract (Cast)

```bash
# Read the token name
cast call <contract-address> "name()" --rpc-url http://127.0.0.1:8545

# Read a balance
cast call <contract-address> "balanceOf(address)" <address> --rpc-url http://127.0.0.1:8545
```

## Contract Overview

```solidity
contract MyToken is ERC20, ERC20Burnable, Ownable {
    constructor(uint256 initialSupply) ERC20("MyToken", "MTK") Ownable(msg.sender) {
        _mint(msg.sender, initialSupply);
    }

    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }
}
```

- The deployer receives the full `initialSupply` at deployment.
- Only the owner can call `mint` to create new tokens.
- `burn` / `burnFrom` are inherited from `ERC20Burnable` and available to any holder.

## License

MIT