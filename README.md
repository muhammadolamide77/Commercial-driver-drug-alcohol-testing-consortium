# Commercial Driver Drug & Alcohol Testing Consortium

A blockchain-based transportation compliance platform that coordinates random drug and alcohol testing for commercial drivers, manages testing pools, schedules collections, reports results to employers, and ensures Department of Transportation (DOT) compliance.

## Overview

This platform provides a decentralized, transparent, and immutable system for managing drug and alcohol testing consortiums. It enables third-party administrators (TPAs), employers, testing facilities, and medical review officers (MROs) to coordinate testing activities while maintaining compliance with DOT regulations including 49 CFR Part 40 and FMCSA regulations.

## Core Features

### 1. Driver Pool Management
- Register commercial drivers with CDL information
- Track driver employment status and testing pool membership
- Maintain comprehensive driver profiles with DOT numbers
- Support multiple employer associations per driver
- Monitor active/inactive status for testing eligibility

### 2. Random Testing Coordination
- Generate truly random selections using blockchain entropy
- Calculate annual testing rates (50% drug, 10% alcohol minimum)
- Schedule testing events with collection facility assignments
- Track selection history to ensure fairness
- Support immediate testing requirements post-selection

### 3. Collection Scheduling
- Assign drivers to certified collection facilities
- Track collection appointments and completion status
- Record specimen collection dates and collector information
- Maintain chain of custody documentation
- Support split specimen procedures

### 4. Results Reporting
- Record test results from certified laboratories
- Document positive, negative, dilute, and refused tests
- Track Medical Review Officer (MRO) verification
- Report positive results and policy violations to employers
- Maintain confidential result records with authorized access

### 5. DOT Compliance Management
- Ensure minimum annual testing rates are met
- Track pre-employment, random, post-accident, reasonable suspicion tests
- Monitor return-to-duty and follow-up testing requirements
- Generate compliance reports for FMCSA audits
- Maintain three-year testing records

### 6. Employer Integration
- Register employers with DOT numbers and testing authority
- Configure company-specific testing policies
- Receive real-time notifications of positive tests
- Access driver testing history and compliance status
- Manage driver additions and removals from pools

## Smart Contract Architecture

### Drug Testing Consortium Manager Contract

**Data Structures:**
- `drivers`: Map of driver profiles with CDL, DOT numbers, and status
- `employers`: Registry of participating employers
- `testing-pools`: Active driver pools for random selection
- `test-selections`: Random selection records and history
- `collection-events`: Scheduled collection appointments
- `test-results`: Laboratory results and MRO verifications
- `compliance-reports`: Annual testing rate tracking

**Key Functions:**
- `register-driver`: Add new driver to consortium
- `add-to-testing-pool`: Include driver in random selection pool
- `generate-random-selection`: Create random test selections
- `schedule-collection`: Assign collection facility and time
- `record-collection`: Document specimen collection
- `submit-test-result`: Lab submits result to consortium
- `mro-verify-result`: MRO confirms positive/negative result
- `notify-employer`: Alert employer of testing outcome
- `generate-compliance-report`: Calculate annual testing rates
- `remove-driver`: Take driver out of active testing

**Access Control:**
- Consortium administrators manage pools and selections
- Employers can register and view their drivers
- Collection facilities record collections
- Laboratories submit results
- MROs verify and report findings
- Drivers can view their own records

## Technical Implementation

### Blockchain Benefits
- **Immutable Records**: Permanent testing history that cannot be altered
- **Transparent Selection**: Verifiable random selection process
- **Secure Access**: Role-based permissions for sensitive data
- **Audit Trail**: Complete documentation for DOT compliance
- **Decentralized Trust**: No single point of control or failure

### Clarity Smart Contract Features
- Principal-based authentication for all participants
- Uint tracking for test counts and compliance rates
- String-utf8 for driver names, CDL numbers, and facilities
- Bool flags for test results and compliance status
- Map structures for efficient data retrieval
- Event emissions for real-time notifications

## Use Cases

### Third-Party Administrator (TPA)
1. Register multiple employer clients
2. Manage combined driver testing pools
3. Generate quarterly random selections
4. Coordinate with collection facilities
5. Report results to employers and maintain records

### Motor Carrier Employer
1. Enroll drivers in consortium testing pool
2. Receive immediate notification of positive tests
3. Access driver testing history for compliance
4. Remove terminated drivers from pool
5. Prepare for DOT audits with blockchain records

### Collection Facility
1. Receive scheduled collection appointments
2. Record specimen collections with donor signatures
3. Maintain chain of custody documentation
4. Ship specimens to certified laboratories
5. Update consortium with collection completion

### Medical Review Officer (MRO)
1. Review laboratory positive results
2. Contact drivers for medical explanations
3. Verify results as positive or negative
4. Report verified results to employers
5. Document SAP referrals for policy violations

### Commercial Driver
1. View personal testing history
2. Verify random selection notifications
3. Confirm collection appointments
4. Access MRO contact information
5. Track return-to-duty testing requirements

## Compliance & Regulations

### DOT Regulations
- **49 CFR Part 40**: Drug and alcohol testing procedures
- **49 CFR Part 382**: FMCSA drug and alcohol rules
- **49 CFR Part 391**: Driver qualifications

### Testing Requirements
- **Pre-employment**: Before first safety-sensitive duty
- **Random**: 50% drug rate, 10% alcohol rate annually
- **Post-accident**: After qualifying accidents
- **Reasonable suspicion**: Based on trained supervisor observations
- **Return-to-duty**: Before resuming safety-sensitive functions
- **Follow-up**: Minimum 6 tests in 12 months post-violation

### Record Retention
- Positive test results: 5 years
- Negative test results: 1 year
- Alcohol results 0.02-0.039: 5 years
- Refusals to test: 5 years
- SAP reports: 5 years

## Getting Started

### Prerequisites
```bash
# Install Clarinet
curl -L https://github.com/hirosystems/clarinet/releases/download/v2.0.0/clarinet-macos.tar.gz -o clarinet.tar.gz
tar -xzf clarinet.tar.gz
sudo mv clarinet /usr/local/bin/

# Verify installation
clarinet --version
```

### Installation
```bash
# Clone the repository
git clone https://github.com/muhammadolamide77/Commercial-driver-drug-alcohol-testing-consortium.git

# Navigate to project
cd Commercial-driver-drug-alcohol-testing-consortium

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Deployment
```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Testing

```bash
# Run all tests
npm test

# Run specific test file
clarinet test tests/drug-testing-consortium-manager_test.ts

# Run with coverage
npm run test:coverage
```

## Project Structure

```
Commercial-driver-drug-alcohol-testing-consortium/
├── contracts/
│   └── drug-testing-consortium-manager.clar
├── tests/
│   └── drug-testing-consortium-manager_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Security Considerations

- All testing results are encrypted and access-controlled
- Only authorized principals can view sensitive data
- MRO verification required before employer notification
- Chain of custody maintained throughout process
- Audit logs track all data access and modifications

## Future Enhancements

- Integration with FMCSA Drug & Alcohol Clearinghouse
- Mobile app for drivers and collection sites
- Automated billing and invoicing for testing services
- Advanced analytics for testing trends and patterns
- Multi-signature requirements for critical operations

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on GitHub or contact the development team.

## Acknowledgments

- Department of Transportation for regulatory guidance
- FMCSA for commercial driver safety standards
- SAMHSA for laboratory certification requirements
- Industry stakeholders for consortium best practices

---

**Disclaimer**: This platform is designed to assist with DOT compliance but does not replace professional legal advice or official DOT guidance. Users are responsible for ensuring their testing programs meet all applicable regulations.
