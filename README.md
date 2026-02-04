# Refactor-Procrastination-Simulator

Gamifies the art of saying 'We'll clean this up later' for 3 years straight while the codebase becomes sentient and malicious.

## Overview

The Refactor-Procrastination-Simulator is a blockchain-based system built on Stacks using Clarity smart contracts. This project provides a gamified approach to tracking technical debt, temporary solutions, and the ongoing struggle between shipping features and maintaining code quality.

## Purpose

In every software development team, there exists a sacred ritual: the creation of "temporary" solutions that somehow survive multiple product pivots, engineering turnovers, and even company acquisitions. This system immortalizes these moments on the blockchain, creating a permanent and immutable record of our collective procrastination.

## Features

### Temporary Solution Permanence Tracking
- Track how many 'quick hacks' have survived 5+ product pivots
- Monitor the longevity of "temporary" solutions
- Record engineer turnover statistics (10+ engineers and counting!)
- Maintain historical data of technical debt accumulation

### Rewrite Temptation Resistance
- Measure the collective willpower needed to resist complete rewrites
- Track trending technologies (Rust/Go/Zig) that tempt developers
- Monitor resistance levels across development cycles
- Gamify the struggle between pragmatism and perfectionism

## Smart Contracts

This project includes two main smart contracts:

### 1. temporary-solution-permanence-score
Tracks and scores the permanence of temporary solutions in your codebase.

**Key Functionality:**
- Register temporary solutions with metadata
- Track survival duration through product pivots
- Record engineer turnover impact
- Calculate permanence scores based on longevity
- Query solution statistics and historical data

### 2. rewrite-temptation-resistance-meter
Measures and tracks the willpower required to avoid complete codebase rewrites.

**Key Functionality:**
- Log rewrite temptations with severity levels
- Track technology trends (Rust, Go, Zig, etc.)
- Calculate resistance scores
- Monitor team morale and codebase health
- Provide insights on when to actually consider a rewrite

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Refactor-Procrastination-Simulator

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start local development environment
clarinet integrate
```

## Project Structure

```
Refactor-Procrastination-Simulator/
├── contracts/
│   ├── temporary-solution-permanence-score.clar
│   └── rewrite-temptation-resistance-meter.clar
├── tests/
│   └── *.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── package.json
```

## Usage Examples

### Recording a Temporary Solution
Track that "quick fix" that's about to become permanent:
```clarity
(contract-call? .temporary-solution-permanence-score 
  register-solution 
  "Quick hotfix for login bug" 
  u1)
```

### Logging Rewrite Temptation
Document that moment when you almost rewrote everything in Rust:
```clarity
(contract-call? .rewrite-temptation-resistance-meter 
  log-temptation 
  "Rust" 
  u8)
```

## Contributing

We welcome contributions! Whether it's adding new features to track technical debt or improving the resistance meter algorithms, feel free to:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Philosophy

This project embodies a fundamental truth in software development: the best code is shipped code, but shipped code accumulates debt. Rather than pretending this doesn't happen, we celebrate it, track it, and maybe—just maybe—by making it visible and gamified, we'll actually address it.

Or not. That's a problem for future us.

## License

MIT License - Because even our licensing is procrastinating on decision-making.

## Acknowledgments

- To all the "temporary" solutions that have outlived their creators
- To every developer who's ever said "we'll refactor this later"
- To the brave souls resisting the siren call of a complete rewrite
- To technical debt collectors everywhere

---

**Remember**: Today's quick hack is tomorrow's critical infrastructure. Plan accordingly (or don't, we won't judge).
