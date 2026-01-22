## Overview

This PR introduces two Clarity smart contracts that scientifically track and validate reading progress on the Stacks blockchain. The system provides accountability mechanisms for book collectors and reading enthusiasts.

## Contracts Added

### 1. nightstand-stack-archaeological-layers.clar (308 lines)

A reading archaeology system that tracks temporal layers of unread books by measuring dust accumulation patterns.

**Key Features:**
- Book registration with unique IDs and nightstand positioning
- Dust accumulation tracking based on time elapsed (5-tier classification system)
- Reading progress monitoring with page-level granularity
- Archaeological layer data persistence for historical analysis
- User and global statistics aggregation
- Neglect score calculation algorithm

**Public Functions:**
- `add-book-to-nightstand` - Register a new book with metadata
- `update-reading-progress` - Track page-by-page reading advancement
- `update-dust-accumulation` - Calculate and store sediment data
- `excavate-book` - Reset dust levels when resuming a book

**Read-Only Functions:**
- `get-book-details` - Retrieve complete book information
- `get-archaeological-layer` - Access sediment analysis data
- `get-dust-level` - Query current dust classification
- `get-reading-progress` - Calculate completion percentage
- `get-user-statistics` - User-specific reading metrics
- `get-global-statistics` - Platform-wide aggregates
- `calculate-neglect-score` - Quantify book abandonment
- `is-ancient-artifact` - Check for maximum dust accumulation

### 2. goodreads-optimism-adjustment.clar (371 lines)

A reality-check system that calculates the gap between reading ambitions and actual completion rates.

**Key Features:**
- Reading list creation with yearly goal setting
- Wishlist management ("Want to Read" tracking)
- Completion status updates with 5-star rating system
- Optimism gap calculation (percentage difference between goals and reality)
- Adjustment factor algorithm based on completion rates
- Reality classification system (5 tiers from "Realistic Reader" to "Book Hoarder")

**Public Functions:**
- `create-reading-list` - Initialize a new reading goal list
- `add-book-to-wishlist` - Add books to "Want to Read" status
- `mark-book-completed` - Update completion status with rating
- `calculate-optimism-adjustment` - Generate reality-check metrics
- `update-yearly-goal` - Modify reading targets

**Read-Only Functions:**
- `get-reading-list` - Retrieve list details and goals
- `get-book-entry` - Query individual book entries
- `get-completion-stats` - Calculate completion metrics
- `get-optimism-analysis` - Access adjustment calculations
- `get-user-stats` - User-wide statistics
- `get-global-stats` - Platform aggregates
- `get-reality-check` - Reality assessment with recommendations
- `is-on-track` - Goal progress validation (80% threshold)

## Technical Implementation

**Data Structures:**
- Map-based storage for books, lists, entries, and layers
- Principal-based ownership and access control
- Block-height timestamping for temporal tracking
- Uint counters for auto-incrementing IDs

**Error Handling:**
- Comprehensive error constants (16 total across both contracts)
- Ownership validation on all state-changing operations
- Input validation with descriptive error codes

**Security Features:**
- tx-sender verification for all mutations
- No cross-contract calls (isolated execution)
- Pure Clarity implementation without external dependencies

## Testing

Contracts validated with `clarinet check`:
- ✔ 2 contracts checked
- Syntax validation passed
- 19 warnings (untrusted input - standard for user-provided data)

## Contract Statistics

| Metric | nightstand-stack-archaeological-layers | goodreads-optimism-adjustment |
|--------|---------------------------------------|-------------------------------|
| Total Lines | 308 | 371 |
| Public Functions | 4 | 5 |
| Read-Only Functions | 8 | 8 |
| Private Functions | 4 | 6 |
| Data Maps | 4 | 4 |
| Constants | 9 | 8 |

## Benefits

1. **Immutable Reading History** - Blockchain-based record keeping
2. **Data-Driven Insights** - Statistical analysis of reading habits
3. **Accountability Mechanism** - Transparent progress tracking
4. **Gamification Potential** - Neglect scores and reality classifications
5. **Decentralized Storage** - User-owned reading data

## Future Enhancements

- NFT minting for completed books
- Social features (friend comparisons, leaderboards)
- Integration with book APIs for metadata enrichment
- Achievement system for reading milestones
- Visualization dashboard for archaeological layers
