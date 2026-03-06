# Liquidity Locker

A secure, flat-structure repository for locking liquidity provider (LP) tokens. This is a critical tool for "rug-pull" prevention in DeFi, allowing developers to lock their LP tokens for a predefined duration.

## Core Features
* **Time-Locked Withdrawals**: Assets cannot be moved until the `unlockTimestamp` is reached.
* **Partial Unlocks**: Supports multiple lock instances for a single user to create "vesting" schedules for liquidity.
* **Transferable Ownership**: Lock ownership can be transferred (e.g., if a project is handed over to a DAO).
* **ERC20 Compatibility**: Works with any standard ERC20 LP token (Uniswap, Sushiswap, PancakeSwap).



## How It Works
1. **Approve**: User approves the Locker contract to spend their LP tokens.
2. **Lock**: User calls `lockLiquidity()` with the amount and a future Unix timestamp.
3. **Wait**: The contract holds the tokens securely.
4. **Withdraw**: Once the timestamp passes, the user calls `withdraw()` to reclaim their LP tokens.

## Tech Stack
* Solidity ^0.8.20
* OpenZeppelin SafeERC20
