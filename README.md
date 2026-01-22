# Book-Vs-Bookmark-Progress-Validator

## Overview

The Book-Vs-Bookmark-Progress-Validator is a Clarity smart contract system designed to scientifically track and validate reading progress. This system humorously verifies whether your bookmarks are actually advancing through books or simply aging in place like archaeological artifacts.

## Description

Verifies if bookmarks actually move or just age in place.

## System Architecture

This project consists of two interconnected smart contracts that work together to provide comprehensive reading habit analytics:

### 1. Nightstand Stack Archaeological Layers
This contract acts as a reading archaeology system, tracking the temporal layers of unread books on your nightstand. It dates unread book sediment by measuring dust accumulation patterns, providing insights into how long books have been sitting untouched.

**Core Features:**
- Book registration with timestamps
- Dust accumulation tracking (measured in days)
- Archaeological layer analysis
- Historical reading pattern detection

### 2. Goodreads Optimism Adjustment
This contract performs reality checks on reading ambitions by calculating the gap between optimism and reality. It tracks "Want to Read" lists versus actual completion percentages, providing a statistical analysis of reading goal achievement.

**Core Features:**
- Reading list management
- Completion percentage calculation
- Optimism vs. reality metrics
- Personal accountability tracking

## Technical Details

### Built With
- **Language:** Clarity
- **Platform:** Stacks Blockchain
- **Framework:** Clarinet

### Contract Features
- Pure Clarity implementation (no cross-contract calls)
- Read-only functions for data queries
- Public functions for state management
- Comprehensive error handling
- Map-based data storage

## Use Cases

1. **Personal Reading Accountability**: Track whether you're actually reading or just collecting books
2. **Reading Habit Analysis**: Understand patterns in book completion rates
3. **Motivational Tool**: Use data-driven insights to improve reading consistency
4. **Digital Reading Journal**: Maintain an immutable record of reading progress

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Book-Vs-Bookmark-Progress-Validator

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Running Tests

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test
```

## Project Structure

```
Book-Vs-Bookmark-Progress-Validator/
├── contracts/
│   ├── nightstand-stack-archaeological-layers.clar
│   └── goodreads-optimism-adjustment.clar
├── tests/
├── settings/
├── Clarinet.toml
├── package.json
└── README.md
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

---

*"The bookmark is not a placeholder—it's a time capsule of abandoned intentions."*
