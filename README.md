# CryptoMain

A Clarity smart contract for measuring cryptocurrency adoption through institutional inflows, regulatory clarity, and mainstream integration metrics across different regions and time periods.

## Overview

CryptoMain is a decentralized smart contract built on the Stacks blockchain that tracks and quantifies cryptocurrency adoption metrics. The contract provides a transparent, immutable system for recording and analyzing adoption data across multiple regions, enabling data-driven insights into cryptocurrency market maturation.

## Features

- **Multi-Metric Tracking**: Monitors three key adoption indicators:
  - Institutional Inflow (40% weight)
  - Regulatory Clarity (30% weight)
  - Mainstream Integration (30% weight)

- **Regional Analysis**: Track adoption metrics for multiple geographic regions with customizable identifiers

- **Time-Series Data**: Store historical metrics across different time periods for trend analysis

- **Composite Scoring**: Automatic calculation of weighted composite adoption scores

- **Access Control**: Role-based permissions with authorized reporters and contract owner privileges

- **Region Management**: Register, track, and toggle status of monitored regions

- **Contract Governance**: Pause/unpause functionality for emergency situations

- **Data Integrity**: Input validation ensuring all metrics fall within valid ranges (0-100)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Architecture

#### Data Structures

**Adoption Metrics Map**
```clarity
{region: (string-ascii 50), period: uint} -> {
    institutional-inflow: uint,
    regulatory-clarity: uint,
    mainstream-integration: uint,
    composite-score: uint,
    last-updated: uint,
    updated-by: principal
}
```

**Region Info Map**
```clarity
(string-ascii 50) -> {
    name: (string-ascii 100),
    active: bool,
    created-at: uint
}
```

**Authorized Reporters Map**
```clarity
principal -> bool
```

#### Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Resource not found
- `u102`: Invalid value provided
- `u103`: Resource already exists
- `u104`: Unauthorized access

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart) - For deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CryptoMain
```

2. Navigate to the contract directory:
```bash
cd CryptoMain_contract
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Initializing the Contract

After deployment, initialize the contract to add the owner as an authorized reporter:

```clarity
(contract-call? .CryptoMain initialize)
```

### Registering a Region

Only the contract owner can register new regions:

```clarity
(contract-call? .CryptoMain register-region "US" "United States")
(contract-call? .CryptoMain register-region "EU" "European Union")
(contract-call? .CryptoMain register-region "ASIA" "Asia Pacific")
```

### Adding Authorized Reporters

Grant reporting permissions to trusted principals:

```clarity
(contract-call? .CryptoMain add-reporter 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Submitting Metrics

Authorized reporters can submit adoption metrics (scores from 0-100):

```clarity
(contract-call? .CryptoMain submit-metrics
    "US"           ;; region
    u202401        ;; period (e.g., January 2024)
    u75            ;; institutional-inflow
    u60            ;; regulatory-clarity
    u80            ;; mainstream-integration
)
```

This returns the calculated composite score: `(ok u72)` (75*0.4 + 60*0.3 + 80*0.3 = 72)

### Updating Existing Metrics

Modify previously submitted metrics:

```clarity
(contract-call? .CryptoMain update-metrics
    "US"
    u202401
    u80
    u65
    u85
)
```

### Querying Metrics

Retrieve adoption metrics for analysis:

```clarity
;; Get all metrics for a region and period
(contract-call? .CryptoMain get-adoption-metrics "US" u202401)

;; Get only the composite score
(contract-call? .CryptoMain get-composite-score "US" u202401)

;; Get individual metric components
(contract-call? .CryptoMain get-institutional-inflow "US" u202401)
(contract-call? .CryptoMain get-regulatory-clarity "US" u202401)
(contract-call? .CryptoMain get-mainstream-integration "US" u202401)
```

### Region Information

Query region status and metadata:

```clarity
;; Get region details
(contract-call? .CryptoMain get-region-info "US")

;; Get total registered regions
(contract-call? .CryptoMain get-total-regions)
```

### Administrative Functions

Contract owner operations:

```clarity
;; Pause contract (prevents metric submissions)
(contract-call? .CryptoMain set-contract-paused true)

;; Unpause contract
(contract-call? .CryptoMain set-contract-paused false)

;; Toggle region active status
(contract-call? .CryptoMain toggle-region-status "US")

;; Remove a reporter
(contract-call? .CryptoMain remove-reporter 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract by adding the contract owner as an authorized reporter.
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `add-reporter (reporter principal)`
Adds a new authorized reporter who can submit metrics.
- **Access**: Contract owner only
- **Parameters**:
  - `reporter`: Principal address to authorize
- **Returns**: `(response bool uint)`

#### `remove-reporter (reporter principal)`
Removes authorization from a reporter.
- **Access**: Contract owner only
- **Parameters**:
  - `reporter`: Principal address to deauthorize
- **Returns**: `(response bool uint)`

#### `register-region (region (string-ascii 50)) (name (string-ascii 100))`
Registers a new geographic region for tracking.
- **Access**: Contract owner only
- **Parameters**:
  - `region`: Region identifier (max 50 characters)
  - `name`: Full region name (max 100 characters)
- **Returns**: `(response bool uint)`
- **Errors**: `err-already-exists` if region already registered

#### `submit-metrics`
Submits adoption metrics for a region and time period.
- **Access**: Authorized reporters only
- **Parameters**:
  - `region`: Region identifier
  - `period`: Time period (uint, e.g., 202401 for Jan 2024)
  - `institutional-inflow`: Score 0-100
  - `regulatory-clarity`: Score 0-100
  - `mainstream-integration`: Score 0-100
- **Returns**: `(response uint uint)` - Composite score
- **Errors**:
  - `err-unauthorized` if caller not authorized or contract paused
  - `err-not-found` if region doesn't exist
  - `err-invalid-value` if any score exceeds 100

#### `update-metrics`
Updates existing metrics for a region and period.
- **Access**: Authorized reporters only
- **Parameters**: Same as `submit-metrics`
- **Returns**: `(response uint uint)` - New composite score
- **Errors**:
  - `err-not-found` if metrics don't exist for the region/period
  - Other errors same as `submit-metrics`

#### `toggle-region-status (region (string-ascii 50))`
Toggles a region's active status.
- **Access**: Contract owner only
- **Parameters**:
  - `region`: Region identifier
- **Returns**: `(response bool uint)`

#### `set-contract-paused (paused bool)`
Pauses or unpauses the contract.
- **Access**: Contract owner only
- **Parameters**:
  - `paused`: True to pause, false to unpause
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-adoption-metrics (region (string-ascii 50)) (period uint)`
Returns all adoption metrics for a specific region and period.
- **Returns**: `(optional {institutional-inflow: uint, regulatory-clarity: uint, mainstream-integration: uint, composite-score: uint, last-updated: uint, updated-by: principal})`

#### `get-region-info (region (string-ascii 50))`
Returns region metadata.
- **Returns**: `(optional {name: (string-ascii 100), active: bool, created-at: uint})`

#### `is-authorized-reporter (reporter principal)`
Checks if a principal is an authorized reporter.
- **Returns**: `bool`

#### `get-total-regions`
Returns the total number of registered regions.
- **Returns**: `(response uint uint)`

#### `is-contract-paused`
Checks if the contract is currently paused.
- **Returns**: `bool`

#### `get-contract-owner`
Returns the contract owner's principal.
- **Returns**: `(response principal uint)`

#### `get-composite-score (region (string-ascii 50)) (period uint)`
Returns only the composite score for a region/period.
- **Returns**: `(response uint uint)`

#### `get-institutional-inflow (region (string-ascii 50)) (period uint)`
Returns only the institutional inflow score.
- **Returns**: `(response uint uint)`

#### `get-regulatory-clarity (region (string-ascii 50)) (period uint)`
Returns only the regulatory clarity score.
- **Returns**: `(response uint uint)`

#### `get-mainstream-integration (region (string-ascii 50)) (period uint)`
Returns only the mainstream integration score.
- **Returns**: `(response uint uint)`

## Deployment Guide

### Using Clarinet

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to devnet for testing:
```bash
clarinet integrate
```

3. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p <deployment-plan>
```

4. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p <deployment-plan>
```

### Post-Deployment Steps

1. Call `initialize` function immediately after deployment
2. Register initial regions using `register-region`
3. Add authorized reporters using `add-reporter`
4. Begin submitting metrics through authorized reporters

### Verification

After deployment, verify the contract:
```clarity
;; Check contract owner
(contract-call? .CryptoMain get-contract-owner)

;; Verify initialization
(contract-call? .CryptoMain is-authorized-reporter <owner-address>)

;; Check contract status
(contract-call? .CryptoMain is-contract-paused)
```

## Scoring Methodology

The composite adoption score is calculated using a weighted average:

```
Composite Score = (Institutional Inflow × 0.40) +
                  (Regulatory Clarity × 0.30) +
                  (Mainstream Integration × 0.30)
```

### Metric Definitions

- **Institutional Inflow (40%)**: Measures the volume and growth of institutional investment, including corporate treasuries, investment funds, and traditional financial institutions entering the crypto space.

- **Regulatory Clarity (30%)**: Assesses the clarity and favorability of cryptocurrency regulations, including licensing frameworks, tax guidelines, and legal recognition.

- **Mainstream Integration (30%)**: Evaluates the adoption of cryptocurrency in everyday commerce, payment systems, and integration with traditional financial infrastructure.

All individual metrics are scored on a scale of 0-100, where:
- 0-25: Minimal adoption
- 26-50: Emerging adoption
- 51-75: Moderate adoption
- 76-100: High adoption

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to register regions, manage reporters, and pause the contract. The owner is set to `tx-sender` at deployment and cannot be changed.

- **Authorized Reporters**: Can submit and update metrics but cannot perform administrative functions.

- **Immutability**: Once metrics are submitted, they can only be updated by authorized reporters. Historical data cannot be deleted.

### Best Practices

1. **Reporter Management**:
   - Only authorize trusted entities with verified credentials
   - Regularly audit the list of authorized reporters
   - Remove reporters immediately if credentials are compromised

2. **Metric Validation**:
   - All scores are validated to be within 0-100 range
   - Contract checks for region existence before accepting metrics
   - Duplicate submissions for the same region/period will overwrite previous data

3. **Emergency Controls**:
   - Use `set-contract-paused` to halt operations if issues are detected
   - Pausing prevents metric submissions but preserves read access
   - Only unpause after thorough investigation and resolution

4. **Region Management**:
   - Verify region identifiers before registration to avoid duplicates
   - Use consistent naming conventions for periods (e.g., YYYYMM format)
   - Consider region active status when analyzing aggregate data

### Known Limitations

- Metrics cannot be deleted once submitted, only updated
- Contract owner cannot be transferred after deployment
- Region identifiers are limited to 50 ASCII characters
- Maximum score is hardcoded to 100 and cannot be changed

### Audit Recommendations

Before mainnet deployment, consider:
- Independent security audit of contract logic
- Testing with various edge cases and invalid inputs
- Verification of composite score calculation accuracy
- Testing pause/unpause functionality under different states
- Validation of reporter authorization workflows

## License

This project is provided as-is for cryptocurrency adoption tracking purposes.

## Contributing

Contributions to improve the contract or documentation are welcome. Please ensure:
- All changes maintain backward compatibility
- Comprehensive testing is performed
- Documentation is updated to reflect changes
- Security implications are carefully considered

## Support

For questions, issues, or suggestions regarding the CryptoMain smart contract, please open an issue in the project repository.
