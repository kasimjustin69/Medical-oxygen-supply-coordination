# Medical Oxygen Supply Coordination

A blockchain-based healthcare logistics platform managing oxygen cylinder delivery, concentrator maintenance, and patient supply monitoring.

## Overview

This smart contract system provides a decentralized solution for coordinating medical oxygen supply chains, ensuring transparent tracking of oxygen deliveries, equipment maintenance schedules, patient usage monitoring, and emergency supply management. The platform guarantees uninterrupted access to life-saving oxygen supplies through immutable record-keeping and automated coordination protocols.

## Features

### Core Functionality

- **Oxygen Delivery Coordination**: Track and manage oxygen cylinder deliveries to patients and healthcare facilities
- **Patient Usage Monitoring**: Monitor oxygen consumption rates and predict refill requirements
- **Equipment Maintenance Scheduling**: Schedule and track concentrator maintenance and cylinder inspections
- **Emergency Supply Management**: Prioritize and coordinate emergency oxygen supply requests
- **Inventory Management**: Real-time tracking of oxygen cylinder inventory and availability
- **Supply Chain Transparency**: Immutable records of all oxygen supply transactions

### Smart Contract Capabilities

- **Delivery Management**: Record delivery timestamps, quantities, and recipient confirmation
- **Usage Tracking**: Log patient oxygen usage patterns and consumption metrics
- **Maintenance Scheduling**: Automated maintenance reminders and service verification
- **Emergency Prioritization**: Queue management for urgent oxygen supply requests
- **Supplier Coordination**: Multi-supplier management and performance tracking
- **Quality Assurance**: Track oxygen purity levels and equipment certification status

## Technical Architecture

### Contract Structure

The system consists of the following contract:

- **oxygen-supply-coordinator**: Main coordination contract managing deliveries, monitoring, maintenance, and emergency supplies

### Data Models

- **Patient Records**: Patient ID, oxygen prescription, delivery address, usage history
- **Delivery Orders**: Order ID, patient ID, quantity, delivery date, status
- **Equipment Registry**: Equipment ID, type, maintenance schedule, certification status
- **Supplier Information**: Supplier ID, service area, capacity, performance metrics
- **Emergency Requests**: Request ID, urgency level, patient ID, fulfillment status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks blockchain wallet for deployment

### Setup

```bash
# Clone the repository
git clone https://github.com/kasimjustin69/Medical-oxygen-supply-coordination.git

# Navigate to project directory
cd Medical-oxygen-supply-coordination

# Run contract checks
clarinet check

# Run tests
clarinet test
```

## Usage

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

### Contract Interactions

#### Register a Patient

```clarity
(contract-call? .oxygen-supply-coordinator register-patient 
  u1 
  "Patient Name" 
  "Address" 
  u5)
```

#### Create Delivery Order

```clarity
(contract-call? .oxygen-supply-coordinator create-delivery-order 
  u1 
  u2 
  u100)
```

#### Schedule Equipment Maintenance

```clarity
(contract-call? .oxygen-supply-coordinator schedule-maintenance 
  u1 
  u1234567890)
```

#### Submit Emergency Request

```clarity
(contract-call? .oxygen-supply-coordinator submit-emergency-request 
  u1 
  u3)
```

## Contract Functions

### Public Functions

- `register-patient`: Register new patients requiring oxygen supply
- `create-delivery-order`: Create new oxygen delivery orders
- `confirm-delivery`: Confirm completed deliveries
- `log-usage`: Record patient oxygen usage
- `schedule-maintenance`: Schedule equipment maintenance
- `complete-maintenance`: Mark maintenance as completed
- `submit-emergency-request`: Submit urgent oxygen supply requests
- `fulfill-emergency`: Fulfill emergency oxygen requests
- `register-supplier`: Register oxygen suppliers
- `update-inventory`: Update supplier inventory levels

### Read-Only Functions

- `get-patient-info`: Retrieve patient information
- `get-delivery-status`: Check delivery order status
- `get-maintenance-schedule`: View maintenance schedules
- `get-emergency-queue`: View pending emergency requests
- `get-supplier-inventory`: Check supplier inventory levels
- `get-usage-history`: Retrieve patient usage history

## Security Considerations

- **Access Control**: Role-based permissions for patients, suppliers, and administrators
- **Data Privacy**: Patient health information protected with appropriate access restrictions
- **Emergency Protocols**: Priority handling for critical oxygen supply requests
- **Audit Trail**: Complete immutable history of all supply chain transactions
- **Quality Standards**: Enforcement of oxygen purity and equipment certification requirements

## Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/oxygen-supply-coordinator_test.ts
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For questions or issues:
- Open an issue on GitHub
- Contact the development team

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, providing secure and transparent healthcare logistics coordination.
