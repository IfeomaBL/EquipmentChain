# EquipmentChain

A decentralized industrial asset lifecycle management system built on Stacks blockchain, providing tamper-proof equipment tracking secured by Bitcoin's infrastructure.

## Overview

EquipmentChain delivers transparent, immutable tracking of industrial equipment throughout its operational lifecycle. Manufacturing facilities, construction companies, and industrial operators can maintain verifiable maintenance records, track equipment assignments, and ensure compliance with complete visibility.

## Features

- **Equipment Registry**: Onboard and track equipment with unique serial numbers
- **Operator Management**: Assign and reassign equipment to operators with full audit trail
- **Condition Tracking**: Monitor equipment health through operational lifecycle
- **Maintenance Records**: Immutable history of all service activities and inspections
- **Technician Certification**: Authorize service personnel to perform maintenance
- **Facility Tracking**: Record equipment locations across multiple sites

## Equipment Conditions

- **NEW** (0): Equipment has been newly acquired and registered
- **OPERATIONAL** (1): Equipment is in active service and functioning
- **MAINTENANCE** (2): Equipment is undergoing service or repair
- **RETIRED** (3): Equipment has been decommissioned or disposed

## Smart Contract Functions

### Public Functions

#### `onboard-equipment`
Register new equipment in the tracking system.

```clarity
(onboard-equipment 
    (serial-number (string-ascii 100)) 
    (facility-location (string-ascii 100)) 
    (equipment-class (string-ascii 100)))
```

**Parameters:**
- `serial-number`: Unique equipment identifier (serial, model number, etc.)
- `facility-location`: Current facility or site location
- `equipment-class`: Equipment type or category (crane, forklift, generator, etc.)

**Returns:** Equipment ID (uint)

#### `modify-equipment-condition`
Update the condition status of equipment.

```clarity
(modify-equipment-condition 
    (equipment-id uint) 
    (new-condition uint) 
    (service-location (string-ascii 100)) 
    (service-notes (string-ascii 256)))
```

**Access:** Assigned operator or certified technician

#### `reassign-equipment`
Transfer equipment assignment to a new operator.

```clarity
(reassign-equipment 
    (equipment-id uint) 
    (new-operator principal) 
    (service-location (string-ascii 100)) 
    (service-notes (string-ascii 256)))
```

**Access:** Assigned operator or certified technician

#### `certify-technician`
Grant maintenance permissions to a technician.

```clarity
(certify-technician (technician principal))
```

#### `decertify-technician`
Revoke maintenance permissions from a technician.

```clarity
(decertify-technician (technician principal))
```

### Read-Only Functions

#### `lookup-equipment`
Retrieve complete equipment information.

```clarity
(lookup-equipment (equipment-id uint))
```

#### `lookup-record`
Get specific maintenance record entry.

```clarity
(lookup-record (equipment-id uint) (record-id uint))
```

#### `lookup-record-count`
Get total number of maintenance records for equipment.

```clarity
(lookup-record-count (equipment-id uint))
```

#### `validate-technician`
Check if a technician is certified by an owner.

```clarity
(validate-technician (technician principal) (primary-owner principal))
```

## Use Cases

- **Manufacturing Operations**: Track machinery and production equipment
- **Construction Sites**: Monitor heavy equipment across job sites
- **Facility Management**: Maintain building systems and infrastructure
- **Mining Operations**: Track heavy machinery and vehicles
- **Energy Sector**: Monitor generators, turbines, and critical equipment
- **Fleet Management**: Track vehicles and mobile equipment

## Error Codes

- `u100`: Owner-only operation
- `u101`: Equipment not found
- `u102`: Unauthorized modifier
- `u103`: Equipment already exists
- `u104`: Invalid condition value

## Security Considerations

- All maintenance actions are permanently recorded on the blockchain
- Only assigned operators and certified technicians can modify equipment
- Primary owner information preserved for technician certification
- Gas fees in STX required for all state-changing transactions
- Complete service history available for safety compliance audits

## Architecture

EquipmentChain uses an efficient data structure:
- **equipment-catalog**: Core equipment data storage
- **maintenance-records**: Detailed service history
- **record-counter**: Efficient record tracking
- **certified-technicians**: Technician permission management

## Compliance & Safety

EquipmentChain supports regulatory compliance by:
- Maintaining immutable service records
- Tracking operator assignments for accountability
- Recording inspection dates and findings
- Providing audit trails for safety investigations
- Documenting equipment lifecycle for depreciation
