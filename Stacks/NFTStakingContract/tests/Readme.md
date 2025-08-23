# NFT Staking Contract

## Project Description

A decentralized NFT staking mechanism built on the Stacks blockchain using Clarity smart contracts. This project enables NFT holders to stake their digital assets and earn token rewards based on staking duration. The contract implements a time-weighted reward system where stakers earn 10 reward tokens per block for each NFT staked.

## Project Vision

Our vision is to create a sustainable and engaging ecosystem where NFT holders can generate passive income from their digital assets. By implementing a fair and transparent staking mechanism, we aim to:

- **Increase NFT Utility**: Transform static NFT ownership into dynamic, yield-generating assets
- **Build Community Engagement**: Encourage long-term holding and community participation
- **Establish Fair Rewards**: Implement a transparent, block-based reward system that treats all participants equally
- **Foster Ecosystem Growth**: Create economic incentives that benefit both individual holders and the broader NFT community

## Future Scope

### Phase 1 - Enhanced Features
- **Multi-tier Staking**: Different reward rates based on NFT rarity or collection
- **Flexible Reward Claiming**: Allow users to claim rewards without unstaking
- **Batch Operations**: Enable staking/unstaking multiple NFTs in a single transaction
- **Emergency Withdraw**: Safety mechanisms for emergency NFT retrieval

### Phase 2 - Advanced Mechanics
- **Governance Integration**: Staked NFT holders gain voting rights in DAO decisions
- **Reward Multipliers**: Bonus rewards for longer staking periods
- **Cross-collection Staking**: Support for multiple NFT collections with different reward structures
- **Liquid Staking Tokens**: Issue staking receipt tokens that can be traded while NFTs remain staked

### Phase 3 - Ecosystem Expansion
- **DeFi Integration**: Use staked NFTs as collateral for lending protocols
- **Gaming Integration**: Staked NFTs provide in-game benefits and utilities
- **Marketplace Integration**: Built-in marketplace for trading staking positions
- **Analytics Dashboard**: Comprehensive staking statistics and portfolio tracking

### Phase 4 - Scalability & Optimization
- **Layer 2 Solutions**: Implement on Bitcoin L2s for reduced transaction costs
- **Automated Compounding**: Smart contract-based reward reinvestment
- **Insurance Mechanisms**: Protection against smart contract risks
- **Mobile App**: User-friendly mobile interface for staking management

### Key Functions

#### 1. `stake-nft`
Stakes an NFT to start earning rewards. The NFT is transferred to the contract and begins accumulating rewards at 10 tokens per block.

```clarity
(stake-nft nft-id nft-contract)
```

#### 2. `claim-and-unstake`
Claims all accumulated rewards and returns the staked NFT to the owner. Calculates rewards based on blocks elapsed since staking.

```clarity
(claim-and-unstake nft-id nft-contract)
```

### Read-Only Functions
- `get-nft-staking-info`: View staking details for a specific NFT
- `get-staker-info`: Get comprehensive staker statistics
- `get-pending-rewards`: Calculate unclaimed rewards for a staked NFT
- `get-contract-stats`: View overall contract statistics
- `get-reward-balance`: Check reward token balance

### Reward Mechanism
- **Base Rate**: 10 reward tokens per block per staked NFT
- **Time-based**: Rewards accumulate continuously while NFT remains staked
- **Fair Distribution**: All NFTs earn the same rate regardless of rarity or value
- **Instant Claiming**: Rewards are calculated and distributed when unstaking

## Contract Address
Contract Address:
ST2E2J1ZYC7QS1B3QZK7G6RBVPB1N0TJ7SFFBPQ8S.NFTStakingContract

Screenshot:
<img width="1919" height="830" alt="image" src="https://github.com/user-attachments/assets/e174bdf7-2605-44e3-a1c6-5b51d94fe623" />
