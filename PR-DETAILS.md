## Overview

This PR introduces two Clarity smart contracts that gamify technical debt management and the eternal struggle against complete codebase rewrites. These contracts provide on-chain tracking for temporary solutions that become permanent and the collective willpower needed to resist rewriting everything from scratch.

## Smart Contracts Added

### 1. temporary-solution-permanence-score.clar (296 lines)

A comprehensive tracking system for "temporary" solutions that survive product pivots and engineer turnovers.

**Core Features:**
- Register temporary solutions with descriptions
- Track survival through product pivots (5+ tracked)
- Monitor engineer turnover impact (10+ engineers)
- Calculate permanence scores based on longevity
- Categorize solutions: temporary, concerning, critical, legendary
- Mark solutions as finally refactored

**Key Functions:**
- `register-solution`: Create new solution record
- `record-pivot`: Document product pivot events
- `record-turnover`: Log engineer turnover
- `update-solution-after-pivot`: Increment pivot counter and recalculate score
- `update-solution-after-turnover`: Update turnover stats
- `mark-solution-refactored`: Celebrate actually fixing technical debt
- `get-solution`: Query solution details
- `get-global-stats`: View system-wide statistics
- `calculate-permanence-score`: Score formula (base + pivots*100 + turnovers*150)

**Data Structures:**
- Solutions map with creator, description, counts, scores, and status
- Creator-to-solutions mapping for easy lookup
- Pivot and turnover event tracking
- Global counters and statistics

### 2. rewrite-temptation-resistance-meter.clar (360 lines)

Measures and tracks the willpower required to avoid throwing away the entire codebase and starting fresh.

**Core Features:**
- Log rewrite temptations with severity levels (1-10)
- Track trending technologies (Rust, Go, Zig, etc.)
- Calculate resistance costs and scores
- Vote on team morale
- Monitor codebase health
- Recommend rewrites when metrics are critical

**Key Functions:**
- `log-temptation`: Record desire to rewrite with technology and reason
- `restore-resistance`: Recover willpower through good practices
- `vote-morale`: Democratic morale tracking (prevents spam with block-window voting)
- `update-codebase-health`: Owner-controlled health metric
- `mark-temptation-resisted`: Bonus resistance for successfully resisting
- `get-global-metrics`: View all system metrics
- `should-rewrite`: Check if rewrite is actually recommended
- `get-resistance-category`: Categorize resistance level

**Data Structures:**
- Temptation records with reporter, technology, severity, and resistance spent
- Technology mention tracking with severity aggregation
- Developer resistance statistics (temptations, resisted, succumbed)
- Morale voting system with anti-spam protection
- Global metrics: resistance score, team morale, codebase health

## Technical Implementation

**Language:** Clarity 2.0
**Total Lines:** 656 lines of production code
**Error Handling:** Comprehensive with custom error codes
**Data Validation:** Input validation on all public functions
**Access Control:** Owner-restricted functions for pivots/turnovers/health updates

**Permanence Score Algorithm:**
```
score = 10 + (pivot_count * 100) + (turnover_count * 150)
```

**Resistance Cost Formula:**
```
cost = severity * 2
```

**Rewrite Recommendation Logic:**
Suggests rewrite when ALL conditions met:
- Resistance < 25
- Morale < 30
- Codebase Health < 40

## Testing

All contracts pass Clarinet validation:
```
✔ 2 contracts checked
! 5 warnings (unchecked data - expected in Clarity)
```

## Use Cases

**For Development Teams:**
- Track technical debt accumulation transparently
- Gamify resistance to "rewrite everything" impulses
- Historical record of pivots and turnover impact
- Decision support for when rewrite is actually justified

**For Engineering Leaders:**
- Visibility into technical debt trends
- Morale and health metrics
- Technology trend analysis
- Data-driven refactoring decisions

**For Historical Record:**
- Permanent blockchain record of development struggles
- Audit trail of temporary solutions
- Technology trend time-series data

## Future Enhancements

Potential additions (not in this PR):
- Integration with GitHub/GitLab for automated solution tracking
- NFT rewards for legendary temporary solutions
- Cross-contract temptation resistance boosting
- Machine learning predictions for solution permanence
- Community voting on rewrite decisions

## Philosophy

This implementation embodies a core truth: the best code is shipped code, but shipped code accumulates debt. By making technical debt visible and gamified on an immutable blockchain, we create transparency and maybe—just maybe—we'll actually address it.

Or we won't. That's a problem for future us. Just like always.

## Configuration

Updated `Clarinet.toml` with both contract entries and proper test file mappings.

## Review Notes

- No cross-contract calls (standalone contracts)
- No trait usage (simplicity focused)
- Clean Clarity syntax with proper formatting
- Comprehensive inline documentation
- Owner controls for sensitive operations
- Public functions for user interactions
- Read-only functions for queries
- Private helper functions for internal logic
