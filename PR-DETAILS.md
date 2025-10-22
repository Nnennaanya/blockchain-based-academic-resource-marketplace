## Academic Resource Marketplace Contracts

### Overview
This PR introduces two comprehensive smart contracts for the blockchain-based academic resource marketplace, enabling decentralized resource tokenization, automated licensing, and transparent royalty distribution for educational institutions.

### Changes Made

#### 1. Resource Registry Contract (`resource-registry.clar`)
A smart contract for registering and tokenizing academic resources with full metadata management.

**Key Features:**
- Resource registration and tokenization for research papers, course materials, and datasets
- Comprehensive metadata management (authors, DOI, publication date, keywords)
- Ownership tracking and transfer capabilities
- Collaborator management with royalty sharing
- Download tracking and analytics
- Resource activation/deactivation controls
- Curator authorization system

**Public Functions:**
- `set-owner` - One-time contract owner initialization
- `register-resource` - Register and tokenize new academic resources
- `update-resource` - Update resource title, description, and pricing
- `set-metadata` - Set detailed academic metadata (authors, DOI, version, keywords)
- `transfer-ownership` - Transfer resource ownership to another principal
- `add-collaborator` - Add collaborators with royalty share percentages
- `record-download` - Track download events
- `deactivate-resource` - Deactivate a resource from marketplace
- `add-curator` / `remove-curator` - Manage authorized curators (owner only)

**Read-Only Functions:**
- `get-resource` - Retrieve resource information
- `get-resource-ownership` - Get ownership details
- `get-resource-metadata` - Get academic metadata
- `get-creator-stats` - Get creator's resource count and revenue
- `get-collaborator` - Get collaborator role and royalty share
- `get-total-resources` - Get total registered resources
- `get-resource-counter` - Get current resource counter
- `is-curator-authorized` - Check curator authorization status

#### 2. License Contract (`license-contract.clar`)
A smart contract for managing licenses, purchases, and automated royalty distribution.

**Key Features:**
- Flexible licensing system with multiple license types
- STX-based license purchases
- Free license grants for promotional purposes
- Automated royalty calculations and distributions
- Platform fee collection (5%)
- License verification and validation
- Revenue tracking per resource
- License revocation capabilities

**Public Functions:**
- `set-owner` - One-time contract owner initialization
- `set-license-pricing` - Set pricing for resource and license type combinations
- `purchase-license` - Purchase a license with STX payment
- `grant-license` - Grant free licenses (for resource owners/admins)
- `set-royalty-recipient` - Configure royalty recipients and share percentages
- `distribute-royalty` - Distribute accumulated royalties to recipients
- `revoke-license` - Revoke an active license

**Read-Only Functions:**
- `get-license` - Retrieve license details
- `get-user-license` - Get user's license for a specific resource
- `verify-license` - Verify if user has active license
- `get-license-pricing` - Get pricing for specific license type
- `get-resource-revenue` - Get total revenue and license count
- `get-royalty-recipient` - Get recipient's share and earnings
- `get-total-licenses` - Get total licenses issued
- `get-total-royalties-paid` - Get total royalties distributed
- `get-platform-revenue` - Get platform fee collection

### Technical Implementation

**Resource Tokenization:**
- Each resource is assigned a unique ID
- Content hash verification for authenticity
- Category-based classification system
- Comprehensive metadata storage

**Licensing System:**
- Multiple license types: view-only, download, redistribute, commercial
- Optional license duration support
- One license per user per resource
- Active/inactive license states

**Royalty Distribution:**
- Configurable royalty percentages per recipient
- Automated platform fee deduction (5%)
- Direct STX transfers to recipients
- Complete earnings tracking

**Security Features:**
- Owner-based access control
- Resource ownership verification
- Input validation throughout
- Protection against double-licensing
- Safe STX transfer handling

**Data Management:**
- Efficient map-based storage architecture
- Counter-based tracking systems
- Revenue aggregation per resource
- Creator and user statistics

**Code Quality:**
- Clean, maintainable Clarity syntax
- Extensive inline documentation
- Descriptive error codes
- Passes clarinet check validation

### Testing
- All contracts pass `clarinet check` validation
- Test scaffolding files generated
- Ready for comprehensive unit testing

### Configuration
- Updated `Clarinet.toml` with both contracts
- Test files created for both contracts
- Package.json configured for testing

### Lines of Code
- `resource-registry.clar`: 335 lines
- `license-contract.clar`: 334 lines
- Total: 669 lines of production-ready Clarity code

### Use Cases

1. **Research Paper Sharing**: Universities tokenize research papers and license them globally
2. **Course Material Marketplace**: Educational content creators monetize their materials
3. **Dataset Licensing**: Research datasets made available with usage tracking
4. **Multi-author Collaboration**: Automatic royalty splits for co-authored works
5. **Institutional Licensing**: Bulk licensing for institutions

### Benefits

- **Transparency**: All transactions and royalties publicly verifiable
- **Automation**: Automated license management and royalty distribution
- **Fairness**: Guaranteed payments to content creators
- **Efficiency**: Reduced administrative overhead
- **Global Access**: Worldwide marketplace for academic resources
- **Innovation**: New revenue models for educational institutions

### Economic Model

**Platform Fee**: 5% of all license sales
**Royalty Distribution**: Configurable percentage splits among collaborators
**License Types**: Flexible pricing per license type
**Revenue Tracking**: Complete audit trail of all earnings

### Next Steps
- Implement comprehensive unit tests
- Add time-based license expiration logic
- Deploy to testnet for integration testing
- Security audit before mainnet deployment
- Frontend marketplace interface
- Analytics dashboard for creators

---

**Ready for review and testing**
