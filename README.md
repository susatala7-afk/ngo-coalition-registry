A blockchain-based registry system that allows non-governmental organizations to collaborate, share verified project data, and maintain transparent records of their initiatives and partnerships.

## Overview

The NGO Coalition Registry provides a decentralized platform where NGOs can:

- Register their organization with verified credentials
- Create and manage collaborative projects
- Share project data with partner organizations
- Track resource allocations and project milestones
- Maintain transparent audit trails of their activities
- Build coalition networks with other verified NGOs

## Core Features

### Organization Management
- NGO registration with verifiable identity
- Profile updates and status management
- Coalition membership tracking
- Reputation scoring based on project completion

### Project Collaboration
- Multi-organization project creation
- Partner invitation and approval workflow
- Resource contribution tracking
- Milestone-based progress monitoring
- Project data sharing with verified partners

### Data Verification
- Cryptographic proof of project data
- Tamper-proof audit trails
- Partner verification system
- Activity timestamps and metadata

### Coalition Building
- Partnership requests and approvals
- Shared project visibility
- Coalition-wide resource pools
- Collaborative decision making

## Contract Architecture

The system consists of a single comprehensive smart contract that handles:

- NGO registration and profile management
- Project lifecycle management
- Partnership and coalition mechanics
- Data verification and audit logging
- Resource tracking and allocation

## Data Structures

### NGO Profile
- Organization identifier
- Legal name and description
- Registration timestamp
- Active status
- Project count and reputation score
- Coalition memberships

### Project Record
- Unique project identifier
- Lead organization and partners
- Project description and goals
- Resource allocations
- Milestone tracking
- Completion status

### Coalition Links
- Partnership relationships
- Shared project access
- Collaborative permissions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet check
```

### Running Tests

```bash
clarinet test
```

## Usage Examples

### Register an NGO
```clarity
(contract-call? .ngo-coalition-registry register-ngo 
  "Save the Oceans Foundation" 
  "Marine conservation and research")
```

### Create a Project
```clarity
(contract-call? .ngo-coalition-registry create-project 
  "Coral Reef Restoration 2025" 
  "Multi-year initiative to restore coral ecosystems")
```

### Add Project Partner
```clarity
(contract-call? .ngo-coalition-registry add-project-partner 
  u1 
  'SP2PARTNER...)
```

### Record Project Milestone
```clarity
(contract-call? .ngo-coalition-registry record-milestone 
  u1 
  "Phase 1 Complete - 500 coral fragments planted")
```

## Security Considerations

- All state changes are authenticated to contract callers
- Project modifications require appropriate permissions
- Coalition partnerships require mutual consent
- Data integrity maintained through blockchain immutability

## Project Structure

```
ngo-coalition-registry/
├── contracts/
│   └── ngo-coalition-registry.clar
├── tests/
├── settings/
├── docs/
├── Clarinet.toml
├── package.json
└── README.md
```

## License

MIT License

## Contributing

This is a demonstration project for NGO collaboration infrastructure.
