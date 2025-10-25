# EcoGrants

A smart contract platform for managing environmental grants, tracking impact metrics, and distributing funds to approved environmental projects on the Stacks blockchain.

## Overview

EcoGrants is a decentralized grant distribution system designed to fund environmental projects while maintaining transparent impact measurement. The platform enables contract owners to create grants, approve funding, distribute funds to recipients, and track environmental impact metrics such as carbon offset, trees planted, water saved, waste recycled, and biodiversity improvements.

## Features

- **Grant Creation and Management**: Create environmental grant proposals with detailed project information
- **Multi-Stage Approval Process**: Grants progress through pending, active, funded, and completed stages
- **Secure Fund Distribution**: STX token transfers to approved grant recipients
- **Impact Measurement**: Track multiple environmental metrics for each funded project
- **Impact Scoring**: Automated calculation of weighted impact scores based on environmental outcomes
- **Authorized Evaluators**: Delegate impact assessment to authorized third-party evaluators
- **Recipient Tracking**: Maintain a complete history of grants per recipient (up to 100 grants)
- **Transparency**: All grant data and impact metrics are publicly readable on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Contract Name**: EcoGrants
- **Maximum Grants per Recipient**: 100

### Impact Metrics Tracked

- **Carbon Offset**: Measured in kg CO2
- **Trees Planted**: Number of trees
- **Water Saved**: Measured in liters
- **Waste Recycled**: Measured in kg
- **Biodiversity Score**: Scale of 0-100

### Impact Score Calculation

The contract uses a weighted formula to calculate overall impact scores:

- Carbon offset: Weight 1x (divided by 100)
- Trees planted: Weight 1x (divided by 10)
- Water saved: Weight 1x (divided by 1000)
- Waste recycled: Weight 1x (divided by 100)
- Biodiversity score: Weight 2x (doubled importance)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EcoGrants
```

2. Navigate to the contract directory:
```bash
cd EcoGrants_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run tests (if test files exist):
```bash
clarinet test
```

## Usage Examples

### Creating a Grant

Only the contract owner can create grants:

```clarity
(contract-call? .EcoGrants create-grant
    "Ocean Cleanup Initiative"
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u1000000
    "Ocean Conservation"
    "Project to remove plastic waste from coastal areas and restore marine habitats"
)
```

### Approving a Grant

The contract owner approves pending grants to make them active:

```clarity
(contract-call? .EcoGrants approve-grant u1)
```

### Distributing Funds

Once approved, the contract owner can distribute STX to the grant recipient:

```clarity
(contract-call? .EcoGrants distribute-funds u1)
```

### Updating Impact Metrics

Authorized evaluators or the contract owner can update impact metrics:

```clarity
(contract-call? .EcoGrants update-impact-metrics
    u1
    u50000      ;; 50,000 kg CO2 offset
    u1000       ;; 1,000 trees planted
    u100000     ;; 100,000 liters water saved
    u25000      ;; 25,000 kg waste recycled
    u85         ;; Biodiversity score of 85/100
)
```

### Completing a Grant

Mark a grant as completed after project delivery:

```clarity
(contract-call? .EcoGrants complete-grant u1)
```

### Authorizing Evaluators

Add trusted third-party evaluators:

```clarity
(contract-call? .EcoGrants set-evaluator
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    true
)
```

### Reading Grant Data

Query grant information:

```clarity
(contract-call? .EcoGrants get-grant u1)
```

Query impact metrics:

```clarity
(contract-call? .EcoGrants get-impact-metrics u1)
```

Query grants by recipient:

```clarity
(contract-call? .EcoGrants get-recipient-grants
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

## Contract Functions Documentation

### Public Functions

#### create-grant
Creates a new grant proposal.

**Parameters:**
- `project-name` (string-ascii 100): Name of the environmental project
- `recipient` (principal): Address of the grant recipient
- `amount` (uint): Grant amount in microSTX
- `category` (string-ascii 50): Environmental category (e.g., "Reforestation", "Ocean Conservation")
- `description` (string-ascii 500): Detailed project description

**Returns:** Grant ID (uint)

**Access:** Contract owner only

#### approve-grant
Approves a pending grant and changes status to active.

**Parameters:**
- `grant-id` (uint): ID of the grant to approve

**Returns:** Boolean success

**Access:** Contract owner only

#### distribute-funds
Transfers STX tokens to the grant recipient.

**Parameters:**
- `grant-id` (uint): ID of the grant to fund

**Returns:** Boolean success

**Access:** Contract owner only

**Note:** Requires grant to be in "active" status

#### update-impact-metrics
Updates environmental impact metrics for a funded grant.

**Parameters:**
- `grant-id` (uint): ID of the grant
- `carbon-offset` (uint): CO2 offset in kg
- `trees-planted` (uint): Number of trees planted
- `water-saved` (uint): Water saved in liters
- `waste-recycled` (uint): Waste recycled in kg
- `biodiversity-score` (uint): Score from 0-100

**Returns:** Calculated impact score (uint)

**Access:** Contract owner or authorized evaluators

#### complete-grant
Marks a grant as completed.

**Parameters:**
- `grant-id` (uint): ID of the grant to complete

**Returns:** Boolean success

**Access:** Contract owner only

#### set-evaluator
Authorizes or revokes evaluator privileges.

**Parameters:**
- `evaluator` (principal): Address of the evaluator
- `authorized` (bool): True to authorize, false to revoke

**Returns:** Boolean success

**Access:** Contract owner only

### Read-Only Functions

#### get-grant
Retrieves grant details by ID.

**Parameters:**
- `grant-id` (uint): Grant ID

**Returns:** Grant object or none

#### get-impact-metrics
Retrieves impact metrics for a grant.

**Parameters:**
- `grant-id` (uint): Grant ID

**Returns:** Impact metrics object or none

#### get-recipient-grants
Retrieves all grant IDs for a specific recipient.

**Parameters:**
- `recipient` (principal): Recipient address

**Returns:** List of grant IDs (up to 100)

#### get-total-grants-funded
Returns the total number of grants that have been funded.

**Returns:** Total count (uint)

#### get-total-impact-score
Returns the cumulative impact score across all completed grants.

**Returns:** Total impact score (uint)

#### get-grant-nonce
Returns the current grant nonce (total grants created).

**Returns:** Grant nonce (uint)

#### is-evaluator
Checks if an address is an authorized evaluator.

**Parameters:**
- `evaluator` (principal): Address to check

**Returns:** Boolean

#### get-contract-owner
Returns the contract owner address.

**Returns:** Principal

## Deployment Guide

### Using Clarinet

1. Configure the deployment settings in `Clarinet.toml`

2. Test the contract:
```bash
clarinet console
```

3. Deploy to testnet:
```bash
clarinet integrate
```

4. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Manual Deployment

1. Ensure you have STX in your wallet for deployment fees

2. Use the Stacks CLI:
```bash
stx deploy_contract EcoGrants ./contracts/EcoGrants.clar --network mainnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Steps

1. Record the deployed contract address
2. Fund the contract with STX for grant distributions
3. Authorize initial evaluators using `set-evaluator`
4. Create the first grant proposal to test the system

## Security Notes

### Access Control

- **Owner Privileges**: The contract owner has exclusive rights to create grants, approve grants, distribute funds, complete grants, and manage evaluators
- **Evaluator Privileges**: Authorized evaluators can only update impact metrics for funded grants
- **Immutable Owner**: The contract owner is set at deployment and cannot be changed

### Important Security Considerations

1. **Fund Management**: Ensure the contract is funded with sufficient STX before calling `distribute-funds`
2. **Grant Status Validation**: The contract enforces strict status transitions (pending -> active -> funded -> completed)
3. **Amount Validation**: Grant amounts must be greater than zero
4. **Impact Score Bounds**: Biodiversity scores are validated to be within 0-100 range
5. **Recipient Limit**: Each recipient can have a maximum of 100 grants to prevent unbounded list growth
6. **No Fund Recovery**: Once distributed, funds cannot be recovered by the contract
7. **Evaluator Trust**: Only authorize trusted third parties as evaluators since they can influence impact scores

### Best Practices

- Perform thorough due diligence before approving grants
- Verify recipient addresses before distribution
- Regularly audit impact metric updates
- Maintain off-chain records of grant applications and supporting documentation
- Monitor contract balance to ensure sufficient funds for approved grants
- Use test networks extensively before mainnet deployment
- Consider implementing a multi-signature mechanism for large grant amounts (future enhancement)

## Grant Workflow

```
1. CREATE GRANT (pending)
   |
   v
2. APPROVE GRANT (active)
   |
   v
3. DISTRIBUTE FUNDS (funded)
   |
   v
4. UPDATE IMPACT METRICS (funded)
   |
   v
5. COMPLETE GRANT (completed)
```

## Error Codes

- `u100` - err-owner-only: Caller is not the contract owner
- `u101` - err-not-found: Grant not found
- `u102` - err-already-exists: Resource already exists
- `u103` - err-unauthorized: Caller lacks required permissions
- `u104` - err-invalid-amount: Invalid grant amount (must be > 0)
- `u105` - err-insufficient-funds: Insufficient funds for operation
- `u106` - err-grant-not-active: Grant is not in the required status
- `u107` - err-grant-already-completed: Grant has already been completed
- `u108` - err-invalid-impact-score: Impact score is invalid (biodiversity must be 0-100)

## Contributing

Contributions are welcome. Please ensure:

- All code passes `clarinet check`
- New features include appropriate test coverage
- Documentation is updated to reflect changes
- Security implications are carefully considered

## License

Specify your license here (e.g., MIT, Apache 2.0, etc.)

## Support

For issues, questions, or contributions, please open an issue in the repository or contact the development team.

## Roadmap

Potential future enhancements:

- Multi-signature support for large grants
- Milestone-based fund distribution
- Grant proposal voting mechanism
- Integration with environmental data oracles
- NFT certificates for completed projects
- Reputation system for recipients
- Category-specific impact scoring formulas
- Grant matching and co-funding features
