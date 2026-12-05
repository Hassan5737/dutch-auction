# Dutch Auction

A Dutch Auction smart contract implemented in Solidity using Foundry.

## Overview

A Dutch Auction is an auction mechanism where the price starts at a high initial value and gradually decreases over time until a buyer purchases the item or the auction reaches its minimum price.

This project explores how to implement a Dutch Auction using Solidity, with a focus on smart contract logic, time-based price calculations, and secure ETH payments.

## Learning Objectives

- Understand how Dutch Auctions work.
- Implement auction state variables and constructor logic.
- Calculate the current auction price based on elapsed time.
- Implement the buying mechanism.
- Handle ETH transfers securely.
- Write and run smart contract tests using Foundry.

## Project Structure

```text
dutch-auction/
├── src/
│   └── DutchAuction.sol
├── test/
│   └── DutchAuction.t.sol
├── script/
│   └── DutchAuction.s.sol
├── foundry.toml
├── .gitignore
└── README.md
```

## Tech Stack

- Solidity
- Foundry
- Forge
- Ethereum

## Getting Started

Clone the repository:

```bash
git clone https://github.com/Hassan5737/dutch-auction.git
cd dutch-auction
```

Install dependencies:

```bash
forge install
```

Build the project:

```bash
forge build
```

Run tests:

```bash
forge test
```

## Development Progress

- [ ] Understand Dutch Auction mechanics.
- [ ] Define contract state variables.
- [ ] Implement the constructor.
- [ ] Implement current price calculation.
- [ ] Implement the buy function.
- [ ] Write and run tests.
- [ ] Deploy the contract to Sepolia.
- [ ] Verify the deployed contract.

## Network

Deployment target: Ethereum Sepolia Testnet

## Resources

- [Solidity Documentation](https://docs.soliditylang.org/)
- [Foundry Book](https://book.getfoundry.sh/)
- [Ethereum Documentation](https://ethereum.org/developers/docs/)

---

This project is part of my ongoing journey to deepen my understanding of Solidity, smart contract development, and Ethereum.