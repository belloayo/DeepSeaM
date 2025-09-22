# DeepSea Mining Consortium - Smart Contract

A sophisticated blockchain-based system for managing succession protocols and resource allocation in decentralized deep sea mining operations on the Stacks blockchain.

## 🌊 Overview

The DeepSea Mining Consortium smart contract enables the creation and management of deep sea mining vessels with autonomous succession protocols. The system allows vessel captains to designate beneficiaries, track resource extraction, and implement automated succession protocols when captains fail to surface within specified timeframes.

### Key Features

- **Vessel Deployment**: Create and register new deep sea mining vessels
- **Succession Protocol**: Automated handover of vessel control when captains are unresponsive
- **Resource Tracking**: Comprehensive mineral extraction and allocation management
- **Navigation Control**: Designated navigators for emergency protocol execution
- **Input Validation**: Robust validation for all operations and data integrity

## 🚀 Quick Start

### Prerequisites

- Stacks blockchain environment
- Clarity smart contract development tools
- Access to Stacks testnet or mainnet

### Deployment

1. Deploy the contract to your Stacks network
2. The deployer automatically becomes the fleet admiral
3. Begin creating vessels using the `deploy-vessel` function

## 📚 Contract Functions

### Public Functions

#### `deploy-vessel(navigator)`
Deploy a new deep sea mining vessel with a designated navigator.

**Parameters:**
- `navigator` (principal): The navigator responsible for emergency protocols

**Returns:** Success or error code

**Example:**
```clarity
(deploy-vessel 'SP1NAVIGATOR123...)
```

#### `designate-beneficiary(beneficiary, extraction, mineral, log)`
Assign beneficiaries to receive mineral extraction allocations.

**Parameters:**
- `beneficiary` (principal): The beneficiary address
- `extraction` (uint): Extraction ratio (1-100)
- `mineral` (string-ascii 14): Mineral type from valid list
- `log` (optional string-utf8 256): Depth log information

**Valid Mineral Types:**
- `RARE-EARTH-METALS`
- `SONAR-EQUIPMENT`
- `PRECIOUS-GEMS`
- `DEEP-SEA-TECH`
- `MINING-PODS`
- `OCEAN-CHARTS`

**Example:**
```clarity
(designate-beneficiary 'SP1BENEFICIARY123... u50 "RARE-EARTH-METALS" (some u"Depth: 2000m, Temp: 4°C"))
```

#### `submit-surface-report(optional-mission)`
Submit a surface report to reset the mission timer.

**Parameters:**
- `optional-mission` (optional uint): Mission duration in seconds (30-365 days)

**Example:**
```clarity
(submit-surface-report (some u5184000)) ;; 60 days
```

#### `execute-succession-protocol(vessel-captain)`
Execute the succession protocol for an unresponsive captain (navigator only).

**Parameters:**
- `vessel-captain` (principal): The captain whose vessel control is being transferred

**Example:**
```clarity
(execute-succession-protocol 'SP1CAPTAIN123...)
```

#### `surface-vessel()`
Surface your vessel (captain only).

**Example:**
```clarity
(surface-vessel)
```

#### `update-navigator(new-navigator)`
Update the navigator for your vessel (captain only).

**Parameters:**
- `new-navigator` (principal): New navigator address

**Example:**
```clarity
(update-navigator 'SP1NEWNAVIGATOR123...)
```

### Read-Only Functions

#### `get-vessel(captain)`
Retrieve vessel information for a specific captain.

**Returns:** Vessel data structure or none

#### `get-beneficiary(vessel-captain, beneficiary)`
Get beneficiary details for a specific vessel and beneficiary combination.

**Returns:** Beneficiary data structure or none

#### `is-vessel-submerged(captain)`
Check if a vessel is currently active and submerged.

**Returns:** Boolean value

#### `get-captain-records(captain)`
Retrieve captain's surface records and mission data.

**Returns:** Captain records or none

#### `get-valid-mineral-types()`
Get the list of supported mineral types.

**Returns:** List of valid mineral type strings

## 📊 Data Structures

### Vessel Structure
```clarity
{
    submerged: bool,
    navigator: principal,
    last-protocol-update: uint,
    protocol-activated: bool,
    total-extraction: uint
}
```

### Beneficiary Structure
```clarity
{
    mineral-extraction: uint,
    mineral-type: (string-ascii 14),
    depth-log: (optional (string-utf8 256))
}
```

### Captain Records Structure
```clarity
{
    last-surface-time: uint,
    dive-mission: uint
}
```

## ⚡ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | `ERR-ACCESS-DENIED` | Unauthorized access to function |
| 101 | `ERR-VESSEL-ALREADY-SUBMERGED` | Vessel already exists for this captain |
| 102 | `ERR-VESSEL-NOT-FOUND` | Vessel does not exist |
| 103 | `ERR-INVALID-CAPTAIN` | Invalid captain specified |
| 104 | `ERR-PROTOCOL-ACTIVATED` | Succession protocol already activated |
| 105 | `ERR-INSUFFICIENT-RESOURCES` | Not enough resources for operation |
| 106 | `ERR-INVALID-DIVE-DURATION` | Dive duration outside valid range |
| 107 | `ERR-ZERO-EXTRACTION` | Invalid extraction amount |
| 108 | `ERR-INVALID-NAVIGATOR` | Invalid navigator specified |
| 109 | `ERR-INVALID-MINERAL-TYPE` | Unsupported mineral type |
| 110 | `ERR-INVALID-DEPTH-LOG` | Invalid depth log format |
| 111 | `ERR-INVALID-EXTRACTION-RATIO` | Extraction ratio exceeds limits |

## 🔧 Configuration Constants

- **Minimum Dive Duration**: 30 days (2,592,000 seconds)
- **Maximum Dive Duration**: 365 days (31,536,000 seconds)
- **Minimum Extraction Ratio**: 1%
- **Maximum Extraction Ratio**: 100%

## 🛡️ Security Features

### Input Validation
- All inputs are sanitized and validated against predefined constraints
- Extraction ratios are clamped to valid ranges (1-100)
- Mission durations are validated against safe operational limits
- Mineral types are restricted to predefined list

### Access Control
- Captains can only operate their own vessels
- Navigators can only execute succession protocols for their assigned vessels
- Beneficiaries cannot be the same as the vessel captain
- Protocol activation prevents further modifications

### Data Integrity
- Comprehensive error handling for all edge cases
- Atomic operations ensure data consistency
- Block height tracking for temporal operations

## 🔄 Typical Workflow

1. **Deploy Vessel**: Captain deploys a new vessel with a designated navigator
2. **Set Beneficiaries**: Captain assigns beneficiaries with extraction ratios and mineral types
3. **Submit Reports**: Captain regularly submits surface reports to maintain active status
4. **Emergency Protocol**: If captain fails to surface within mission duration, navigator can execute succession protocol
5. **Surface**: Captain can surface vessel manually at any time

## 📋 Usage Examples

### Complete Vessel Setup
```clarity
;; 1. Deploy vessel
(deploy-vessel 'SP1NAVIGATOR123...)

;; 2. Designate beneficiaries
(designate-beneficiary 'SP1BENEFICIARY1... u30 "RARE-EARTH-METALS" (some u"Deep trench mining"))
(designate-beneficiary 'SP1BENEFICIARY2... u20 "PRECIOUS-GEMS" (some u"Volcanic vent extraction"))

;; 3. Submit surface report
(submit-surface-report (some u7776000)) ;; 90 days mission
```

### Emergency Succession
```clarity
;; Navigator executes succession protocol
(execute-succession-protocol 'SP1CAPTAIN123...)
```
