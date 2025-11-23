# SpiritProof

A blockchain-based NFT authentication system for alcoholic beverage batches on the Stacks blockchain. SpiritProof provides secure, immutable proof of authenticity for alcoholic beverages and enables age verification compliance through on-chain tracking.

## Overview

SpiritProof mints SIP-009 compliant NFTs that represent individual batches of alcoholic beverages. Each NFT contains comprehensive metadata about the batch including production details, alcohol content, volume, and cryptographic verification hashes. The system supports regulatory compliance through authorized verifier management and verification logging.

## Features

- **NFT-Based Authentication**: Each beverage batch is represented as a unique, non-fungible token with immutable metadata
- **Comprehensive Batch Tracking**: Store detailed information including batch number, beverage type, production date, alcohol content, and volume
- **Batch Sealing**: Lock batch metadata to prevent unauthorized modifications after finalization
- **Authorized Verifier System**: Manage a whitelist of principals authorized to mint tokens (e.g., regulatory bodies, certified producers)
- **Age Verification Logging**: Track verification attempts for compliance and audit purposes
- **Cryptographic Verification**: Each batch includes a verification hash for additional security
- **Metadata Updates**: Update batch volume as inventory is consumed or sold (for unsealed batches)
- **SIP-009 Compliance**: Fully compliant with Stacks Improvement Proposal 009 NFT standard
- **Token Transfer**: Standard NFT transfer capabilities between principals
- **Token Burning**: Batch owners can permanently burn tokens when needed

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Standard**: SIP-009 (NFT Trait)

### Contract Details
- **Contract Name**: SpiritProof
- **Version**: 1.0.0
- **Token Type**: Non-Fungible Token (NFT)

### Data Structures

#### Batch Data
Each token stores the following metadata:
- `batch-number`: Unique batch identifier (string, max 64 chars)
- `beverage-type`: Type of alcoholic beverage (string, max 64 chars)
- `producer`: Principal address of the producer
- `production-date`: Unix timestamp or block height of production
- `alcohol-content`: Alcohol percentage * 100 (e.g., 4000 = 40.00%)
- `volume-liters`: Batch volume in liters
- `is-sealed`: Boolean flag indicating if batch is sealed
- `verification-hash`: 32-byte cryptographic hash for verification

#### Verification Log
Tracks compliance verification attempts:
- `token-id`: The batch token ID
- `verifier`: Principal who performed verification
- `timestamp`: Block height when verification occurred
- `verified`: Verification result (boolean)

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation requires contract owner privileges |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-token-exists | Token already exists |
| u103 | err-token-not-found | Token does not exist |
| u104 | err-not-authorized | Caller lacks required authorization |
| u105 | err-invalid-age | Invalid age verification |
| u106 | err-batch-sealed | Batch is sealed and cannot be modified |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher) - For running tests
- [npm](https://www.npmjs.com/) - Node package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SpiritProof
```

2. Install dependencies:
```bash
cd SpiritProof_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

## Usage

### Development Environment

Start the Clarinet console for interactive testing:
```bash
cd SpiritProof_contract
clarinet console
```

### Running Tests

Execute the test suite:
```bash
npm test
```

Run tests with coverage and cost analysis:
```bash
npm run test:report
```

Watch mode for continuous testing:
```bash
npm run test:watch
```

### Contract Deployment

1. Configure your deployment settings in the appropriate environment file:
   - `settings/Devnet.toml` - Local development
   - `settings/Testnet.toml` - Testnet deployment
   - `settings/Mainnet.toml` - Production deployment

2. Deploy using Clarinet:
```bash
clarinet deploy --network <devnet|testnet|mainnet>
```

## Contract Functions

### Public Functions

#### mint-batch
Mint a new SpiritProof NFT for a beverage batch.

**Parameters:**
- `recipient` (principal): Address to receive the NFT
- `batch-number` (string-ascii 64): Unique batch identifier
- `beverage-type` (string-ascii 64): Type of beverage (e.g., "Whiskey", "Beer")
- `production-date` (uint): Production timestamp
- `alcohol-content` (uint): Alcohol percentage * 100
- `volume-liters` (uint): Batch volume in liters
- `verification-hash` (buff 32): Cryptographic verification hash
- `token-uri` (string-ascii 256): IPFS or HTTP URI for token metadata

**Returns:** `(response uint uint)` - Token ID on success

**Authorization:** Contract owner or authorized verifiers only

**Example:**
```clarity
(contract-call? .SpiritProof mint-batch
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    "BATCH-2024-001"
    "Single Malt Whiskey"
    u1700000000
    u4000  ;; 40.00%
    u500   ;; 500 liters
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
    "ipfs://QmXyz123...")
```

#### transfer
Transfer an NFT to another principal.

**Parameters:**
- `token-id` (uint): ID of the token to transfer
- `sender` (principal): Current owner address
- `recipient` (principal): New owner address

**Returns:** `(response bool uint)`

**Authorization:** Token owner only

**Example:**
```clarity
(contract-call? .SpiritProof transfer
    u1
    tx-sender
    'ST2PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### seal-batch
Lock a batch to prevent further metadata modifications.

**Parameters:**
- `token-id` (uint): ID of the token to seal

**Returns:** `(response bool uint)`

**Authorization:** Token owner only

**Example:**
```clarity
(contract-call? .SpiritProof seal-batch u1)
```

#### update-batch-metadata
Update the volume of an unsealed batch.

**Parameters:**
- `token-id` (uint): ID of the token to update
- `volume-liters` (uint): New volume in liters

**Returns:** `(response bool uint)`

**Authorization:** Token owner only (batch must not be sealed)

**Example:**
```clarity
(contract-call? .SpiritProof update-batch-metadata u1 u450)
```

#### verify-age-compliance
Log an age verification check for a batch.

**Parameters:**
- `token-id` (uint): ID of the token being verified

**Returns:** `(response bool uint)`

**Authorization:** Any principal

**Example:**
```clarity
(contract-call? .SpiritProof verify-age-compliance u1)
```

#### add-verifier
Authorize a principal to mint new tokens.

**Parameters:**
- `verifier` (principal): Address to authorize

**Returns:** `(response bool uint)`

**Authorization:** Contract owner only

**Example:**
```clarity
(contract-call? .SpiritProof add-verifier 'ST2PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### remove-verifier
Revoke authorization from a verifier.

**Parameters:**
- `verifier` (principal): Address to deauthorize

**Returns:** `(response bool uint)`

**Authorization:** Contract owner only

**Example:**
```clarity
(contract-call? .SpiritProof remove-verifier 'ST2PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### set-base-uri
Update the base URI for token metadata.

**Parameters:**
- `new-base-uri` (string-ascii 256): New base URI (e.g., "ipfs://")

**Returns:** `(response bool uint)`

**Authorization:** Contract owner only

**Example:**
```clarity
(contract-call? .SpiritProof set-base-uri "https://metadata.spiritproof.io/")
```

#### burn
Permanently destroy an NFT.

**Parameters:**
- `token-id` (uint): ID of the token to burn

**Returns:** `(response bool uint)`

**Authorization:** Token owner only

**Example:**
```clarity
(contract-call? .SpiritProof burn u1)
```

### Read-Only Functions

#### get-last-token-id
Get the most recently minted token ID.

**Returns:** `(response uint uint)`

**Example:**
```clarity
(contract-call? .SpiritProof get-last-token-id)
```

#### get-batch-data
Retrieve complete batch metadata for a token.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response (optional {batch-number: string-ascii, ...}) uint)`

**Example:**
```clarity
(contract-call? .SpiritProof get-batch-data u1)
```

#### get-token-uri
Get the metadata URI for a specific token.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response (optional {uri: string-ascii}) uint)`

**Example:**
```clarity
(contract-call? .SpiritProof get-token-uri u1)
```

#### get-owner
Get the owner of a specific token.

**Parameters:**
- `token-id` (uint): Token ID to query

**Returns:** `(response (optional principal) uint)`

**Example:**
```clarity
(contract-call? .SpiritProof get-owner u1)
```

#### is-verifier
Check if a principal is an authorized verifier.

**Parameters:**
- `principal-to-check` (principal): Address to check

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .SpiritProof is-verifier 'ST2PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### get-verification-log
Retrieve verification log entry for a specific token and verifier.

**Parameters:**
- `token-id` (uint): Token ID
- `verifier` (principal): Verifier address

**Returns:** `(response (optional {timestamp: uint, verified: bool}) uint)`

**Example:**
```clarity
(contract-call? .SpiritProof get-verification-log u1 tx-sender)
```

#### get-base-uri
Get the current base URI setting.

**Returns:** `(response string-ascii uint)`

**Example:**
```clarity
(contract-call? .SpiritProof get-base-uri)
```

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet in console mode:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL

3. Test contract functions interactively

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Ensure you have testnet STX tokens in your deployer wallet

3. Deploy the contract:
```bash
clarinet deploy --network testnet
```

4. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.hiro.so/?chain=testnet)

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production settings

2. Ensure your deployment wallet has sufficient STX for deployment fees

3. Perform final security audit and testing

4. Deploy to mainnet:
```bash
clarinet deploy --network mainnet
```

5. Verify on [Stacks Explorer](https://explorer.hiro.so/)

6. Document the deployed contract address

### Post-Deployment Steps

1. Add authorized verifiers using the `add-verifier` function
2. Set the appropriate base URI for token metadata
3. Test minting functionality with a test batch
4. Verify all access controls are working correctly
5. Monitor initial transactions for any issues

## Security Considerations

### Access Control

- **Contract Owner**: The deploying address has permanent owner privileges and cannot be changed
- **Authorized Verifiers**: Only the contract owner can add or remove authorized verifiers
- **Token Owners**: Only token owners can transfer, update (if unsealed), seal, or burn their tokens

### Best Practices

1. **Verification Hashes**: Always generate and store cryptographic hashes of batch data off-chain for verification
2. **Seal Important Batches**: Use the seal function to lock critical batch metadata permanently
3. **Authorized Verifiers**: Carefully vet all principals before granting verifier authorization
4. **Metadata Storage**: Store detailed metadata on IPFS or decentralized storage, referencing via token URI
5. **Volume Updates**: Only update volumes when unsealed and track changes in off-chain systems

### Known Limitations

- Alcohol content is stored as uint (percentage * 100), limiting precision to two decimal places
- Batch sealing is irreversible - sealed batches cannot be unsealed
- Contract owner is immutable and set at deployment
- Token URIs are stored separately from batch data, requiring two map lookups for complete information

### Audit Recommendations

Before production deployment, consider:
- Professional smart contract security audit
- Comprehensive test coverage (unit and integration tests)
- Gas cost optimization analysis
- Verification of SIP-009 compliance
- Testing of all access control mechanisms

## Use Cases

### Beverage Producers
- Mint NFTs for production batches
- Track batch authenticity on-chain
- Provide verifiable proof of origin to customers
- Update batch volumes as inventory is sold

### Distributors and Retailers
- Verify authenticity of beverage batches
- Track custody chain through NFT ownership
- Ensure compliance with age verification requirements
- Access immutable production information

### Regulatory Bodies
- Authorized as verifiers to validate batches
- Access verification logs for compliance audits
- Track alcoholic beverage production on-chain
- Monitor age verification compliance

### Consumers
- Verify authenticity of purchased beverages
- Access detailed batch information
- Confirm production date and alcohol content
- Trace the complete history of their product

## Project Structure

```
SpiritProof/
├── README.md
├── .gitignore
└── SpiritProof_contract/
    ├── Clarinet.toml              # Clarinet project configuration
    ├── package.json               # Node.js dependencies and scripts
    ├── tsconfig.json              # TypeScript configuration
    ├── contracts/
    │   └── SpiritProof.clar       # Main smart contract
    ├── settings/
    │   ├── Devnet.toml           # Local development settings
    │   ├── Testnet.toml          # Testnet deployment settings
    │   └── Mainnet.toml          # Mainnet deployment settings
    └── .vscode/
        ├── settings.json         # VS Code settings
        └── tasks.json            # VS Code tasks
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for your changes
4. Ensure all tests pass (`npm test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or feature requests, please open an issue in the GitHub repository.

## Acknowledgments

- Built on the [Stacks](https://www.stacks.co/) blockchain
- Developed using [Clarinet](https://github.com/hirosystems/clarinet)
- Compliant with [SIP-009 NFT Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-009/sip-009-nft-standard.md)
