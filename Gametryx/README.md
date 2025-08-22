# Gametryx 🎮

**A Decentralized Indie Game Development Platform**

Gametryx is a revolutionary blockchain-based platform that connects indie game developers with the gaming community through milestone-based funding and community-driven decision making. Built on the Stacks blockchain using Clarity smart contracts, Gametryx empowers developers to showcase their ideas and receive funding based on community consensus and demonstrated progress.

## 🌟 Key Features

### For Developers
- **Pitch Game Concepts**: Present your game idea with detailed mechanics and funding requirements
- **Milestone-Based Development**: Break down your project into manageable, funded milestones
- **Transparent Progress Tracking**: Share builds and updates with your community
- **Secure Fund Release**: Receive payments only upon milestone completion

### For Gamers/Backers
- **Community Voting**: Vote on game concepts with your STX pledges
- **Influence-Based Decisions**: Your voting power scales with your pledge amount
- **Early Access**: Get first access to builds and demos
- **Risk Mitigation**: Funds are only released when milestones are met

## 🏗️ Architecture

Gametryx operates through several interconnected smart contract components:

### Data Structures

1. **IndieGames Map**: Stores complete game information including concept, funding status, and voting results
2. **DevelopmentMilestones Map**: Tracks individual milestone progress, budgets, and deliverables  
3. **GamerPledges Map**: Records community member votes and pledge amounts
4. **GamerWallets Map**: Maintains total commitment tracking per user

### Key Constants

- **MIN_GAMER_PLEDGE**: 250 STX minimum pledge requirement
- **DEMO_SHOWCASE**: 720 blocks (~7.5 days) for voting period
- **GAMER_CONSENSUS**: 66% approval threshold for funding
- **MAX_GAME_BUDGET**: 600,000,000 STX maximum project budget

## 📋 How It Works

### 1. Game Concept Submission
Developers submit their game ideas including:
- **Concept Pitch** (up to 100 characters): Core game concept
- **Mechanics Design** (up to 500 characters): Detailed gameplay mechanics
- **Total Funding Requirement**: Complete budget needed
- **Milestone Count**: Number of development phases (max 10)

### 2. Community Showcase Period
- Game enters 7.5-day showcase period
- Community members can pledge STX and vote (upvote/downvote)
- Voting influence is proportional to pledge amount
- Each user can only vote once per game

### 3. Funding Decision
After showcase period:
- **FUNDED**: ≥66% community approval → Development begins
- **CANCELLED**: <66% approval → Pledges returned to community

### 4. Milestone Development
For funded games:
- Developer designs individual milestones with specific goals and budgets
- Releases builds for each milestone
- Master developer verifies completion
- Funds released upon milestone approval

### 5. Game Launch
- Final milestone completion marks game as "LAUNCHED"
- Community receives early access and benefits

## 🚀 Getting Started

### For Developers

1. **Pitch Your Game**
```clarity
(contract-call? .gametryx pitch-game-concept 
  "Revolutionary RPG with AI companions" 
  "Turn-based combat system with dynamic story branching based on player choices and companion relationships"
  u50000000  ;; 50,000 STX total funding
  u5)        ;; 5 milestones
```

2. **Design Milestones**
```clarity
(contract-call? .gametryx design-milestone
  u1         ;; game-id
  u0         ;; milestone-id (0-indexed)
  u10000000  ;; 10,000 STX for this milestone
  "Core combat system with 3 character classes and 20 base abilities")
```

3. **Release Builds**
```clarity
(contract-call? .gametryx release-build
  u1         ;; game-id
  u0         ;; milestone-id
  "https://gametryx.io/builds/game1/milestone0-alpha.zip")
```

### For Community Members

1. **Browse Games**
```clarity
(contract-call? .gametryx get-game u1)
```

2. **Submit Vote & Pledge**
```clarity
(contract-call? .gametryx submit-gamer-vote
  u1      ;; game-id
  true    ;; upvote
  u1000)  ;; pledge 1000 STX
```

3. **Check Funding Status**
```clarity
(contract-call? .gametryx get-funding-result u1)
```

## 📊 Game States & Lifecycle

### Game Status Progression
1. **SHOWCASE**: Initial 7.5-day voting period
2. **DEVELOPMENT**: Funded game in active development
3. **LAUNCHED**: All milestones completed

### Milestone Status Progression  
1. **PLANNING**: Milestone designed, awaiting development
2. **TESTING**: Build released, undergoing review
3. **SHIPPED**: Milestone completed and approved

## 🔧 Smart Contract Functions

### Public Functions

| Function | Purpose | Access |
|----------|---------|---------|
| `pitch-game-concept` | Submit new game proposal | Any developer |
| `design-milestone` | Define milestone requirements | Game developer only |
| `submit-gamer-vote` | Vote and pledge for games | Any community member |
| `release-build` | Submit milestone build | Game developer only |
| `unlock-milestone-funds` | Approve milestone completion | Master developer only |

### Read-Only Functions

| Function | Purpose |
|----------|---------|
| `get-game` | Retrieve game information |
| `get-milestone` | Get milestone details |
| `get-gamer-pledge` | View user's pledge for game |
| `get-funding-result` | Check if game is funded |
| `get-game-counter` | Total games on platform |
| `get-gamer-wallet` | User's total commitments |

## 🛡️ Security Features

### Input Validation
- Minimum concept length requirements
- Budget limits and validation
- Milestone count restrictions (1-10)
- Pledge amount minimums

### Access Control
- Developer-only functions for game management
- Master developer approval for fund releases
- One vote per user per game
- Time-limited voting periods

### Fund Safety
- STX transfers handled securely through contract
- Funds locked until milestone completion
- Automatic refunds for cancelled projects

## 🔍 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 700 | ERR_DEVELOPER_ONLY | Function restricted to authorized developers |
| 701 | ERR_INVALID_GAME | Game ID doesn't exist |
| 702 | ERR_DUPLICATE_PLEDGE | User already voted for this game |
| 703 | ERR_INSUFFICIENT_PLEDGE | Pledge below minimum requirement |
| 704 | ERR_DEMO_EXPIRED | Voting period has ended |
| 705 | ERR_MILESTONE_INVALID | Invalid milestone ID or state |
| 706 | ERR_GAME_NOT_FUNDED | Game didn't receive funding |
| 707 | ERR_INVALID_BUDGET | Budget outside allowed range |
| 708 | ERR_INVALID_MILESTONE_COUNT | Too many or too few milestones |
| 709 | ERR_INVALID_CONCEPT | Concept pitch too short |
| 710 | ERR_INVALID_MECHANICS | Mechanics description too short |

## 🎯 Use Cases

### Ideal for Developers Who:
- Need community validation for game concepts
- Want transparent, milestone-based funding
- Seek direct connection with their target audience
- Prefer decentralized publishing over traditional publishers

### Perfect for Gamers Who:
- Want to support indie developers
- Enjoy being part of the development process  
- Like getting early access to promising games
- Prefer community-driven content curation

## 🔮 Future Enhancements

### Planned Features
- **Revenue Sharing**: Automatic profit distribution to backers
- **NFT Integration**: Unique in-game items for supporters
- **Advanced Governance**: Community-driven platform decisions
- **Multi-Token Support**: Accept various cryptocurrencies
- **Developer Reputation**: Track record and reliability scoring
- **Gamer Profiles**: Achievement and contribution tracking

### Potential Integrations
- **Cross-Chain Compatibility**: Expand beyond Stacks
- **Gaming Platforms**: Steam, Epic Games Store integration  
- **Social Features**: Discord/Twitter community tools
- **Analytics Dashboard**: Detailed performance metrics

## 🤝 Contributing

Gametryx is built for the gaming community, by the gaming community. We welcome contributions in several areas:

### Code Contributions
- Smart contract optimizations
- Frontend development
- Testing and security audits

### Community Building  
- Game developer outreach
- Gamer community engagement
- Content creation and tutorials

### Documentation
- Technical documentation improvements
- Tutorial creation
- Translation to other languages
