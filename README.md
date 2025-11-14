
## Overview

MoveNet is a decentralized registry system built on the Stacks blockchain using Clarity smart contracts. It provides an immutable, transparent platform for documenting displacement events caused by climate change and environmental disasters. The system enables humanitarian organizations, governments, and individuals to create verifiable records of forced migration events while preserving the dignity and privacy of displaced populations.

## Purpose

Climate-induced displacement is accelerating globally, affecting millions of people who lose access to documentation, identity verification, and humanitarian aid. MoveNet addresses this crisis by:

- Creating permanent, tamper-proof records of displacement events
- Providing verifiable documentation for refugees and displaced persons
- Enabling coordination between humanitarian organizations
- Building a transparent system for tracking climate migration patterns
- Facilitating resource allocation and emergency response

## Core Features

### Displacement Event Registration
Organizations can register climate-related displacement events including details about the cause, location, date, and affected population size. Each event receives a unique identifier and timestamp.

### Refugee Profile Management
Individuals can create secure profiles containing essential information without exposing sensitive personal data. Profiles are linked to displacement events and can be verified by authorized organizations.

### Verification System
Trusted organizations can verify displacement events and refugee profiles, creating a chain of trust that helps prevent fraud while maintaining data integrity.

### Query and Analytics
The system supports comprehensive querying of displacement events by region, cause, date range, and verification status, enabling research and humanitarian planning.

### Organization Management
Verified humanitarian organizations and governmental bodies can be registered as trusted entities with different authorization levels for verification and data management.

## Technical Architecture

### Smart Contract Components

- **Event Registry**: Manages displacement event records with full metadata
- **Refugee Profiles**: Stores anonymized refugee data with privacy protection
- **Verification Layer**: Handles authorization and verification workflows
- **Query Engine**: Provides data access and analytics capabilities
- **Access Control**: Manages permissions for organizations and users

### Data Privacy

MoveNet implements privacy-by-design principles:
- Personal identifiable information is hashed on-chain
- Sensitive data is stored off-chain with on-chain verification
- Access controls limit data visibility to authorized parties
- Refugees maintain control over their profile data

## Use Cases

1. **Emergency Response**: Rapid documentation during natural disasters
2. **Humanitarian Aid**: Verification for aid distribution programs
3. **Legal Documentation**: Supporting asylum and resettlement applications
4. **Research**: Climate migration pattern analysis
5. **Policy Making**: Evidence-based policy development for climate refugees

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
git clone <repository-url>
cd movenet
npm install
```

### Running Tests

```bash
clarinet check
clarinet test
```

## Contract Functions

### Public Functions

- `register-displacement-event`: Register a new climate displacement event
- `create-refugee-profile`: Create a refugee profile linked to an event
- `verify-event`: Mark an event as verified by authorized organization
- `verify-profile`: Verify a refugee profile
- `register-organization`: Add a trusted humanitarian organization
- `update-event-status`: Modify event status (active, resolved, ongoing)
- `add-event-note`: Append additional information to events
- `query-events-by-region`: Retrieve events from specific geographic areas
- `query-events-by-cause`: Filter events by displacement cause

### Read-Only Functions

- `get-event-details`: Retrieve full event information
- `get-refugee-profile`: Access refugee profile data
- `get-events-by-timeframe`: Query events within date ranges
- `check-verification-status`: Validate event or profile verification
- `get-organization-info`: Retrieve registered organization details
- `count-displaced-persons`: Calculate total affected individuals
- `get-event-history`: Track event modifications over time

## Data Structure

### Displacement Event
- Event ID (unique identifier)
- Timestamp (block height)
- Location (geographic coordinates/region)
- Cause (drought, flood, wildfire, sea-level rise, etc.)
- Affected population count
- Severity level
- Verification status
- Registered organization
- Status (active, resolved, ongoing)

### Refugee Profile
- Profile ID (unique identifier)
- Linked event ID
- Anonymous identifier hash
- Registration date
- Verification status
- Verification count
- Last update timestamp

### Organization Registry
- Organization ID
- Name
- Authorization level
- Registration date
- Verification capacity
- Active status

## Security Considerations

- Only authorized organizations can verify events
- Profile data is protected by access controls
- All modifications are logged with timestamps
- Contract owner maintains system integrity
- Rate limiting prevents spam and abuse

## Roadmap

- [ ] Multi-signature verification requirements
- [ ] Integration with off-chain identity systems
- [ ] Mobile application for field registration
- [ ] API for humanitarian organization systems
- [ ] Advanced analytics dashboard
- [ ] Cross-chain verification support

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## License

This project is built for humanitarian purposes and is open source.

## Contact

For questions, partnerships, or humanitarian organization registration inquiries, please reach out through the project repository.

---

**Note**: This system is designed to support humanitarian efforts while respecting the privacy and dignity of displaced persons. All data should be handled in accordance with international humanitarian standards and data protection regulations.
