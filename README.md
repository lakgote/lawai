
## 🎯 Overview

LawAI is an AI-driven legal document validation platform built on Clarity smart contracts. It provides secure, transparent, and efficient validation of legal documents with built-in compliance checking, validator certification, and comprehensive audit trails.

## ✨ Features

### Core Functionality
- **Document Registration**: Secure registration of legal documents with hash verification
- **AI-Driven Validation**: Comprehensive compliance checking with AI confidence scoring
- **Validator Certification**: Multi-level certification system for legal validators
- **Compliance Scoring**: Automated scoring based on compliance checks and issues found
- **Document Templates**: Predefined templates for different document types
- **Fee Management**: Flexible fee structure with rush processing options

### Security & Compliance
- **Owner-Only Admin Functions**: Restricted administrative controls
- **Validator Authorization**: Only certified validators can perform validations
- **Document Expiry**: Built-in expiry date checking
- **Status Management**: Comprehensive document status tracking
- **Audit Trail**: Complete validation history with timestamps

### Advanced Features
- **Jurisdiction Support**: Multi-jurisdiction document processing
- **Risk Assessment**: AI-powered risk level evaluation
- **Batch Operations**: Efficient processing of multiple documents
- **Template Management**: Dynamic compliance rule templates
- **Contract Pause**: Emergency pause functionality

## 🏗️ Architecture

### Data Structures

#### Documents Map
```clarity
documents: {
  document-id: uint
} → {
  owner: principal,
  document-hash: string-ascii(64),
  document-type: string-ascii(50),
  status: string-ascii(20),
  created-at: uint,
  validated-at: optional(uint),
  validator: optional(principal),
  compliance-score: optional(uint),
  expiry-date: optional(uint),
  jurisdiction: string-ascii(30),
  version: uint
}
```

#### Certified Validators
```clarity
certified-validators: {
  validator: principal
} → {
  certification-level: uint,
  specializations: list(10, string-ascii(30)),
  certified-at: uint,
  total-validations: uint,
  success-rate: uint,
  active: bool
}
```

#### Validation Results
```clarity
validation-results: {
  document-id: uint,
  validation-id: uint
} → {
  validator: principal,
  compliance-checks: list(20, string-ascii(100)),
  issues-found: list(10, string-ascii(200)),
  recommendations: list(10, string-ascii(200)),
  risk-level: string-ascii(20),
  validation-timestamp: uint,
  ai-confidence: uint
}
```

## 🚀 Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet/installation)
- Node.js (for testing)
- Stacks Wallet

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd lawai
```

2. Install dependencies:
```bash
npm install
```

3. Run contract checks:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

### Deployment

1. Configure your deployment settings in `settings/Devnet.toml`
2. Deploy to devnet:
```bash
clarinet deployments apply -p Devnet
```

## 📋 Usage Examples

### Register a Document
```clarity
(contract-call? .legal-validator register-document 
  "a1b2c3d4e5f6789012345678901234567890123456789012345678901234" 
  "contract" 
  "US" 
  (some u1000000))
```

### Certify a Validator
```clarity
(contract-call? .legal-validator certify-validator 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u3 
  (list "contracts" "corporate-law" "compliance"))
```

### Validate a Document
```clarity
(contract-call? .legal-validator validate-document 
  u1 
  (list "signature-check" "format-validation" "content-analysis")
  (list "missing-clause-5.2")
  (list "add-indemnification-clause")
  "medium" 
  u85)
```

## 🔧 API Reference

### Read-Only Functions

- `get-document(document-id)` - Retrieve document information
- `get-validator-info(validator)` - Get validator certification details
- `get-validation-result(document-id, validation-id)` - Fetch validation results
- `get-document-template(template-type)` - Get document template
- `calculate-validation-fee(document-type, rush)` - Calculate validation fees
- `get-document-count()` - Get total document count
- `get-validation-count()` - Get total validation count

### Public Functions

- `register-document()` - Register a new document
- `certify-validator()` - Certify a legal validator
- `validate-document()` - Perform document validation
- `add-document-template()` - Add compliance template
- `set-validation-fee()` - Set validation fees
- `update-document-status()` - Update document status
- `deactivate-validator()` - Deactivate a validator

### Admin Functions

- `set-min-compliance-score()` - Set minimum compliance threshold
- `pause-contract()` - Pause/unpause contract operations

## 🔒 Security Considerations

- **Owner Authorization**: Critical functions require contract owner authorization
- **Validator Certification**: Only certified validators can perform validations
- **Hash Validation**: Document hashes are validated for integrity
- **Expiry Checking**: Documents with expired dates cannot be validated
- **Status Validation**: Documents can only be validated once
- **AI Confidence**: Minimum AI confidence threshold required

## 🧪 Testing

Run the test suite:
```bash
npm test
```

Test individual contracts:
```bash
clarinet test --coverage
```

## 📊 Compliance Features

### Document Types Supported
- Contracts
- Agreements
- Legal Opinions
- Compliance Reports
- Corporate Documents
- Regulatory Filings

### Validation Checks
- Format validation
- Signature verification
- Content analysis
- Compliance rule checking
- Jurisdiction-specific requirements
- Template matching

### Risk Levels
- `low` - Minimal compliance issues
- `medium` - Some issues requiring attention
- `high` - Significant compliance concerns
- `critical` - Major compliance violations

## 🌐 Jurisdiction Support

LawAI supports multi-jurisdiction document validation with jurisdiction-specific templates and compliance rules:

- United States (US)
- European Union (EU)
- United Kingdom (UK)
- Canada (CA)
- Australia (AU)
- Custom jurisdictions

## 📈 Roadmap

### Phase 1 (Current)
- ✅ Core document validation
- ✅ Validator certification system
- ✅ Basic compliance scoring
- ✅ Document templates

### Phase 2 (Planned)
- 🔄 Advanced AI integration
- 🔄 Multi-language support
- 🔄 Integration APIs
- 🔄 Mobile application

### Phase 3 (Future)
- ⏳ Cross-chain compatibility
- ⏳ Enterprise features
- ⏳ Advanced analytics
- ⏳ Regulatory partnerships

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support, email support@lawai.dev or create an issue in the repository.

## 🙏 Acknowledgments

- Stacks Blockchain team for the robust infrastructure
- Clarity language developers for the secure smart contract platform
- Legal technology community for inspiration and feedback

---

**Built with ❤️ on Stacks Blockchain using Clarity**