# Renewable Energy IP Registry

A smart contract for registering, managing, and transferring intellectual property rights for renewable energy technologies and sustainable innovations on the Stacks blockchain.

## Overview

The Renewable Energy IP Registry provides a decentralized platform for inventors and organizations to register patents for clean energy technology and sustainable innovations. Built on Clarity for the Stacks blockchain, this contract ensures transparent, immutable, and verifiable ownership records for intellectual property in the renewable energy sector.

## Features

- **Patent Registration**: Register new patents with comprehensive metadata including title, description, category, and optional IPFS documentation links
- **Ownership Management**: Clear ownership tracking with the ability to transfer patent rights between principals
- **Transfer History**: Complete audit trail of all patent transfers with timestamps
- **Status Management**: Update patent status (active, expired, revoked) as needed
- **IPFS Integration**: Optional IPFS hash storage for linking to detailed documentation and supporting materials
- **Query Functions**: Comprehensive read-only functions for retrieving patent information, ownership status, and transfer history
- **Access Control**: Owner-only permissions for patent modifications and transfers
- **Immutable Records**: Inventor and filing date information preserved permanently

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Patent Record
```clarity
{
    title: (string-ascii 256),
    description: (string-utf8 1024),
    owner: principal,
    inventor: principal,
    filing-date: uint,
    category: (string-ascii 64),
    status: (string-ascii 20),
    ipfs-hash: (optional (string-ascii 64))
}
```

#### Transfer Record
```clarity
{
    from: principal,
    to: principal,
    timestamp: uint
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Patent not found |
| u102 | err-unauthorized | Caller not authorized for this action |
| u103 | err-already-exists | Patent already exists |
| u104 | err-invalid-input | Invalid input parameters |
| u105 | err-transfer-failed | Transfer operation failed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or later
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli)
- Node.js v16+ (for testing and deployment scripts)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd renewable-energy
```

2. Navigate to the contract directory:
```bash
cd renewable-energy_contract
```

3. Verify the installation:
```bash
clarinet --version
```

4. Check the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a New Patent

```clarity
(contract-call? .renewable-energy register-patent
    "High-Efficiency Solar Panel Design"
    u"Advanced photovoltaic cell configuration with 35% efficiency rating using novel semiconductor materials."
    "Solar Energy"
    (some "QmXx1234567890abcdefghijklmnopqrstuvwxyz"))
```

**Returns**: `(ok u1)` with the patent ID

### Transfer Patent Ownership

```clarity
(contract-call? .renewable-energy transfer-patent
    u1
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

**Returns**: `(ok true)` on success

### Update Patent Status

```clarity
(contract-call? .renewable-energy update-patent-status
    u1
    "expired")
```

**Returns**: `(ok true)` on success

### Update IPFS Documentation Hash

```clarity
(contract-call? .renewable-energy update-ipfs-hash
    u1
    "QmYy9876543210zyxwvutsrqponmlkjihgfedcba")
```

**Returns**: `(ok true)` on success

### Query Patent Details

```clarity
(contract-call? .renewable-energy get-patent u1)
```

**Returns**: Patent record with all details

### Check Patent Ownership

```clarity
(contract-call? .renewable-energy is-patent-owner
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u1)
```

**Returns**: `(ok true)` or `(ok false)`

### Get Transfer History

```clarity
(contract-call? .renewable-energy get-transfer u1 u1)
```

**Returns**: Transfer record for the specified patent and transfer index

### Get Total Patents

```clarity
(contract-call? .renewable-energy get-total-patents)
```

**Returns**: `(ok uint)` with total number of registered patents

## Contract Functions Documentation

### Public Functions

#### register-patent
Registers a new patent in the system.

**Parameters:**
- `title` (string-ascii 256): Patent title
- `description` (string-utf8 1024): Detailed patent description
- `category` (string-ascii 64): Technology category (e.g., "Solar Energy", "Wind Power", "Battery Technology")
- `ipfs-hash` (optional string-ascii 64): IPFS hash for additional documentation

**Returns:** `(ok uint)` with the new patent ID

**Access:** Public - any principal can register

**Validations:**
- Title must not be empty
- Description must not be empty
- Category must not be empty

#### transfer-patent
Transfers patent ownership to a new principal.

**Parameters:**
- `patent-id` (uint): ID of the patent to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success

**Access:** Current patent owner only

**Validations:**
- Patent must exist
- Caller must be current owner
- New owner must be different from current owner

**Side Effects:**
- Updates patent owner
- Records transfer in history
- Updates ownership tracking maps
- Increments transfer count

#### update-patent-status
Updates the status of a patent.

**Parameters:**
- `patent-id` (uint): ID of the patent
- `new-status` (string-ascii 20): New status (e.g., "active", "expired", "revoked")

**Returns:** `(ok true)` on success

**Access:** Patent owner only

**Validations:**
- Patent must exist
- Caller must be owner

#### update-ipfs-hash
Updates the IPFS hash for patent documentation.

**Parameters:**
- `patent-id` (uint): ID of the patent
- `new-hash` (string-ascii 64): New IPFS hash

**Returns:** `(ok true)` on success

**Access:** Patent owner only

**Validations:**
- Patent must exist
- Caller must be owner

### Read-Only Functions

#### get-patent
Retrieves complete patent information.

**Parameters:**
- `patent-id` (uint): ID of the patent

**Returns:** `(ok (optional patent-record))`

#### get-patent-owner
Gets the current owner of a patent.

**Parameters:**
- `patent-id` (uint): ID of the patent

**Returns:** `(ok principal)` or error if not found

#### is-patent-owner
Checks if a principal owns a specific patent.

**Parameters:**
- `owner` (principal): Address to check
- `patent-id` (uint): ID of the patent

**Returns:** `(ok bool)`

#### get-total-patents
Returns the total number of patents registered.

**Parameters:** None

**Returns:** `(ok uint)`

#### get-transfer
Retrieves a specific transfer record.

**Parameters:**
- `patent-id` (uint): ID of the patent
- `transfer-index` (uint): Index of the transfer (starts at 1)

**Returns:** `(ok (optional transfer-record))`

#### get-transfer-count
Gets the total number of transfers for a patent.

**Parameters:**
- `patent-id` (uint): ID of the patent

**Returns:** `(ok uint)`

#### get-patent-status
Retrieves the current status of a patent.

**Parameters:**
- `patent-id` (uint): ID of the patent

**Returns:** `(ok string-ascii)` or error if not found

#### get-patent-category
Gets the category of a patent.

**Parameters:**
- `patent-id` (uint): ID of the patent

**Returns:** `(ok string-ascii)` or error if not found

## Deployment Guide

### Local Development (Devnet)

1. Start the local development environment:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
stacks-cli contract-info <contract-address>.renewable-energy
```

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Important: Ensure you have sufficient STX for deployment fees

5. Verify the deployed contract:
```bash
stacks-cli contract-info <contract-address>.renewable-energy
```

### Post-Deployment Verification

1. Test read functions:
```bash
clarinet console
> (contract-call? .renewable-energy get-total-patents)
```

2. Test patent registration with a sample patent

3. Verify all public functions are accessible

4. Confirm error handling works as expected

## Security Notes

### Access Control

- **Owner Restrictions**: Only patent owners can transfer, update status, or modify IPFS hashes
- **Immutable Data**: Inventor and filing date cannot be changed after registration
- **Transfer Validation**: Prevents transfers to the current owner

### Best Practices

1. **IPFS Storage**: Store detailed documentation on IPFS and reference via hash for immutability and reduced on-chain storage costs

2. **Input Validation**: Always validate patent IDs and ensure they exist before performing operations

3. **Patent Categories**: Use consistent category naming conventions for easier querying and filtering

4. **Status Management**: Implement a clear status lifecycle (active -> expired/revoked)

5. **Transfer Documentation**: Keep detailed off-chain records that correspond to on-chain transfers

### Known Limitations

- Patent IDs are sequential and start from 1
- Title length is limited to 256 ASCII characters
- Description length is limited to 1024 UTF-8 characters
- IPFS hash length is limited to 64 ASCII characters
- No built-in dispute resolution mechanism
- No automatic expiration based on time periods

### Audit Recommendations

Before mainnet deployment:
- Conduct a professional security audit
- Test all edge cases thoroughly
- Verify gas costs for all operations
- Test with maximum-length inputs
- Validate transfer history tracking accuracy
- Test concurrent operations if applicable

## Patent Categories

Suggested categories for renewable energy patents:

- Solar Energy
- Wind Power
- Hydroelectric
- Geothermal
- Biomass Energy
- Battery Technology
- Energy Storage
- Smart Grid
- Electric Vehicles
- Carbon Capture
- Energy Efficiency
- Hydrogen Fuel
- Tidal Energy
- Wave Energy
- Nuclear Fusion
- Waste-to-Energy

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Review the Clarity documentation: https://docs.stacks.co/clarity

## Version History

### v1.0.0
- Initial release
- Patent registration functionality
- Transfer ownership capability
- Status management
- IPFS integration
- Complete query interface
- Transfer history tracking
