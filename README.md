# Multisignature Wallet

**Assignment 10 | Blockchain & Smart Contract Development**

## Overview

A Solidity-based multisignature wallet that requires approval from multiple authorized owners before executing an Ethereum transaction.

The wallet supports a configurable M-of-N approval mechanism, demonstrated using three owners and a two-approval requirement.

## Features

- Multiple authorized owners
- Configurable approval threshold
- Native ETH deposits
- Transaction submission
- Individual owner approvals
- Approval revocation
- Duplicate approval prevention
- Duplicate execution prevention
- Owner-restricted operations
- Transaction activity events

## Core Functions

| Function | Description |
|---|---|
| `submitTransaction()` | Creates a payment proposal |
| `approveTransaction()` | Approves a proposed transaction |
| `revokeApproval()` | Revokes an existing approval |
| `executeTransaction()` | Executes a sufficiently approved transaction |
| `getBalance()` | Returns the wallet balance |
| `getTransactionCount()` | Returns the number of proposed transactions |
| `getOwners()` | Returns the registered owners |

## Configuration

| Parameter | Value |
|---|---|
| Demonstration owners | 3 |
| Required approvals | 2 |
| Payment currency | ETH |
| Solidity | ^0.8.20 |
| External dependencies | None |

## Testing with Remix

1. Compile `MultiSigWallet.sol`.
2. Deploy with three distinct owner addresses and a required approval count of two.
3. Deposit ETH into the wallet.
4. Submit a payment transaction.
5. Approve using the first owner.
6. Verify that execution with one approval reverts.
7. Approve using the second owner.
8. Execute the transaction.
9. Verify the recipient's balance.
10. Attempt to execute the same transaction again and confirm that it reverts.

## Security Considerations

The contract restricts transaction management to registered owners, prevents duplicate approvals and marks transactions as executed before transferring funds.

This implementation is intended for educational purposes and has not undergone a production security audit.

## Author

**Muhammad Sameer**

Blockchain & Smart Contract Development
