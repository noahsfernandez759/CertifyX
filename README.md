
CertifyX is a decentralized certification platform built on the Stacks blockchain using Clarity smart contracts. It provides a transparent, tamper-proof system for issuing, verifying, and managing educational certificates and professional credentials.

## Overview

The CertifyX platform enables:
- **Certificate Issuance**: Authorized institutions can issue digital certificates
- **Credential Verification**: Anyone can verify the authenticity of certificates
- **Institution Management**: Registration and management of educational institutions
- **Student Portfolio**: Students can maintain their complete credential portfolio
- **Immutable Records**: All certificates are permanently stored on the blockchain

## Features

### Core Functionality
- ✅ Institution registration and authorization
- ✅ Certificate issuance with metadata
- ✅ Certificate verification and validation
- ✅ Student credential tracking
- ✅ Institution reputation system
- ✅ Certificate expiration management
- ✅ Bulk certificate operations

### Smart Contract Features
- **Multi-signature authorization** for critical operations
- **Role-based access control** for different user types
- **Certificate metadata storage** with IPFS hash support
- **Automatic certificate numbering** system
- **Institution scoring system** based on issued certificates
- **Certificate status management** (active, expired, revoked)

## Contract Structure

### Data Maps
- `institutions`: Registered educational institutions
- `certificates`: Individual certificate records
- `student-certificates`: Student's certificate portfolio
- `institution-stats`: Institution performance metrics

### Key Functions
- `register-institution`: Register new educational institution
- `issue-certificate`: Issue new certificate to student
- `verify-certificate`: Verify certificate authenticity
- `get-student-certificates`: Retrieve all student certificates
- `revoke-certificate`: Revoke invalid certificates
- `update-institution-status`: Manage institution authorization

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd CertifyX
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Usage Examples

#### Register an Institution
```clarity
(contract-call? .certify-x register-institution 
    "MIT" 
    "Massachusetts Institute of Technology"
    "https://mit.edu"
    "QmHashOfInstitutionVerificationDoc")
```

#### Issue a Certificate
```clarity
(contract-call? .certify-x issue-certificate
    'SP1STUDENT...
    "Computer Science Degree"
    "Bachelor of Science in Computer Science"
    "QmHashOfCertificateDoc"
    u1672531200) ;; expiration timestamp
```

## Architecture

### Certificate Structure
- **ID**: Unique certificate identifier
- **Student**: Principal address of certificate holder
- **Institution**: Issuing institution ID
- **Title**: Certificate title
- **Description**: Detailed certificate description
- **Issue Date**: Timestamp of issuance
- **Expiration**: Certificate expiration date
- **Status**: Current certificate status
- **Metadata Hash**: IPFS hash for additional data

### Institution Structure
- **ID**: Unique institution identifier
- **Name**: Institution name
- **Full Name**: Complete institution name
- **Website**: Official website URL
- **Verification Hash**: Document verification hash
- **Authorized**: Authorization status
- **Certificates Issued**: Total certificates issued
- **Registration Date**: Institution registration timestamp

## Security Features

- **Principal-based authentication**: Only authorized entities can perform actions
- **Certificate immutability**: Once issued, core certificate data cannot be changed
- **Institution verification**: Multi-step institution authorization process
- **Expiration management**: Automatic handling of certificate expiration
- **Revocation system**: Ability to revoke fraudulent certificates

## Testing

The project includes comprehensive tests covering:
- Institution registration and management
- Certificate issuance and verification
- Error handling and edge cases
- Access control and permissions
- Data integrity and validation

Run tests with:
```bash
clarinet test
```

## Development

### Project Structure
```
CertifyX/
├── contracts/
│   └── certify-x.clar          # Main smart contract
├── tests/
│   └── certify-x_test.ts       # Test suite
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/                       # Documentation
├── Clarinet.toml              # Project configuration
├── package.json               # Node.js dependencies
└── README.md                  # This file
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions and support:
- Create an issue on GitHub
- Join our Discord community
- Check the documentation wiki

---

**CertifyX** - Empowering education through blockchain technology 🎓