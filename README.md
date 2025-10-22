# Blockchain-Based Academic Resource Marketplace

A decentralized marketplace for universities to share and license academic materials and datasets, built on the Stacks blockchain using Clarity smart contracts.

## Overview

The Blockchain-Based Academic Resource Marketplace provides a transparent, decentralized platform for educational institutions to tokenize, share, and monetize their academic resources. The system enables secure resource registration, automated licensing, and fair royalty distribution through smart contracts.

## Features

### Resource Registry
- **Resource Tokenization**: Convert research papers and course materials into blockchain assets
- **Metadata Management**: Store comprehensive resource information on-chain
- **Access Control**: Granular permissions for resource creators and institutions
- **Provenance Tracking**: Complete history of resource ownership and modifications
- **Category Management**: Organize resources by type, subject, and institution

### License Contract
- **Automated Licensing**: Smart contract-based license agreements
- **Flexible License Types**: Support for various licensing models (view, download, redistribute, commercial)
- **Royalty Distribution**: Automatic and transparent payment to rights holders
- **License Verification**: On-chain verification of access rights
- **Revenue Tracking**: Complete audit trail of all transactions

## Architecture

The system consists of two main smart contracts:

1. **Resource Registry Contract** (`resource-registry.clar`)
   - Manages resource registration and tokenization
   - Tracks resource metadata and ownership
   - Handles resource updates and versioning
   - Maintains resource catalogs and categories

2. **License Contract** (`license-contract.clar`)
   - Processes license purchases and grants
   - Manages royalty calculations and distributions
   - Tracks license validity and usage
   - Enforces access rights and permissions

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Network**: Stacks mainnet/testnet

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testing

### Installation

1. Clone the repository:
```bash
git clone https://github.com/Nnennaanya/blockchain-based-academic-resource-marketplace.git
cd blockchain-based-academic-resource-marketplace
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

## Smart Contracts

### Resource Registry Contract

Manages the registration and tokenization of academic resources.

**Key Functions:**
- `register-resource`: Register new academic materials
- `update-resource`: Update resource metadata
- `transfer-ownership`: Transfer resource ownership
- `get-resource-info`: Retrieve resource details

### License Contract

Handles license purchasing and royalty distribution.

**Key Functions:**
- `purchase-license`: Buy access to resources
- `grant-license`: Grant license access
- `distribute-royalty`: Process royalty payments
- `verify-license`: Check license validity

## Use Cases

1. **Research Sharing**: Universities can share research papers with controlled access
2. **Course Materials**: Monetize educational content while maintaining quality control
3. **Dataset Licensing**: Share valuable research datasets with usage tracking
4. **Collaborative Research**: Enable cross-institutional research collaboration
5. **Revenue Generation**: Create sustainable funding streams for academic institutions

## Benefits

- **Transparency**: All transactions and royalties are publicly verifiable
- **Fairness**: Automated royalty distribution ensures fair compensation
- **Efficiency**: Reduced administrative overhead for licensing
- **Trust**: Immutable records of ownership and licensing
- **Accessibility**: Global marketplace for academic resources
- **Innovation**: Enable new models for knowledge sharing

## Development

### Contract Development

Create new contracts:
```bash
clarinet contract new <contract-name>
```

Check contracts:
```bash
clarinet check
```

### Testing

Run all tests:
```bash
clarinet test
```

## Deployment

Deploy to testnet:
```bash
clarinet deploy --testnet
```

Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## License Types

The marketplace supports various license types:

- **View Only**: Read-only access to resources
- **Download**: Ability to download resources
- **Redistribute**: Permission to share with others
- **Commercial Use**: Rights for commercial applications
- **Derivative Works**: Permission to create modified versions

## Royalty Models

Flexible royalty distribution:

- **Creator Royalties**: Direct payments to content creators
- **Institutional Shares**: Revenue sharing with universities
- **Multi-party Splits**: Support for collaborative works
- **Time-based Licenses**: Subscription and rental models

## Security Considerations

- All contracts implement access control mechanisms
- Proper validation of inputs and state transitions
- Protection against common smart contract vulnerabilities
- Regular security audits recommended before mainnet deployment

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and ensure they pass
5. Submit a pull request

## API Reference

### Resource Registry

```clarity
(register-resource (title (string-ascii 200)) (category (string-ascii 50)) (price uint))
(update-resource (resource-id uint) (title (string-ascii 200)))
(get-resource-info (resource-id uint))
```

### License Contract

```clarity
(purchase-license (resource-id uint) (license-type (string-ascii 50)))
(verify-license (licensee principal) (resource-id uint))
(distribute-royalty (resource-id uint))
```

## Roadmap

- [ ] NFT-based resource certificates
- [ ] Advanced search and discovery features
- [ ] Integration with institutional repositories
- [ ] Multi-chain support
- [ ] Mobile application
- [ ] Analytics dashboard for creators
- [ ] Peer review integration
- [ ] Citation tracking

## Support

For questions or support, please open an issue on GitHub.

## Acknowledgments

Built for educational institutions worldwide to facilitate knowledge sharing and innovation.

## License

MIT License - see LICENSE file for details

---

Built with ❤️ using Clarity and Stacks
