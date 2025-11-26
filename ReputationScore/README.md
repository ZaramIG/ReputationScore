# ReputationScore - Decentralized Trust Network Platform

A blockchain-based reputation system for building and verifying trust scores built on the Stacks blockchain using Clarity smart contracts.

## Overview

ReputationScore revolutionizes digital trust by providing a transparent, decentralized platform where participants can build verifiable reputation scores while trusted validators maintain scoring standards and ensure system integrity.

## Features

### For Reputation Validators
- **Validator Registration**: Register as a trusted reputation validator
- **Score Snapshot Management**: Submit score standards for three reputation tiers (novice, veteran, expert)
- **Validation Tracking**: Monitor the number of scores validated over time
- **Trust Assessment**: Include trust levels (0-100) with each score snapshot

### For Participants
- **Tiered Reputation**: Build reputation across three levels (basic, standard, premium)
- **Profile Configuration**: Set reputation caps, enable auto-verification, and choose score categories
- **Reputation Management**: Award and confirm reputation scores with complete on-chain records
- **Transparent Scoring**: Access real-time score standards for all reputation tiers

### For Administrators
- **Score Management**: Update base reputation scores as network standards evolve
- **Trust Controls**: Adjust trust amplifier multipliers
- **Access Control**: Revoke validator trust status when necessary

## Reputation Tiers

1. **Basic (Novice)**: Entry-level reputation for new participants
2. **Standard (Veteran)**: Established reputation for active participants (2x base score)
3. **Premium (Expert)**: Elite reputation for trusted leaders (3x base score)

## Smart Contract Functions

### Read-Only Functions

- `get-current-score-snapshot`: Retrieve current scores across all reputation tiers
- `get-score-by-category`: Get score for a specific reputation category
- `get-participant-settings`: View participant profile settings and preferences
- `calculate-total-reputation`: Calculate total reputation for given quantity and category
- `get-trust-level`: Get the current trust level assessment
- `verify-validator-status`: Check if an address is a trusted validator

### Public Functions

- `register-as-validator`: Register as a reputation validator
- `submit-score-snapshot`: Submit score standards and trust level (validators only)
- `configure-participant-profile`: Set up participant profile preferences
- `award-reputation`: Award a new reputation score
- `confirm-reputation`: Confirm and finalize a reputation award

### Admin Functions

- `update-base-reputation-score`: Update the base reputation score
- `update-trust-amplifier`: Adjust trust amplifier multiplier
- `revoke-validator-trust`: Remove validator trust status

## Getting Started

### Prerequisites
- Stacks wallet
- STX tokens for transaction fees
- Clarity CLI (for development/testing)

### Deployment

1. Deploy the contract to Stacks blockchain:
```bash
clarinet contract deploy reputation-score
```

2. Initialize as network coordinator (automatic upon deployment - deployer becomes coordinator)

### Usage Examples

**Register as a Validator:**
```clarity
(contract-call? .reputation-score register-as-validator)
```

**Configure Participant Profile:**
```clarity
(contract-call? .reputation-score configure-participant-profile u5000000 true "premium")
```

**Award Reputation:**
```clarity
(contract-call? .reputation-score award-reputation 0x1234... "standard")
```

**Confirm Reputation:**
```clarity
(contract-call? .reputation-score confirm-reputation 0x1234...)
```

## Security Considerations

- Only trusted validators can submit score snapshots
- Validators must submit scores in ascending order (novice < veteran < expert)
- Trust levels are capped at 100
- Only reputation subjects can confirm their own reputation awards
- Admin functions are restricted to contract deployer
- Prevention of duplicate validator registrations

## Development

### Testing

Run the test suite:
```bash
clarinet test
```

### Local Development

Start a local Stacks node:
```bash
clarinet integrate
```

## Error Codes

- `u900`: Coordinator-only function called by non-coordinator
- `u901`: Invalid score value provided
- `u902`: Invalid trust level (must be ≤ 100)
- `u903`: Unauthorized action - access denied
- `u904`: Already registered as validator
- `u905`: Validator not registered

## Use Cases

### Social Networks
- Build trust scores for content creators
- Verify authentic accounts
- Combat fake profiles and bots
- Enable reputation-based content discovery

### E-Commerce Platforms
- Track seller reliability
- Build buyer trust scores
- Enable reputation-based discounts
- Verify transaction histories

### Professional Networks
- Build career reputation scores
- Verify work history and achievements
- Enable skills-based networking
- Track professional endorsements

### Online Communities
- Reward valuable contributors
- Identify trusted moderators
- Build community leadership scores
- Enable reputation-gated features

### Decentralized Finance
- Build lending creditworthiness
- Verify protocol participation
- Track governance participation
- Enable reputation-based yields

## Architecture

### Data Structure
- **Score Snapshots**: Block-height indexed reputation standards
- **Reputation Validators**: Registry of trusted score validators
- **Participant Settings**: Customizable participant preferences
- **Reputation Ledger**: Complete history of awarded reputation

### Access Control
- **Network Coordinator**: Full administrative control
- **Validators**: Score snapshot submission rights
- **Participants**: Reputation award and confirmation rights

### Reputation Flow
```
1. Participant calls award-reputation()
   └─> Reputation record created (confirmed: false)
   
2. Participant calls confirm-reputation()
   └─> Reputation record updated (confirmed: true)
   
3. Reputation becomes permanent on-chain record
```

## Security Features

- Role-based access control
- Ascending score validation
- Subject-only confirmation rights
- Duplicate registration prevention
- Block-height timestamping
- Immutable reputation history
- Two-phase award process

## Reputation Algorithms

### Score Calculation
```
Base Score → Category Multiplier → Trust Amplifier
   1000    →      1x/2x/3x       →      1.5x
```

### Trust Level Weighting
- Trust Level 0-30: Low confidence
- Trust Level 31-70: Moderate confidence
- Trust Level 71-100: High confidence

## Performance Metrics

- Average reputation award: 1 block (~10 minutes)
- Maximum reputation per participant: Unlimited
- Score snapshot updates: Real-time
- Query latency: <100ms (read-only functions)
- Validator consensus time: Instant

## Best Practices

### For Validators
- Submit score snapshots regularly
- Maintain consistent trust level assessments
- Monitor score distribution across tiers
- Report suspicious activity

### For Participants
- Confirm reputation awards promptly
- Set realistic reputation caps
- Choose appropriate score categories
- Build reputation gradually

### For Network Operators
- Monitor validator activity
- Adjust base scores based on network growth
- Review trust amplifier effectiveness
- Maintain validator diversity
