# timeSeal

A Clarity smart contract for creating immutable on-chain document hash registry with chronological timestamp proof on the Stacks blockchain.

## Overview

timeSeal creates an immutable on-chain hash of a document, serving as a cryptographic proof of existence and validating its chronological timestamp without revealing the document's content. This enables trustless verification of document existence and timestamp without exposing sensitive information.

## Features

- **Immutable Document Sealing**: Register SHA-256 hashes of documents permanently on-chain
- **Chronological Proof**: Each seal records the exact block height and timestamp
- **Privacy-Preserving**: Only document hashes are stored, content remains confidential
- **Ownership Tracking**: Each seal is associated with the creator's principal
- **Metadata Support**: Optional metadata (up to 256 characters) can be attached to seals
- **Verification**: Read-only functions to verify and query sealed documents
- **Duplicate Prevention**: Prevents re-sealing of already registered document hashes
- **Owner Statistics**: Track the number of seals created by each owner

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Hash Algorithm**: SHA-256 (32-byte buffer)
- **Metadata Limit**: 256 UTF-8 characters (optional)

### Contract Architecture

The contract uses two primary data structures:

1. **document-seals**: Maps document hashes to seal data containing:
   - `owner`: Principal who created the seal
   - `block-height`: Block height when sealed
   - `timestamp`: Timestamp of sealing (burn block height)
   - `metadata`: Optional descriptive metadata

2. **owner-seal-count**: Tracks the total number of seals per owner

### Error Codes

- `ERR_ALREADY_SEALED (u100)`: Document hash is already sealed
- `ERR_NOT_FOUND (u101)`: Document hash not found in registry
- `ERR_UNAUTHORIZED (u102)`: Unauthorized operation

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd timeSeal
```

2. Navigate to the contract directory:
```bash
cd timeSeal_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet test
```

## Usage Examples

### Sealing a Document

#### Basic Seal (No Metadata)
```clarity
;; Seal a document using its SHA-256 hash
(contract-call? .timeSeal seal-document-simple 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
;; Returns: (ok true)
```

#### Seal with Metadata
```clarity
;; Seal a document with optional metadata
(contract-call? .timeSeal seal-document
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  (some u"Q2 2024 Financial Report"))
;; Returns: (ok true)
```

### Verifying a Seal

```clarity
;; Verify if a document has been sealed
(contract-call? .timeSeal is-sealed 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
;; Returns: true or false

;; Get complete seal data
(contract-call? .timeSeal verify-seal 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
;; Returns: (ok {owner: principal, block-height: uint, timestamp: uint, metadata: optional})
```

### Querying Seal Information

```clarity
;; Get the owner of a sealed document
(contract-call? .timeSeal get-seal-owner <document-hash>)

;; Get the timestamp when document was sealed
(contract-call? .timeSeal get-seal-timestamp <document-hash>)

;; Get the block height when document was sealed
(contract-call? .timeSeal get-seal-block-height <document-hash>)

;; Get metadata for a sealed document
(contract-call? .timeSeal get-seal-metadata <document-hash>)

;; Get total seals created by an owner
(contract-call? .timeSeal get-owner-seal-count <principal>)
```

### JavaScript/TypeScript Integration

```typescript
import { makeContractCall, broadcastTransaction } from '@stacks/transactions';

// Seal a document
const txOptions = {
  contractAddress: 'SP2...',
  contractName: 'timeSeal',
  functionName: 'seal-document-simple',
  functionArgs: [bufferCV(documentHash)],
  network: new StacksMainnet(),
  senderKey: privateKey,
};

const transaction = await makeContractCall(txOptions);
const broadcastResponse = await broadcastTransaction(transaction, network);
```

## Contract Functions Documentation

### Public Functions

#### `seal-document`
Seals a document hash on-chain with optional metadata.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash of the document
- `metadata` (optional string-utf8 256): Optional descriptive metadata

**Returns:** `(ok true)` on success, `ERR_ALREADY_SEALED` if already sealed

**Access:** Public

---

#### `seal-document-simple`
Convenience function to seal a document without metadata.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash of the document

**Returns:** `(ok true)` on success, `ERR_ALREADY_SEALED` if already sealed

**Access:** Public

---

### Read-Only Functions

#### `verify-seal`
Retrieves complete seal data for a document hash.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash to verify

**Returns:** `(ok seal-data)` if found, `ERR_NOT_FOUND` otherwise

---

#### `get-seal-owner`
Gets the owner principal of a sealed document.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash to query

**Returns:** `(ok principal)` if found, `ERR_NOT_FOUND` otherwise

---

#### `get-seal-timestamp`
Gets the timestamp when a document was sealed.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash to query

**Returns:** `(ok uint)` if found, `ERR_NOT_FOUND` otherwise

---

#### `get-seal-block-height`
Gets the block height when a document was sealed.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash to query

**Returns:** `(ok uint)` if found, `ERR_NOT_FOUND` otherwise

---

#### `get-seal-metadata`
Gets the metadata for a sealed document.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash to query

**Returns:** `(ok optional)` if found, `ERR_NOT_FOUND` otherwise

---

#### `is-sealed`
Checks if a document hash has been sealed.

**Parameters:**
- `document-hash` (buff 32): SHA-256 hash to check

**Returns:** `true` if sealed, `false` otherwise

---

#### `get-owner-seal-count`
Gets the total number of seals created by an owner.

**Parameters:**
- `owner` (principal): Principal to query

**Returns:** `uint` count of seals

---

## Deployment Guide

### Devnet Deployment

1. Start local devnet:
```bash
clarinet integrate
```

2. Deploy contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet contract:check --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Verification

After deployment, verify the contract by:
1. Sealing a test document hash
2. Verifying the seal using `verify-seal`
3. Checking ownership and timestamp data
4. Testing error conditions (duplicate sealing)

## Security Notes

### Best Practices

1. **Hash Generation**: Always generate SHA-256 hashes client-side before submitting to the contract. Never send raw document data on-chain.

2. **Immutability**: Once a document hash is sealed, it cannot be modified or deleted. Verify hashes carefully before sealing.

3. **Duplicate Prevention**: The contract prevents duplicate sealing. Ensure your application handles `ERR_ALREADY_SEALED` errors gracefully.

4. **Metadata Privacy**: While metadata is optional, remember it is publicly visible on-chain. Do not include sensitive information in metadata.

5. **Timestamp Accuracy**: Timestamps are based on burn block height, which provides reliable chronological ordering but may have slight variations in real-world time.

### Security Considerations

- **No Administrative Functions**: The contract has no owner or admin privileges, ensuring full decentralization
- **No Token Transfers**: The contract does not handle any token transfers, minimizing financial risk
- **Read-Only Queries**: All verification functions are read-only and gas-free
- **Deterministic Behavior**: The contract's behavior is fully deterministic and auditable

### Audit Status

This contract has not undergone a formal security audit. Users should conduct their own security review or hire professional auditors before using in production environments with high-value use cases.

### Known Limitations

1. **No Seal Revocation**: Seals are permanent and cannot be revoked or modified
2. **No Batch Operations**: Multiple documents must be sealed in separate transactions
3. **No Transfer of Ownership**: Seal ownership cannot be transferred after creation
4. **Storage Costs**: Each seal consumes blockchain storage; consider costs for high-volume use cases

## Use Cases

- **Legal Document Timestamping**: Prove document existence at a specific time
- **Intellectual Property Protection**: Establish creation timestamp for creative works
- **Supply Chain Verification**: Record and verify document authenticity in logistics
- **Academic Records**: Timestamp research papers, theses, or certifications
- **Compliance & Audit Trails**: Create immutable records for regulatory compliance
- **Digital Notarization**: Provide cryptographic proof of document existence

## Development

### Running Tests

```bash
cd timeSeal_contract
clarinet test
```

### Local Console

```bash
clarinet console
```

### Code Quality Checks

The contract includes strict checking configurations:
- Type checking enabled
- Clarity version 3 compliance
- Latest epoch standards

## License

Specify your license here (e.g., MIT, Apache 2.0, GPL)

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Review existing documentation
- Check Clarity language documentation: https://docs.stacks.co/clarity

## Version History

- **v1.0.0** - Initial release
  - Document sealing functionality
  - Verification and query functions
  - Owner statistics tracking
  - Optional metadata support

---

Built with Clarity on Stacks blockchain.