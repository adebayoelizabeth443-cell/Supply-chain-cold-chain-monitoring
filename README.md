# Supply Chain Cold Chain Monitoring

A blockchain-based solution for monitoring temperature-sensitive goods across the supply chain, ensuring compliance and reducing waste in the pharmaceutical and food industries.

## Overview

The cold chain market represents a $300 billion industry where temperature control is critical. Spoilage prevention can save organizations 15-25% in waste costs. This smart contract system provides immutable temperature tracking, automated compliance validation, and insurance claim automation for spoiled goods.

## Real-Life Application

Pharmaceutical distributors tracking vaccine shipments across 500 facilities ensuring temperature compliance and reducing waste by 18%. The system records IoT sensor data, validates temperature compliance in real-time, triggers alerts for violations, and automates insurance claims for spoiled goods.

## Features

- **IoT Integration**: Records temperature sensor data from shipping containers and storage facilities
- **Compliance Validation**: Automatically validates temperature readings against predefined thresholds
- **Alert System**: Triggers immediate notifications when temperature violations occur
- **Insurance Automation**: Streamlines insurance claim processing for spoiled inventory
- **Immutable Audit Trail**: Blockchain-based record keeping for regulatory compliance
- **Multi-facility Support**: Tracks goods across multiple locations in the supply chain

## Smart Contracts

### cold-chain-monitor

The core contract that handles:
- Recording IoT sensor data with timestamps and location information
- Validating temperature compliance against predefined ranges
- Managing shipment lifecycle from origin to destination
- Triggering automated alerts for temperature violations
- Processing insurance claims when goods are compromised
- Maintaining facility and carrier certifications

## Use Cases

1. **Pharmaceutical Distribution**: Track vaccines, biologics, and temperature-sensitive medications
2. **Food Supply Chain**: Monitor fresh produce, frozen foods, and perishables
3. **Chemical Transport**: Ensure safe temperature ranges for reactive chemicals
4. **Medical Samples**: Track blood, tissue samples, and diagnostic specimens

## Benefits

- **Reduced Waste**: Early detection of temperature violations prevents larger losses
- **Regulatory Compliance**: Automated documentation for FDA, USDA, and other agencies
- **Insurance Efficiency**: Streamlined claims process with verifiable data
- **Supply Chain Visibility**: Real-time monitoring across all facilities
- **Quality Assurance**: Maintains product integrity throughout distribution

## Technical Stack

- **Blockchain**: Stacks blockchain for immutable record keeping
- **Smart Contracts**: Clarity language for secure, decidable contracts
- **IoT Integration**: Compatible with standard temperature sensor protocols
- **Development**: Clarinet for testing and deployment

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/adebayoelizabeth443-cell/Supply-chain-cold-chain-monitoring.git

# Navigate to project directory
cd Supply-chain-cold-chain-monitoring

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Development

```bash
# Create a new contract
clarinet contract new contract-name

# Run tests
npm test

# Deploy to testnet
clarinet deploy --testnet
```

## Project Structure

```
Supply-chain-cold-chain-monitoring/
├── contracts/           # Clarity smart contracts
├── tests/              # Contract test files
├── settings/           # Network configuration
├── Clarinet.toml       # Project configuration
└── README.md           # Project documentation
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests to ensure everything works
5. Submit a pull request

## License

This project is open source and available under the MIT License.

## Contact

For questions, issues, or collaboration opportunities, please open an issue on GitHub.

## Acknowledgments

Built for pharmaceutical distributors, food supply chains, and logistics providers committed to maintaining product quality and reducing waste through technology innovation.
