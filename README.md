# 💼 Job Contract Escrow

> A secure, milestone-based escrow system for job contracts on the Stacks blockchain

## 🌟 Overview

The Job Contract Escrow smart contract provides a trustless platform for employers and contractors to engage in milestone-based work agreements. Funds are securely held in escrow and released progressively as milestones are completed and approved.

## ✨ Key Features

- 🔐 **Secure Escrow**: Funds are locked in the contract until milestones are met
- 🎯 **Milestone-Based**: Break down projects into manageable, payable milestones
- ⚖️ **Dispute Resolution**: Built-in dispute mechanism for conflict resolution
- 👥 **Multi-Party**: Clear roles for employers and contractors
- 🔍 **Transparent**: All contract states and transactions are on-chain
- ⏰ **Deadline Management**: Time-bound contracts with expiration dates

## 🚀 Getting Started


### Installation


# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

## 📋 Contract Functions

### 📝 Core Functions

#### `create-contract`
Create a new job contract with escrow funding.

```clarity
(create-contract 
    contractor-principal
    "Contract Title"
    "Detailed description of work"
    total-amount-microStx
    deadline-block-height)
```

#### `create-milestone`
Add milestones to a created contract (employer only).

```clarity
(create-milestone
    contract-id
    "Milestone Title"
    "Milestone description"
    amount-microStx
    due-date-block)
```

#### `activate-contract`
Activate the contract to start work (employer only).

```clarity
(activate-contract contract-id)
```

#### `complete-milestone`
Mark a milestone as completed (contractor only).

```clarity
(complete-milestone milestone-id)
```

#### `approve-milestone`
Approve and release payment for a completed milestone (employer only).

```clarity
(approve-milestone milestone-id)
```

### 🔍 Read-Only Functions

- `get-contract`: Retrieve contract details
- `get-milestone`: Get milestone information
- `get-contract-milestones`: List all milestones for a contract
- `get-user-contracts`: Get all contracts for a user
- `get-dispute`: Retrieve dispute information

### ⚠️ Management Functions

- `complete-contract`: Mark contract as fully completed
- `cancel-contract`: Cancel contract and refund remaining funds
- `raise-dispute`: Initiate dispute resolution process

## 📊 Contract States

### Contract Status
- 🟡 **CREATED** (0): Contract created, pending milestones
- 🟢 **ACTIVE** (1): Contract activated, work in progress
- ✅ **COMPLETED** (2): All milestones completed and paid
- ❌ **CANCELLED** (3): Contract cancelled by employer
- 🔴 **DISPUTED** (4): Contract under dispute

### Milestone Status
- ⏳ **PENDING** (0): Milestone awaiting completion
- ✅ **COMPLETED** (1): Milestone completed by contractor
- 💰 **APPROVED** (2): Milestone approved and paid
- ⚠️ **DISPUTED** (3): Milestone under dispute

## 🎯 Usage Example

### 1. Creating a Contract

```javascript
// Employer creates a contract
const contractResult = await contractCall({
    contractAddress: 'SP1234....',
    contractName: 'job-contract-escrow',
    functionName: 'create-contract',
    functionArgs: [
        principalCV('SP5678....'), // contractor
        stringAsciiCV('Website Development'),
        stringAsciiCV('Build a responsive website with React'),
        uintCV(5000000), // 5 STX in microSTX
        uintCV(2000) // deadline block
    ]
});
```

### 2. Adding Milestones

```javascript
// Add milestone 1: Design
await contractCall({
    functionName: 'create-milestone',
    functionArgs: [
        uintCV(1), // contract-id
        stringAsciiCV('UI/UX Design'),
        stringAsciiCV('Complete wireframes and mockups'),
        uintCV(1500000), // 1.5 STX
        uintCV(1050) // due date
    ]
});

// Add milestone 2: Development
await contractCall({
    functionName: 'create-milestone',
    functionArgs: [
        uintCV(1),
        stringAsciiCV('Frontend Development'),
        stringAsciiCV('Implement responsive UI'),
        uintCV(2500000), // 2.5 STX
        uintCV(1150)
    ]
});
```

### 3. Activating and Working

```javascript
// Employer activates the contract
await contractCall({
    functionName: 'activate-contract',
    functionArgs: [uintCV(1)]
});

// Contractor completes milestone
await contractCall({
    functionName: 'complete-milestone',
    functionArgs: [uintCV(1)] // milestone-id
});

// Employer approves and releases payment
await contractCall({
    functionName: 'approve-milestone',
    functionArgs: [uintCV(1)]
});
```

## 🛡️ Security Features

- **Access Control**: Functions restricted to appropriate parties
- **State Validation**: Proper state transitions enforced
- **Escrow Protection**: Funds locked until conditions are met
- **Deadline Enforcement**: Time-bound contract execution
- **Dispute Mechanism**: Built-in conflict resolution

## 🔧 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 100 | `ERR_NOT_AUTHORIZED` | Caller not authorized for this action |
| 101 | `ERR_CONTRACT_NOT_FOUND` | Contract does not exist |
| 102 | `ERR_INSUFFICIENT_FUNDS` | Insufficient funds for operation |
| 103 | `ERR_INVALID_STATUS` | Invalid contract/milestone status |
| 104 | `ERR_MILESTONE_NOT_FOUND` | Milestone does not exist |
| 105 | `ERR_ALREADY_COMPLETED` | Contract already completed |
| 106 | `ERR_DISPUTE_EXISTS` | Dispute already exists |
| 107 | `ERR_INVALID_PARTICIPANT` | Invalid participant for contract |
| 108 | `ERR_PAYMENT_FAILED` | Payment transfer failed |
| 109 | `ERR_INVALID_AMOUNT` | Invalid amount specified |
| 110 | `ERR_CONTRACT_EXPIRED` | Contract or milestone expired |

## 🧪 Testing

Run the comprehensive test suite:

```bash
# Run all tests
npm test

# Run with coverage
npm run test:coverage

# Run specific test file
npm test -- --testNamePattern="contract creation"
```

## 🚀 Deployment

### Local Development
```bash
clarinet console
```

### Testnet Deployment
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

## 📚 Documentation

- [Clarity Language Reference](https://docs.stacks.co/references/language-clarity)
- [Stacks Blockchain](https://docs.stacks.co/)
- [Clarinet Development](https://docs.hiro.so/clarinet)



## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built with ❤️ for the Stacks ecosystem
- Inspired by the need for secure freelance work contracts
- Thanks to the Clarity and Stacks communities

## 📞 Support

For support, email support@example.com or join our [Discord community](https://discord.gg/stacks).

---

**⚡ Built on Stacks | Secured by Bitcoin**

# Job Contract Escrow

