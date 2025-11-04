# 📦 Supply Chain Transparency and Tracking

A Clarity smart contract for transparent and immutable supply chain tracking on the Stacks blockchain.

## 🎯 Overview

This smart contract enables businesses to track products throughout their entire supply chain journey with complete transparency and accountability. Each product's lifecycle is recorded on-chain, including transfers, location changes, and status updates.

## ✨ Features

- 🏭 **Product Registration**: Manufacturers can register products with initial details
- 👥 **Participant Management**: Role-based access control for supply chain participants
- 📍 **Checkpoint Tracking**: Record every step of a product's journey
- 🔄 **Product Transfers**: Secure transfer of products between authorized participants
- 📊 **Status Updates**: Track product status changes with notes
- 🔍 **Complete History**: Immutable audit trail for every product

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment

### Installation

```bash
git clone <your-repo>
cd Supply-Chain-Transparency-and-Tracking
clarinet check
```

## 📖 Contract Functions

### 👤 Participant Management

**add-participant**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking add-participant 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM "Distributor")
```

**deactivate-participant / reactivate-participant**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking deactivate-participant 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### 📦 Product Management

**register-product**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking register-product 
  "Organic Coffee Beans" 
  "Factory A, Colombia" 
  "manufactured")
```

**add-checkpoint**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking add-checkpoint 
  u1 
  "Warehouse B, Miami" 
  "in-transit" 
  "Passed customs inspection")
```

**transfer-product**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking transfer-product 
  u1 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  "Distribution Center, New York" 
  "delivered" 
  "Transfer to distributor")
```

**update-product-status**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking update-product-status 
  u1 
  "sold" 
  "Sold to end customer")
```

### 🔍 Read-Only Functions

**get-product**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking get-product u1)
```

**get-checkpoint**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking get-checkpoint u1 u1)
```

**get-participant**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking get-participant 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**get-product-count**
```clarity
(contract-call? .Supply-Chain-Transparency-and-Tracking get-product-count)
```

## 🔐 Access Control

- **Contract Owner**: Can add, deactivate, and reactivate participants
- **Authorized Participants**: Can register products, add checkpoints, transfer products, and update statuses
- **Product Holders**: Can transfer products they currently hold

## 🏗️ Data Structures

### Product
- `product-id`: Unique identifier
- `name`: Product name
- `manufacturer`: Address of the manufacturer
- `created-at`: Block height when registered
- `current-location`: Current location
- `current-holder`: Current holder address
- `status`: Current status

### Checkpoint
- `product-id`: Associated product
- `checkpoint-id`: Sequential checkpoint number
- `location`: Location at checkpoint
- `handler`: Address of handler
- `timestamp`: Block height
- `status`: Status at checkpoint
- `notes`: Additional information

### Participant
- `participant`: Principal address
- `role`: Role in supply chain
- `active`: Active status

## ⚠️ Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Unauthorized operation
- `u103`: Resource already exists
- `u104`: Invalid status
- `u105`: Invalid participant

## 🧪 Testing

```bash
clarinet test
```

## 📝 Use Cases

- 🌾 **Agriculture**: Track organic produce from farm to table
- 💊 **Pharmaceuticals**: Ensure medicine authenticity and cold chain compliance
- 👕 **Fashion**: Verify ethical sourcing and manufacturing
- 🍷 **Luxury Goods**: Combat counterfeiting with provenance tracking
- ⚡ **Electronics**: Monitor component sourcing and assembly

## 🤝 Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## 📄 License

MIT License

## 🔗 Resources

- [Clarity Documentation](https://docs.stacks.co/clarity)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks Blockchain](https://www.stacks.co/)

# Supply Chain Transparency and Tracking

