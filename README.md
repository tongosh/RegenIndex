# RegenIndex

Healthspan extension protocol creating synthetic exposure to aging biology research, regenerative medicine breakthroughs, and lifespan-extending biotechnology advancement.

## Overview

RegenIndex is a decentralized protocol built on the Stacks blockchain that enables users to gain synthetic exposure to the longevity research sector. The protocol tracks and indexes breakthroughs across five key research categories, allowing token holders to participate in the growth of healthspan-extending technologies through staking and governance.

## Features

### REGEN Token
- Native fungible token representing synthetic exposure to the longevity research index
- Initial supply of 1 trillion base units (with 6 decimals)
- Transferable with optional memo support
- SIP-010 compatible interface

### Staking System
- Stake REGEN tokens to earn rewards at 5% annual equivalent rate
- Minimum stake amount: 1,000,000 base units (1 REGEN)
- Accumulated rewards tracking with block-based calculations
- Flexible stake and unstake functionality
- Rewards minted upon claim

### Research Milestone Tracking
- Five research categories tracked:
  1. Aging Biology (25% weight)
  2. Regenerative Medicine (25% weight)
  3. Lifespan Biotech (20% weight)
  4. Cellular Reprogramming (15% weight)
  5. Senolytics (15% weight)
- Impact scoring system (1-100 scale)
- Validator-verified milestone registration
- Index value adjustments based on verified milestones

### Governance System
- Proposal creation (requires staked tokens)
- Stake-weighted voting mechanism
- 10-day voting period (~1440 blocks)
- Category-focused proposals for research direction

### Access Control
- Contract owner administration
- Authorized validator system for milestone verification
- Protocol pause functionality for emergency situations

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Token Standard | SIP-010 Compatible |
| Token Symbol | REGEN |
| Decimals | 6 |
| Initial Supply | 1,000,000,000,000 (1 trillion) |
| Minimum Stake | 1,000,000 base units |
| Stake Reward Rate | 5% per reward cycle |
| Voting Period | 1,440 blocks (~10 days) |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/RegenIndex.git
cd RegenIndex
```

2. Install dependencies:
```bash
cd RegenIndex_contract
clarinet requirements
```

3. Run tests:
```bash
clarinet test
```

4. Start local development console:
```bash
clarinet console
```

## Usage Examples

### Initialize the Protocol
```clarity
(contract-call? .RegenIndex initialize)
```

### Transfer Tokens
```clarity
(contract-call? .RegenIndex transfer u1000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```

### Stake Tokens
```clarity
(contract-call? .RegenIndex stake u10000000)
```

### Unstake Tokens
```clarity
(contract-call? .RegenIndex unstake u5000000)
```

### Claim Staking Rewards
```clarity
(contract-call? .RegenIndex claim-rewards)
```

### Register a Research Milestone
```clarity
(contract-call? .RegenIndex register-milestone
  u1
  "Yamanaka Factor Optimization"
  "Breakthrough in cellular reprogramming efficiency using modified transcription factors"
  u75)
```

### Verify a Milestone (Validator Only)
```clarity
(contract-call? .RegenIndex verify-milestone u1)
```

### Create a Governance Proposal
```clarity
(contract-call? .RegenIndex create-proposal
  "Increase Senolytics Focus"
  "Proposal to increase research focus on senolytic therapies"
  u5)
```

### Vote on a Proposal
```clarity
(contract-call? .RegenIndex vote u1 true)
```

### Query Protocol Status
```clarity
(contract-call? .RegenIndex get-protocol-status)
```

## Contract Functions Documentation

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `initialize` | None | Initialize the protocol with initial supply and category weights (owner only, one-time) |
| `transfer` | `amount`, `sender`, `recipient`, `memo` | Transfer REGEN tokens between accounts |
| `stake` | `amount` | Stake REGEN tokens to earn rewards |
| `unstake` | `amount` | Withdraw staked tokens |
| `claim-rewards` | None | Claim accumulated staking rewards |
| `register-milestone` | `category`, `title`, `description`, `impact-score` | Register a new research milestone (owner/validator) |
| `verify-milestone` | `milestone-id` | Verify a registered milestone (owner/validator) |
| `create-proposal` | `title`, `description`, `category-focus` | Create a governance proposal (requires stake) |
| `vote` | `proposal-id`, `support` | Vote on an active proposal (requires stake) |
| `add-validator` | `validator` | Add an authorized validator (owner only) |
| `remove-validator` | `validator` | Remove a validator (owner only) |
| `set-protocol-paused` | `paused` | Pause or unpause the protocol (owner only) |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-name` | None | Token name ("RegenIndex") |
| `get-symbol` | None | Token symbol ("REGEN") |
| `get-decimals` | None | Token decimals (6) |
| `get-total-supply` | None | Current total token supply |
| `get-balance` | `account` | Token balance for account |
| `get-index-value` | None | Current index value |
| `get-total-staked` | None | Total staked tokens |
| `get-staking-position` | `staker` | Staking position details |
| `get-pending-rewards` | `staker` | Pending staking rewards |
| `get-milestone` | `milestone-id` | Milestone details |
| `get-milestone-count` | None | Total registered milestones |
| `get-proposal` | `proposal-id` | Proposal details |
| `get-proposal-count` | None | Total proposals |
| `get-category-info` | `category` | Category weight and milestone count |
| `check-validator` | `account` | Check if account is validator |
| `get-protocol-status` | None | Complete protocol status |
| `get-vote-record` | `proposal-id`, `voter` | Vote record for a proposal |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_NOT_AUTHORIZED | Caller is not authorized for this action |
| u101 | ERR_INVALID_AMOUNT | Invalid amount specified |
| u102 | ERR_INSUFFICIENT_BALANCE | Insufficient token balance |
| u103 | ERR_MILESTONE_NOT_FOUND | Milestone does not exist |
| u104 | ERR_ALREADY_STAKED | User already has a staking position |
| u105 | ERR_NOT_STAKED | User does not have a staking position |
| u106 | ERR_PROPOSAL_NOT_FOUND | Proposal does not exist |
| u107 | ERR_ALREADY_VOTED | User has already voted on this proposal |
| u108 | ERR_VOTING_CLOSED | Voting period has ended |
| u109 | ERR_MILESTONE_EXISTS | Milestone already exists |
| u110 | ERR_INVALID_RESEARCH_CATEGORY | Invalid category specified (must be 1-5) |
| u111 | ERR_TRANSFER_FAILED | Token transfer failed |

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks testnet wallet:
```bash
stx make_keychain -t > keychain.json
```

2. Fund your testnet address with STX from the [Stacks Testnet Faucet](https://explorer.stacks.co/sandbox/faucet?chain=testnet)

3. Deploy the contract:
```bash
clarinet deployments apply -p deployments/default.testnet.yaml
```

4. Initialize the protocol:
```bash
stx call_contract_func <CONTRACT_ADDRESS> RegenIndex initialize -t
```

### Mainnet Deployment

1. Ensure you have sufficient STX for deployment fees

2. Review and update deployment configuration in `deployments/default.mainnet.yaml`

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet.yaml
```

4. Verify deployment on the [Stacks Explorer](https://explorer.stacks.co/)

5. Initialize the protocol and add initial validators

## Security Notes

### Access Control
- The contract owner is set at deployment and cannot be changed
- Only the owner can add/remove validators and pause the protocol
- Validators can register and verify milestones but cannot modify protocol parameters

### Staking Security
- Staked tokens are locked in the contract until unstaked
- Rewards are calculated based on block height, not wall-clock time
- The protocol can be paused to prevent new stakes during emergencies

### Governance Security
- Proposals require an active staking position to create
- Voting power is proportional to staked amount
- Each address can only vote once per proposal
- Voting period is enforced at the block level

### Best Practices
- Always verify contract addresses before interacting
- Test transactions on testnet before mainnet deployment
- Monitor the index value and milestone verifications
- Participate in governance to influence research category priorities

### Audit Status
- This contract has not been formally audited
- Use at your own risk
- Consider commissioning a security audit before mainnet deployment with significant value

## Research Categories

| ID | Category | Weight | Description |
|----|----------|--------|-------------|
| 1 | Aging Biology | 25% | Fundamental research into aging mechanisms |
| 2 | Regenerative Medicine | 25% | Tissue regeneration and organ repair |
| 3 | Lifespan Biotech | 20% | Biotechnology for lifespan extension |
| 4 | Cellular Reprogramming | 15% | Yamanaka factors and cellular rejuvenation |
| 5 | Senolytics | 15% | Senescent cell clearance therapies |

## License

MIT License

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests with `clarinet test`
5. Submit a pull request

## Support

For questions and support, please open an issue on GitHub.
