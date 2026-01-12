A blockchain-based registry for managing pet ownership and vaccination records with permanent, immutable storage on the Stacks blockchain.

## Overview

This smart contract provides a decentralized solution for recording pet ownership and maintaining complete vaccination histories. Each registered animal receives a unique identifier, and all medical records are stored permanently on-chain, creating an auditable trail that cannot be altered or lost.

## Core Features

### Pet Registration
- Register animals with unique identifiers
- Record owner information, species, breed, and birth date
- Issue tokenized ownership credentials
- Transfer ownership between addresses

### Vaccination Management
- Log vaccination events with vaccine type, date, and veterinarian details
- Maintain complete immunization history per animal
- Track booster shot schedules
- Query vaccination status for specific diseases

### Ownership Verification
- Prove ownership through blockchain credentials
- View complete ownership history and transfers
- Support for multiple pets per owner
- Lookup pets by owner or unique ID

### Medical Records
- Store veterinary clinic information
- Record batch numbers and expiration dates for vaccines
- Track next due dates for boosters
- Maintain chronological vaccination timeline

## Technical Architecture

### Data Structures

**Pet Records**: Store animal identification, species, breed, birth date, current owner, and registration timestamp

**Vaccination Logs**: Capture vaccine type, administration date, veterinarian license number, clinic details, and batch information

**Ownership History**: Track all ownership transfers with timestamps

**Statistics**: Monitor total registered animals and vaccination events

### Access Control

- Only current owners can transfer pets or authorize vaccination records
- Veterinary clinics can add vaccination entries with proper authorization
- Public read access for verification purposes
- Contract deployer maintains administrative functions

## Use Cases

- **Pet Adoption**: Transfer ownership records when animals are adopted
- **Veterinary Visits**: Log vaccinations during routine checkups
- **Travel Requirements**: Prove vaccination status for interstate or international travel
- **Breeding Programs**: Verify pedigree and health records
- **Insurance Claims**: Provide immutable medical history documentation
- **Lost Pet Recovery**: Verify true ownership when animals are found

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment

### Installation

```bash
clarinet check
clarinet test
```

### Registration Example

1. Register a new pet with owner details
2. Record initial vaccinations
3. Update records as boosters are administered
4. Transfer ownership if pet is rehomed

## Data Privacy

While blockchain records are public, the system stores only essential medical information. Personal owner details beyond wallet addresses are not recorded on-chain.

## Future Enhancements

- Integration with veterinary clinic management systems
- Automated reminders for upcoming vaccination due dates
- Support for other medical procedures beyond vaccinations
- Multi-signature authorization for high-value animal transfers
- NFT-based ownership certificates with metadata

## License

This project is open source and available for use in animal welfare applications.
