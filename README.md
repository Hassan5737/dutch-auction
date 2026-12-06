# Dutch Auction Smart Contract

A Dutch Auction implementation built with Solidity and Foundry, featuring a time-based declining price mechanism for NFT sales.

The auction starts at a predefined price and decreases continuously over time until a buyer accepts the current price and purchases the NFT.

## Contract & Deployment

| Detail | Value |
|---|---|
| Network | Ethereum Sepolia |
| Contract | `0xED37b338063213d9007F35Cec948D3CCaf02cdB5` |
| NFT Contract | `0x9b3FDaEa3b4f2C4732Cb932a45aE49bDb4b6edfE` |
| NFT Token ID | `0` |
| Auction Duration | 100 seconds |
| Solidity Version | 0.8.37 |
| Test Results | 20 passed, 0 failed |

**Deployment & Verification Links**

- [View Contract on Etherscan](https://sepolia.etherscan.io/address/0xED37b338063213d9007F35Cec948D3CCaf02cdB5)
- [View Contract on Blockscout](https://eth-sepolia.blockscout.com/address/0xED37b338063213d9007F35Cec948D3CCaf02cdB5)
- [View Verified Source on Sourcify](https://repo.sourcify.dev/contracts/full_match/11155111/0xED37b338063213d9007F35Cec948D3CCaf02cdB5/)
- [View the NFT Contract](https://sepolia.etherscan.io/address/0x9b3FDaEa3b4f2C4732Cb932a45aE49bDb4b6edfE)

---

## Table of Contents

- [Overview](#overview)
- [How Dutch Auctions Work](#how-dutch-auctions-work)
- [Key Features](#key-features)
- [Architecture](#architecture)
- [Auction Lifecycle](#auction-lifecycle)
- [Pricing Mechanism](#pricing-mechanism)
- [Smart Contract Design](#smart-contract-design)
- [Testing](#testing)
- [Deployment](#deployment)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Known Limitations](#known-limitations)
- [Future Improvements](#future-improvements)
- [Technology Stack](#technology-stack)
- [Related Projects](#related-projects)
- [Author](#author)

---

## Overview

This project implements a Dutch Auction mechanism for selling an ERC-721 NFT.

Unlike a traditional English Auction, where participants compete by increasing their bids, a Dutch Auction begins with a high asking price that decreases over time.

The first buyer willing to accept the current price purchases the NFT and ends the auction.

The project focuses on implementing the auction's core logic, handling ETH payments, transferring NFT ownership, validating auction states, and testing important success and failure scenarios.

## How Dutch Auctions Work

A Dutch Auction follows a declining-price model:

1. The seller deploys the auction contract with an NFT, starting price, and discount rate.
2. The seller approves the auction contract to transfer the NFT.
3. The seller starts the auction.
4. The price decreases as time passes.
5. A buyer accepts the current price by calling `buy()` and sending enough ETH.
6. The NFT is transferred to the buyer, and the seller receives the payment.

The first successful purchase completes the auction.

## Key Features

- Time-based declining NFT price.
- Configurable starting price and discount rate.
- Fixed auction duration.
- Seller-only auction initialization.
- ERC-721 NFT custody during the auction.
- Automatic ETH payment to the seller.
- Automatic refund of excess ETH.
- Auction state validation.
- Protection against multiple successful purchases.
- Customizable deployment parameters.

## Architecture

The auction contract interacts with an external ERC-721 NFT contract.

The seller authorizes the auction contract to transfer the NFT, then starts the auction. The auction contract holds the NFT while buyers can purchase it at the dynamically calculated price.

After a successful purchase, the contract transfers the payment to the seller and the NFT to the buyer.

```mermaid
flowchart TD
    A[Seller] -->|Approve NFT| B[NFT Contract]
    A -->|Start Auction| C[Dutch Auction]
    B -->|Transfer NFT| C
    D[Buyer] -->|Check Current Price| C
    D -->|Buy with ETH| C
    C -->|Transfer Payment| A
    C -->|Transfer NFT| D
```

## Auction Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Created
    Created --> Active: Seller calls start()
    Active --> Completed: Buyer calls buy()
    Active --> Expired: Duration reaches 100 seconds
    Completed --> [*]
    Expired --> [*]
```

The current implementation does not include an NFT recovery transition after expiration. See [Known Limitations](#known-limitations).

## Pricing Mechanism

The current price is calculated using the following formula:

\[
CurrentPrice = StartingPrice - (DiscountRate \times TimeElapsed)
\]

Where:

- `StartingPrice` is the initial auction price.
- `DiscountRate` is the price reduction per second.
- `TimeElapsed` is the time passed since the auction started.

### Example Configuration

| Parameter | Value |
|---|---:|
| Starting Price | 0.1 ETH |
| Discount Rate | 0.001 ETH / second |
| Duration | 100 seconds |

### Example Price Progression

| Elapsed Time | Current Price |
|---:|---:|
| 0 seconds | 0.100 ETH |
| 25 seconds | 0.075 ETH |
| 50 seconds | 0.050 ETH |
| 75 seconds | 0.025 ETH |
| 99 seconds | 0.001 ETH |

The auction accepts purchases only before its expiration timestamp.

## Smart Contract Design

The main contract is implemented in `src/DutchAuction.sol`.

### State Variables

| Variable | Purpose |
|---|---|
| `nft` | Reference to the ERC-721 NFT contract |
| `nftId` | Token ID being auctioned |
| `seller` | Address that deployed the auction |
| `startingPrice` | Initial auction price |
| `discountRate` | Price reduction per second |
| `startAt` | Auction start timestamp |
| `expiresAt` | Auction expiration timestamp |
| `started` | Indicates whether the auction has started |
| `stopped` | Indicates whether the auction has completed |

### Main Functions

**`start()`**

- Can only be called by the seller.
- Prevents starting the auction more than once.
- Records the start and expiration timestamps.
- Transfers the NFT into the auction contract.

**`getPrice()`**

- Calculates the current price based on elapsed time.
- Requires the auction to have started.

**`buy()`**

- Validates the auction state and expiration.
- Checks that the buyer sent enough ETH.
- Prevents subsequent purchases.
- Refunds excess ETH.
- Transfers the payment to the seller.
- Transfers the NFT to the buyer.

### Events

- `Start`: Emitted when the auction begins.
- `Buy`: Emitted after a successful purchase.

## Testing

The project includes Foundry tests covering the main auction functionality, state transitions, payment handling, and failure scenarios.

### Test Results

**20 tests passed, 0 failed, 0 skipped.**

The test suite covers:

| Category | Scenarios |
|---|---|
| Constructor | Initial values and invalid starting price |
| Auction Start | Successful start, unauthorized caller, repeated start |
| Price Calculation | Before start, initial price, declining price |
| Successful Purchase | NFT transfer, seller payment, exact payment |
| Refund Handling | Excess ETH refund |
| Validation | Insufficient ETH, expired auction, completed auction |
| Failure Handling | Failed refund and failed seller payment |
| NFT Authorization | Unauthorized NFT transfer |

Run the tests with:

```bash
forge test -vv
```

Build the project with:

```bash
forge build
```

## Deployment

The contract is deployed on the Ethereum Sepolia test network.

The deployed contract was verified successfully.

To deploy your own instance, configure the required environment variables and use:

```bash
make deploy
```

To verify a deployment:

```bash
make verify
```

See the [Getting Started](#getting-started) section for configuration details.

## Project Structure

```text
dutch-auction/
├── src/
│   └── DutchAuction.sol
├── test/
│   ├── DutchAuction.t.sol
│   └── Mocks.sol
├── Makefile
├── foundry.toml
├── .gitignore
└── README.md
```

## Getting Started

### Prerequisites

- [Git](https://git-scm.com/)
- [Foundry](https://getfoundry.sh/)

### Clone the Repository

```bash
git clone https://github.com/Hassan5737/dutch-auction.git
cd dutch-auction
```

### Install Dependencies

```bash
forge install
```

### Configure Environment Variables

Create a local `.env` file:

```env
RPC_URL=
STARTING_PRICE=
DISCOUNT_RATE=
NFT_ADDRESS=
NFT_ID=
CONTRACT_ADDRESS=
ETHERSCAN_API_KEY=
```

Do not commit `.env` or expose private keys, passwords, or API credentials.

### Build and Test

```bash
forge build
forge test -vv
```

## Known Limitations

The current implementation is intentionally minimal and has several limitations:

- **No NFT recovery after expiration:** If the auction expires without a successful purchase, the NFT remains held by the auction contract. There is currently no function allowing the seller to reclaim it.
- **Fixed auction duration:** The duration is defined as a constant rather than being configurable for each deployment.
- **Single NFT per auction:** Each auction instance handles one NFT token ID.
- **Minimal ERC-721 interface:** The contract uses `transferFrom()` and does not implement additional NFT-related functionality.

These limitations are documented to make the current implementation and its trade-offs clear.

## Future Improvements

- Add a seller-only NFT recovery function after auction expiration.
- Support configurable auction durations.
- Improve price handling after expiration.
- Expand support for different NFT standards and workflows.
- Add additional security-focused tests and edge-case coverage.

## Technology Stack

- **Solidity 0.8.37** — Smart contract development.
- **Foundry** — Compilation, testing, deployment, and verification.
- **Ethereum Sepolia** — Testnet deployment.
- **ERC-721** — NFT ownership and transfers.
- **Etherscan / Blockscout / Sourcify** — Contract verification and inspection.

## Related Projects

This project is part of a broader journey exploring NFT standards and auction mechanisms.

- [ERC-721 NFT Project](https://github.com/Hassan5737/erc721-nft-project) — NFT creation, minting, and IPFS metadata.
- [English Auction](https://github.com/Hassan5737/english-auction) — An English Auction implementation with increasing bids and withdrawal-based refunds.
- [Dutch Auction](https://github.com/Hassan5737/dutch-auction) — This repository, implementing a declining-price auction.

## Author

**Hassan Ahmed Hassan**

Software Engineer focused on Backend Engineering, Blockchain, and Web3 development.

- [GitHub](https://github.com/Hassan5737)
- [LinkedIn](https://www.linkedin.com/in/hassan-ahmed-assad/)
- [Medium](https://medium.com/@hasanhazem2016)
