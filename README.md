# ContractorProtocol

A decentralized provider governance platform enabling service operator selection through transparent rating oracles and performance-based contractor reputation mechanics built on the Stacks blockchain.

## Overview

ContractorProtocol is a smart contract system designed to create a trustless marketplace for service contractors. The platform leverages blockchain technology to provide transparent contractor ratings, reputation tracking, and community governance mechanisms. By utilizing rating oracles and performance-based metrics, the protocol ensures fair evaluation and selection of service providers.

## Features

### Contractor Management
- **Contractor Registration**: Service providers can register on the platform with unique identifiers
- **Reputation System**: Dynamic reputation scoring based on job performance and ratings
- **Status Management**: Contractors can update their availability and service status
- **Performance Tracking**: Comprehensive tracking of total jobs completed and ratings received

### Rating Oracle System
- **Trusted Oracles**: Contract owner can register authorized rating oracles
- **Transparent Ratings**: Oracles submit verified ratings on a 0-100 scale
- **Job References**: Each rating includes job reference information and detailed comments
- **Oracle Management**: Ability to activate or deactivate rating oracles as needed

### Reputation Mechanics
- **Weighted Average Calculation**: Reputation scores calculated using weighted averages of all ratings
- **Initial Score**: New contractors start with a neutral reputation score of 50
- **Continuous Updates**: Reputation dynamically adjusts with each new rating submission
- **Threshold Requirements**: Minimum reputation requirements for governance participation

### Governance System
- **Proposal Creation**: Contractors with sufficient reputation can create governance proposals
- **Community Voting**: Active contractors can vote on platform proposals
- **Vote Tracking**: Transparent tracking of votes for and against proposals
- **Status Management**: Proposals track their lifecycle from active to completed

### Platform Administration
- **Fee Management**: Configurable platform fee percentage
- **Oracle Authorization**: Owner-controlled oracle registration and management
- **Access Control**: Role-based permissions for different platform operations

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity Smart Contract Language
- **Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Data Structures

#### Contractors
```clarity
{
    address: principal,
    name: (string-ascii 50),
    reputation-score: uint,
    total-jobs-completed: uint,
    total-ratings: uint,
    status: (string-ascii 20),
    registered-at: uint
}
```

#### Rating Oracles
```clarity
{
    is-active: bool,
    total-ratings-submitted: uint,
    registered-at: uint
}
```

#### Ratings
```clarity
{
    contractor-id: uint,
    oracle-address: principal,
    rating-score: uint,
    job-reference: (string-ascii 100),
    comment: (string-ascii 500),
    submitted-at: uint
}
```

#### Governance Proposals
```clarity
{
    proposer: principal,
    description: (string-ascii 500),
    votes-for: uint,
    votes-against: uint,
    status: (string-ascii 20),
    created-at: uint
}
```

### Constants

- **Minimum Reputation Threshold**: 50 (required for governance participation)
- **Default Platform Fee**: 5%
- **Rating Scale**: 0-100
- **Initial Contractor Reputation**: 50

### Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized operation
- `u104`: Invalid rating value
- `u105`: Contractor not active
- `u106`: Invalid status
- `u107`: Insufficient reputation

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-overview) - Command-line interface for Stacks
- Node.js (v14 or higher) - For additional tooling

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/ContractorProtocol.git
cd ContractorProtocol
```

2. Install Clarinet (if not already installed):
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.0.0/clarinet-linux-x64.tar.gz | tar xz
```

3. Navigate to the contract directory:
```bash
cd ContractorProtocol_contract
```

4. Run tests and check the contract:
```bash
clarinet check
clarinet test
```

## Usage Examples

### For Contractors

#### Register as a Contractor
```clarity
(contract-call? .ContractorProtocol register-contractor "Alice's Plumbing Services")
```

#### Update Contractor Status
```clarity
(contract-call? .ContractorProtocol update-contractor-status u1 "inactive")
```

#### Query Contractor Information
```clarity
(contract-call? .ContractorProtocol get-contractor u1)
(contract-call? .ContractorProtocol get-contractor-by-address 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### For Rating Oracles

#### Submit a Rating
```clarity
(contract-call? .ContractorProtocol submit-rating
    u1
    u85
    "Job-2024-001"
    "Excellent work, completed on time and within budget")
```

#### Check Oracle Status
```clarity
(contract-call? .ContractorProtocol is-active-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### For Governance

#### Create a Proposal
```clarity
(contract-call? .ContractorProtocol create-proposal
    "Reduce platform fee from 5% to 3%")
```

#### Vote on a Proposal
```clarity
(contract-call? .ContractorProtocol vote-on-proposal u1 true)
```

#### Query Proposal Details
```clarity
(contract-call? .ContractorProtocol get-proposal u1)
```

### For Contract Owner

#### Register a Rating Oracle
```clarity
(contract-call? .ContractorProtocol register-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Deactivate a Rating Oracle
```clarity
(contract-call? .ContractorProtocol deactivate-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Update Platform Fee
```clarity
(contract-call? .ContractorProtocol update-platform-fee u3)
```

## Contract Functions Documentation

### Public Functions

#### `register-contractor`
Registers a new contractor on the platform.

**Parameters:**
- `name` (string-ascii 50): The contractor's business or service name

**Returns:** `(response uint uint)` - The contractor ID on success

**Access:** Anyone (one registration per address)

---

#### `register-oracle`
Registers a new rating oracle authorized to submit ratings.

**Parameters:**
- `oracle-address` (principal): The address of the oracle to register

**Returns:** `(response bool uint)` - Success status

**Access:** Contract owner only

---

#### `deactivate-oracle`
Deactivates an existing rating oracle.

**Parameters:**
- `oracle-address` (principal): The address of the oracle to deactivate

**Returns:** `(response bool uint)` - Success status

**Access:** Contract owner only

---

#### `submit-rating`
Submits a performance rating for a contractor.

**Parameters:**
- `contractor-id` (uint): The ID of the contractor being rated
- `rating-score` (uint): Rating score between 0-100
- `job-reference` (string-ascii 100): Reference identifier for the job
- `comment` (string-ascii 500): Detailed feedback about the contractor's performance

**Returns:** `(response uint uint)` - The rating ID on success

**Access:** Active rating oracles only

**Notes:**
- Automatically updates contractor reputation using weighted average
- Increments contractor's total jobs completed and total ratings
- Rating must be between 0-100

---

#### `update-contractor-status`
Updates the operational status of a contractor.

**Parameters:**
- `contractor-id` (uint): The contractor's ID
- `new-status` (string-ascii 20): The new status (e.g., "active", "inactive", "suspended")

**Returns:** `(response bool uint)` - Success status

**Access:** The contractor themselves or contract owner

---

#### `create-proposal`
Creates a new governance proposal for community voting.

**Parameters:**
- `description` (string-ascii 500): Description of the proposed change

**Returns:** `(response uint uint)` - The proposal ID on success

**Access:** Registered contractors with reputation >= 50

---

#### `vote-on-proposal`
Casts a vote on an active governance proposal.

**Parameters:**
- `proposal-id` (uint): The ID of the proposal
- `vote-for` (bool): true for supporting, false for opposing

**Returns:** `(response bool uint)` - Success status

**Access:** Active registered contractors (one vote per proposal)

---

#### `update-platform-fee`
Updates the platform fee percentage.

**Parameters:**
- `new-fee-percentage` (uint): The new fee percentage (0-100)

**Returns:** `(response bool uint)` - Success status

**Access:** Contract owner only

---

### Read-Only Functions

#### `get-contractor`
Retrieves contractor information by contractor ID.

**Parameters:**
- `contractor-id` (uint): The contractor's ID

**Returns:** Contractor details or none

---

#### `get-contractor-by-address`
Retrieves contractor information by their wallet address.

**Parameters:**
- `address` (principal): The contractor's wallet address

**Returns:** Contractor details or none

---

#### `get-oracle`
Retrieves rating oracle information.

**Parameters:**
- `oracle-address` (principal): The oracle's wallet address

**Returns:** Oracle details or none

---

#### `get-rating`
Retrieves rating information by rating ID.

**Parameters:**
- `rating-id` (uint): The rating ID

**Returns:** Rating details or none

---

#### `get-proposal`
Retrieves proposal information by proposal ID.

**Parameters:**
- `proposal-id` (uint): The proposal ID

**Returns:** Proposal details or none

---

#### `get-vote`
Retrieves vote information for a specific voter on a proposal.

**Parameters:**
- `proposal-id` (uint): The proposal ID
- `voter` (principal): The voter's address

**Returns:** Vote details or none

---

#### `get-platform-fee`
Retrieves the current platform fee percentage.

**Returns:** Current platform fee percentage

---

#### `get-next-contractor-id`
Retrieves the next contractor ID to be assigned.

**Returns:** Next contractor ID

---

#### `get-next-rating-id`
Retrieves the next rating ID to be assigned.

**Returns:** Next rating ID

---

#### `get-next-proposal-id`
Retrieves the next proposal ID to be assigned.

**Returns:** Next proposal ID

---

#### `is-active-oracle`
Checks if an address is an active rating oracle.

**Parameters:**
- `oracle-address` (principal): The address to check

**Returns:** true if active oracle, false otherwise

---

### Private Functions

#### `calculate-new-reputation`
Calculates updated reputation score using weighted average algorithm.

**Algorithm:**
```
new_reputation = ((current_reputation * (total_ratings - 1)) + new_rating) / total_ratings
```

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Audit the contract thoroughly before mainnet deployment

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

6. Verify contract deployment on Stacks Explorer

### Post-Deployment Steps

1. **Register Initial Oracles**: Register trusted rating oracles immediately after deployment
```clarity
(contract-call? .ContractorProtocol register-oracle 'SP2...)
```

2. **Verify Owner Functions**: Test owner-only functions work as expected

3. **Configure Platform Fee**: Adjust platform fee if different from default 5%

4. **Document Contract Address**: Record the deployed contract address for frontend integration

5. **Monitor Contract Events**: Set up monitoring for contract interactions and events

## Security Considerations

### Access Control
- **Owner Privileges**: Only the contract owner (deployer) can register/deactivate oracles and update platform fees
- **Oracle Authorization**: Only registered, active oracles can submit ratings
- **Contractor Verification**: Governance actions require active contractor status
- **Vote Protection**: Each contractor can vote only once per proposal

### Reputation System
- **Weighted Average**: Reputation calculation uses weighted averages to prevent single-rating manipulation
- **Score Boundaries**: Rating scores are validated to be within 0-100 range
- **Initial Neutrality**: New contractors start with neutral 50 score to prevent gaming

### Data Integrity
- **Unique Identifiers**: Auto-incrementing IDs prevent conflicts
- **Address Mapping**: Bidirectional mapping between addresses and contractor IDs
- **Immutable Records**: Submitted ratings are permanently recorded on-chain
- **Status Validation**: Functions verify contractor and oracle status before operations

### Best Practices
- **Oracle Selection**: Carefully vet and select trustworthy rating oracles
- **Regular Audits**: Periodically review oracle performance and contractor ratings
- **Governance Oversight**: Monitor proposal creation and voting patterns
- **Fee Management**: Consider economic impact before changing platform fees
- **Status Monitoring**: Track contractor status changes for suspicious patterns

### Known Limitations
- **Oracle Centralization**: Oracle registration is centralized to contract owner
- **Vote Weight**: All contractor votes have equal weight regardless of reputation
- **Proposal Execution**: Proposals track votes but don't automatically execute changes
- **Fee Collection**: Platform fee tracking without automatic collection mechanism
- **Rating Appeals**: No built-in mechanism for contractors to dispute ratings

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for decentralized contractor governance.
