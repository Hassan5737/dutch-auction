# Dutch Auction

A Dutch Auction smart contract built with Solidity and Foundry, deployed and verified on the Ethereum Sepolia testnet.

This project implements a time-based NFT auction where the price starts high and decreases continuously until a buyer purchases the NFT or the auction expires. It demonstrates smart contract design, time-dependent pricing, NFT escrow, ETH settlement, automated testing, and integration with an independently developed ERC-721 NFT collection.

## Overview

A Dutch Auction is an auction mechanism in which an item's price begins at a predefined starting price and decreases over time according to a fixed discount rate.

Instead of competing by submitting increasingly higher bids, buyers decide when the current price is acceptable and purchase the item by paying the required amount.

In this implementation:

- The seller deploys the auction with an NFT, starting price, and discount rate.
- The seller approves the auction contract to transfer the NFT.
- The seller starts the auction, transferring the NFT into the auction contract.
- The price decreases every second according to the configured discount rate.
- A buyer can purchase the NFT by paying at least the current price.
- Any excess ETH is refunded to the buyer.
- The seller receives the final purchase price.
- The NFT is transferred to the buyer, and the auction is marked as completed.

The auction has a fixed duration of 100 seconds.

## Key Features

- Dutch Auction mechanism with time-based price reduction.
- Configurable starting price and discount rate.
- ERC-721 NFT integration through a minimal interface.
- NFT escrow during the auction.
- Seller-controlled auction initialization.
- Real-time price calculation using `block.timestamp`.
- ETH payments through low-level calls.
- Automatic refund of excess ETH.
- Protection against repeated purchases.
- Auction expiration enforcement.
- Event emission for auction initialization and successful purchases.
- Automated testing with Foundry.
- Deployment to Ethereum Sepolia.
- Contract verification on Etherscan, Blockscout, and Sourcify.
- Integration with an NFT collection developed in a previous project.

## Architecture

The project consists of a Dutch Auction contract that interacts with an external ERC-721 NFT contract.

The auction contract does not implement NFT ownership or minting. Instead, it relies on the existing NFT contract to manage ownership and token transfers.

```mermaid
flowchart TD
    Seller[Seller]
    Buyer[Buyer]
    Auction[DutchAuction Contract]
    NFT[HassanNFT ERC-721 Contract]

    Seller -->|Approves and starts auction| Auction
    Auction -->|Transfers NFT into escrow| NFT
    Buyer -->|Pays current price in ETH| Auction
    Auction -->|Refunds excess ETH| Buyer
    Auction -->|Transfers purchase price| Seller
    Auction -->|Transfers NFT to buyer| NFT
```

### Auction Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Created
    Created --> Active: Seller starts auction
    Active --> Completed: Buyer purchases NFT
    Active --> Expired: 100 seconds elapsed
    Completed --> [*]
    Expired --> [*]
```

The contract uses two boolean state variables:

| Variable | Purpose |
|---|---|
| `started` | Indicates whether the auction has started |
| `stopped` | Indicates whether the auction has been completed through a successful purchase |

## Price Calculation

The auction price decreases linearly over time.

The price is calculated using:

\[
P(t) = P_0 - (D \times t)
\]

Where:

- \(P(t)\) is the current auction price.
- \(P_0\) is the starting price.
- \(D\) is the discount rate per second.
- \(t\) is the elapsed time since the auction started.

The contract calculates the elapsed time using:

```solidity
uint256 timeElapsed = block.timestamp - startAt;
uint256 discount = discountRate * timeElapsed;

return startingPrice - discount;
```

### Example

The deployed contract was configured with:

| Parameter | Value |
|---|---:|
| Starting Price | 0.1 ETH |
| Discount Rate | 0.001 ETH per second |
| Auction Duration | 100 seconds |

The price progression is:

| Elapsed Time | Current Price |
|---:|---:|
| 0 seconds | 0.100 ETH |
| 10 seconds | 0.090 ETH |
| 20 seconds | 0.080 ETH |
| 30 seconds | 0.070 ETH |
| 40 seconds | 0.060 ETH |
| 50 seconds | 0.050 ETH |
| 60 seconds | 0.040 ETH |
| 70 seconds | 0.030 ETH |
| 80 seconds | 0.020 ETH |
| 90 seconds | 0.010 ETH |
| 99 seconds | 0.001 ETH |

<text> </text>

<text>**Important:** The auction accepts purchases only while `block.timestamp < expiresAt`. Therefore, the price reaching zero at the 100-second boundary does not mean a buyer can purchase the NFT at zero ETH.</text>

## Smart Contract Design

The main contract is `DutchAuction.sol`.

### State Variables

| Variable | Visibility | Purpose |
|---|---|---|
| `DURATION` | Private constant | Defines the auction duration (100 seconds) |
| `nft` | Public immutable | Address of the ERC-721 contract |
| `nftId` | Public immutable | Token ID being auctioned |
| `seller` | Public immutable | Address of the auction creator |
| `startingPrice` | Public immutable | Initial NFT price |
| `discountRate` | Public immutable | Price reduction per second |
| `startAt` | Public | Auction start timestamp |
| `expiresAt` | Public | Auction expiration timestamp |
| `started` | Public | Auction initialization status |
| `stopped` | Public | Auction completion status |

### Constructor

The constructor receives:

- Starting price.
- Discount rate.
- NFT contract address.
- NFT token ID.

It records the seller and initializes the auction configuration.

It also validates that the starting price is sufficient to cover the maximum discount over the entire auction duration:

```solidity
require(
    _startingPrice >= _discountRate * DURATION,
    "starting price < min"
);
```

This prevents the price calculation from underflowing during the auction's valid time window.

### `start()`

Starts the auction.

The function:

1. Ensures that the caller is the seller.
2. Prevents the auction from being started more than once.
3. Records the starting timestamp.
4. Calculates the expiration timestamp.
5. Emits the `Start` event.
6. Transfers the NFT from the seller into the auction contract.

The seller must approve the auction contract before calling `start()`.

### `getPrice()`

Returns the current NFT price based on the elapsed time since the auction started.

The function is public and read-only.

### `buy()`

Allows a buyer to purchase the NFT.

The function:

1. Ensures that the auction has started.
2. Ensures that the auction has not already been completed.
3. Rejects purchases after expiration.
4. Calculates the current price.
5. Checks that the buyer has sent sufficient ETH.
6. Marks the auction as completed.
7. Refunds any excess ETH to the buyer.
8. Transfers the purchase price to the seller.
9. Transfers the NFT to the buyer.
10. Emits the `Buy` event.

The auction uses `call` for ETH transfers and checks the success of both the refund and seller payment.

## Security Considerations

The implementation includes several important checks:

- Only the seller can start the auction.
- The auction can only be started once.
- Purchases are rejected before initialization.
- Purchases are rejected after expiration.
- Purchases are rejected after a successful sale.
- Buyers must provide sufficient ETH.
- Excess ETH is refunded.
- Failed ETH transfers revert the transaction.
- The auction is marked as completed before performing external payment calls, preventing a second successful purchase through reentrant calls.

### Current Design Limitations

This implementation intentionally keeps the auction mechanism minimal. Some production-level considerations remain outside its current scope:

- There is no cancellation or recovery function if the auction expires without a buyer. In that case, the NFT remains held by the auction contract.
- The auction duration is fixed at 100 seconds rather than configurable.
- The contract uses a minimal ERC-721 interface and `transferFrom`, rather than implementing the complete ERC-721 standard.
- The contract has not undergone an independent security audit.

These limitations are important considerations for any future production-oriented version.

## Automated Testing

The project uses Foundry to test the auction's behavior, state transitions, pricing logic, NFT transfers, and ETH settlement.

Run the test suite:

```bash
forge test -vvv
```

### Test Coverage

The test suite contains 20 passing tests covering:

| Test Area | Verified Behavior |
|---|---|
| Constructor | Initial state and configured values |
| Constructor Validation | Rejects an insufficient starting price |
| Auction Initialization | Successful start and NFT escrow |
| Seller Authorization | Rejects unauthorized callers |
| Auction State | Prevents starting the auction twice |
| Initial Price | Returns the starting price |
| Price Calculation | Correct price reduction over time |
| NFT Purchase | Transfers NFT ownership to the buyer |
| ETH Settlement | Transfers the purchase price to the seller |
| Excess ETH | Refunds the buyer's remaining ETH |
| Discounted Purchase | Allows buying at the reduced price |
| Purchase Validation | Rejects purchases before initialization |
| Payment Validation | Rejects insufficient ETH |
| Expiration | Rejects purchases after the deadline |
| Completion | Prevents additional purchases |
| Refund Failure | Reverts when the buyer rejects the refund |
| Seller Payment Failure | Reverts when the seller rejects ETH |
| NFT Ownership | Checks unauthorized NFT transfers |

### Latest Test Results

```text
Ran 20 tests for test/DutchAuction.t.sol:DutchAuctionTest

20 passed; 0 failed; 0 skipped

Test suite completed successfully.
```

## Deployment

The contract was successfully deployed to the Ethereum Sepolia testnet using Foundry.

<text> </text>

| Deployment Detail | Value |
|---|---|
| Network | Ethereum Sepolia |
| Chain ID | `11155111` |
| Contract | `DutchAuction` |
| Compiler | Solidity `0.8.37` |
| Deployer | `0x708f5b324aCcC61c9bfc30bF10653783e3680d4E` |
| Contract Address | `0xED37b338063213d9007F35Cec948D3CCaf02cdB5` |
| Starting Price | `0.1 ETH` |
| Discount Rate | `0.001 ETH / second` |
| NFT Contract | `0x9b3FDaEa3b4f2C4732Cb932a45aE49bDb4b6edfE` |
| NFT Token ID | `0` |
| Auction Duration | `100 seconds` |

### Contract Verification

The deployed contract was successfully verified.

- [Etherscan: Verified Contract](https://sepolia.etherscan.io/address/0xED37b338063213d9007F35Cec948D3CCaf02cdB5)
- [Blockscout: Contract Details](https://eth-sepolia.blockscout.com/address/0xED37b338063213d9007F35Cec948D3CCaf02cdB5)
- [Sourcify: Full Match Verification](https://repo.sourcify.dev/contracts/full_match/11155111/0xED37b338063213d9007F35Cec948D3CCaf02cdB5/)

## Deployment Configuration

The project uses a Makefile to simplify deployment and contract verification.

### Environment Variables

Create a local `.env` file:

```env
RPC_URL=YOUR_SEPOLIA_RPC_URL

STARTING_PRICE=100000000000000000
DISCOUNT_RATE=1000000000000000

NFT_ADDRESS=0x9b3FDaEa3b4f2C4732Cb932a45aE49bDb4b6edfE
NFT_ID=0

CONTRACT_ADDRESS=YOUR_DEPLOYED_CONTRACT_ADDRESS
ETHERSCAN_API_KEY=YOUR_ETHERSCAN_API_KEY
```

The `.env` file is excluded from version control. Never commit private keys, API keys, or other sensitive credentials.

The deployment uses a locally configured Foundry keystore account named `hassanAccount`.

### Deploy

```bash
make deploy
```

### Verify

After deployment, configure `CONTRACT_ADDRESS` in `.env` and run:

```bash
make verify
```

The Makefile uses Foundry's `forge create` for deployment and `forge verify-contract` for verification.

## Technology Stack

| Technology | Purpose |
|---|---|
| Solidity | Smart contract implementation |
| Foundry | Development, compilation, testing, and deployment |
| Forge | Contract testing and deployment commands |
| Ethereum Sepolia | Deployment and testing network |
| ERC-721 | NFT ownership and transfer standard |
| Git & GitHub | Version control and project documentation |
| Etherscan | Contract verification and blockchain exploration |
| Blockscout | Alternative blockchain explorer |
| Sourcify | Source code verification |

## Project Ecosystem

One of the main goals of this project is to demonstrate how independently developed smart contracts can work together as part of a larger Ethereum ecosystem.

Rather than treating every project as an isolated exercise, this project reuses an NFT collection deployed in an earlier project and integrates it into two different auction mechanisms.

### 1. ERC-721 NFT Project

**Repository:** [erc721-nft-project](https://github.com/Hassan5737/erc721-nft-project)

This project implements `HassanNFT`, an ERC-721 NFT collection using OpenZeppelin's `ERC721URIStorage`.

It covers:

- ERC-721 implementation and NFT minting.
- Token ID management.
- Individual token metadata.
- IPFS-based image and metadata storage.
- Pinata integration.
- Foundry testing and Sepolia deployment.

**Deployed NFT Contract:**

`0x9b3FDaEa3b4f2C4732Cb932a45aE49bDb4b6edfE`

[View HassanNFT on Sepolia Etherscan](https://sepolia.etherscan.io/address/0x9b3FDaEa3b4f2C4732Cb932a45aE49bDb4b6edfE)

### 2. English Auction Project

**Repository:** [english-auction](https://github.com/Hassan5737/english-auction)

This project implements an English Auction mechanism for selling an ERC-721 NFT.

It supports:

- Increasing ETH bids.
- Tracking the highest bidder.
- Refunding previous bidders through a withdrawal mechanism.
- Auction expiration and final settlement.
- Returning the NFT to the seller if no bids are placed.

The project also integrates the same `HassanNFT` collection.

**Deployed Auction Contract:**

`0x60A26d0D8dFf09B0B911e9c02FFe25AA7C70eA54`

[View English Auction on Sepolia Etherscan](https://sepolia.etherscan.io/address/0x60A26d0d8dff09b0b911e9c02ffe25aa7c70ea54)

### 3. Dutch Auction Project

**Repository:** [dutch-auction](https://github.com/Hassan5737/dutch-auction)

This project implements a Dutch Auction mechanism using the same NFT collection.

Unlike the English Auction, the price decreases over time, allowing buyers to purchase the NFT at the current asking price.

**Deployed Auction Contract:**

`0xED37b338063213d9007F35Cec948D3CCaf02cdB5`

[View Dutch Auction on Sepolia Etherscan](https://sepolia.etherscan.io/address/0xED37b338063213d9007F35Cec948D3CCaf02cdB5)

### Ecosystem Architecture

```mermaid
flowchart TB
    NFT["HassanNFT ERC-721 Collection<br/>Sepolia Deployment"]

    NFT --> EA["English Auction<br/>Increasing-price mechanism"]
    NFT --> DA["Dutch Auction<br/>Decreasing-price mechanism"]

    EA --> EAB["Highest bidder wins<br/>or NFT returns to seller"]
    DA --> DAB["Buyer accepts current price<br/>and receives NFT"]
```

Both auction contracts are separate deployments that reference the same NFT collection and token ID. The NFT must be available and owned by the seller when starting an auction; it cannot be escrowed in both contracts simultaneously.

This ecosystem demonstrates practical contract composition, reuse of deployed blockchain infrastructure, and different approaches to NFT price discovery.

## Repository Structure

```text
dutch-auction/
│
├── src/
│   └── DutchAuction.sol
│
├── test/
│   ├── DutchAuction.t.sol
│   └── Mocks.sol
│
├── script/
│   └── DutchAuction.s.sol
│
├── .gitignore
├── .env
├── foundry.toml
├── Makefile
└── README.md
```

## Getting Started

### Prerequisites

- Git
- Foundry
- An Ethereum wallet
- A Sepolia RPC endpoint
- Sepolia test ETH for deployment

### Clone the Repository

```bash
git clone https://github.com/Hassan5737/dutch-auction.git
cd dutch-auction
```

### Build

```bash
forge build
```

### Run Tests

```bash
forge test
```

### Deployment

Configure the required environment variables and Foundry keystore account before deploying.

```bash
make deploy
```

## Future Improvements

Potential improvements for a more production-oriented version include:

- Adding a secure NFT recovery mechanism after auction expiration.
- Supporting configurable auction durations.
- Replacing string-based revert messages with custom errors.
- Adding more adversarial and fuzz testing.
- Expanding NFT compatibility and transfer safety.
- Conducting static analysis and independent security reviews.
- Building a frontend to interact with the deployed auction.

## Author

**Hassan Ahmed Hassan**

- GitHub: [Hassan5737](https://github.com/Hassan5737)
- LinkedIn: [Hassan Ahmed Assad](https://www.linkedin.com/in/hassan-ahmed-assad/)

---

This project is part of my ongoing journey in Blockchain and Web3 engineering, focused on building practical Ethereum applications, understanding smart contract architecture, and connecting independently developed contracts into a cohesive ecosystem.