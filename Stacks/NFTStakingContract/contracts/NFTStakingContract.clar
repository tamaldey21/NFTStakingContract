;; NFT Staking Contract
;; A staking mechanism where NFT holders earn token rewards
;; Based on time-weighted staking rewards

;; Define the reward token
(define-fungible-token staking-reward-token)

;; Define the NFT trait for stakeable NFTs
(define-trait stakeable-nft-trait
  (
    (get-owner (uint) (response (optional principal) uint))
    (transfer (uint principal principal) (response bool uint))
  ))

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-nft-owner (err u101))
(define-constant err-nft-not-staked (err u102))
(define-constant err-nft-already-staked (err u103))
(define-constant err-invalid-nft-id (err u104))
(define-constant err-no-rewards (err u105))

;; Reward rate: 10 tokens per block per staked NFT
(define-constant reward-rate u10)

;; Data variables
(define-data-var total-staked-nfts uint u0)
(define-data-var total-rewards-distributed uint u0)

;; Maps to track staking info
(define-map staked-nfts 
  { nft-id: uint, nft-contract: principal } 
  { 
    staker: principal, 
    stake-block: uint,
    last-reward-block: uint 
  })

(define-map staker-info 
  principal 
  { 
    nfts-staked: uint,
    total-rewards-earned: uint 
  })

;; Function 1: Stake NFT
;; Stakes an NFT to start earning rewards
(define-public (stake-nft (nft-id uint) (nft-contract <stakeable-nft-trait>))
  (let (
    (nft-owner-result (contract-call? nft-contract get-owner nft-id))
    (current-block stacks-block-height)
    (staker-data (default-to 
      { nfts-staked: u0, total-rewards-earned: u0 } 
      (map-get? staker-info tx-sender)))
  )
    ;; Check if NFT exists and get owner
    (match nft-owner-result
      nft-owner-opt (match nft-owner-opt
        nft-owner (begin
          ;; Verify the caller owns the NFT
          (asserts! (is-eq nft-owner tx-sender) err-not-nft-owner)
          
          ;; Check if NFT is not already staked
          (asserts! (is-none (map-get? staked-nfts { nft-id: nft-id, nft-contract: (contract-of nft-contract) })) 
                   err-nft-already-staked)
          
          ;; Transfer NFT to contract
          (try! (contract-call? nft-contract transfer nft-id tx-sender (as-contract tx-sender)))
          
          ;; Record staking info
          (map-set staked-nfts 
            { nft-id: nft-id, nft-contract: (contract-of nft-contract) }
            { 
              staker: tx-sender, 
              stake-block: current-block,
              last-reward-block: current-block 
            })
          
          ;; Update staker info
          (map-set staker-info tx-sender
            {
              nfts-staked: (+ (get nfts-staked staker-data) u1),
              total-rewards-earned: (get total-rewards-earned staker-data)
            })
          
          ;; Update total staked count
          (var-set total-staked-nfts (+ (var-get total-staked-nfts) u1))
          
          ;; Mint initial reward tokens to contract for distribution
          (try! (ft-mint? staking-reward-token u1000000 (as-contract tx-sender)))
          
          (ok { 
            message: "NFT staked successfully", 
            nft-id: nft-id, 
            staker: tx-sender,
            stake-block: current-block
          }))
        err-not-nft-owner)
      error-code (err error-code))))

;; Function 2: Claim Rewards and Unstake NFT
;; Claims accumulated rewards and returns the staked NFT
(define-public (claim-and-unstake (nft-id uint) (nft-contract <stakeable-nft-trait>))
  (let (
    (stake-info-opt (map-get? staked-nfts { nft-id: nft-id, nft-contract: (contract-of nft-contract) }))
    (current-block stacks-block-height)
  )
    (match stake-info-opt
      stake-info (begin
        ;; Verify the caller is the staker
        (asserts! (is-eq (get staker stake-info) tx-sender) err-not-nft-owner)
        
        ;; Calculate rewards earned
        (let (
          (blocks-staked (- current-block (get last-reward-block stake-info)))
          (rewards-earned (* blocks-staked reward-rate))
          (staker-data (default-to 
            { nfts-staked: u0, total-rewards-earned: u0 } 
            (map-get? staker-info tx-sender)))
        )
          ;; Transfer rewards if any earned
          (if (> rewards-earned u0)
            (begin
              (try! (as-contract (ft-transfer? staking-reward-token rewards-earned tx-sender tx-sender)))
              (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) rewards-earned)))
            true)
          
          ;; Return NFT to staker
          (try! (as-contract (contract-call? nft-contract transfer nft-id (as-contract tx-sender) tx-sender)))
          
          ;; Remove from staking records
          (map-delete staked-nfts { nft-id: nft-id, nft-contract: (contract-of nft-contract) })
          
          ;; Update staker info
          (map-set staker-info tx-sender
            {
              nfts-staked: (- (get nfts-staked staker-data) u1),
              total-rewards-earned: (+ (get total-rewards-earned staker-data) rewards-earned)
            })
          
          ;; Update total staked count
          (var-set total-staked-nfts (- (var-get total-staked-nfts) u1))
          
          (ok { 
            message: "NFT unstaked and rewards claimed", 
            nft-id: nft-id, 
            rewards-claimed: rewards-earned,
            blocks-staked: blocks-staked
          })))
      err-nft-not-staked)))

;; Read-only functions for viewing data

;; Get staking info for a specific NFT
(define-read-only (get-nft-staking-info (nft-id uint) (nft-contract principal))
  (map-get? staked-nfts { nft-id: nft-id, nft-contract: nft-contract }))

;; Get staker information
(define-read-only (get-staker-info (staker principal))
  (map-get? staker-info staker))

;; Calculate pending rewards for a staked NFT
(define-read-only (get-pending-rewards (nft-id uint) (nft-contract principal))
  (match (map-get? staked-nfts { nft-id: nft-id, nft-contract: nft-contract })
    stake-info (let (
      (blocks-since-last-reward (- stacks-block-height (get last-reward-block stake-info)))
      (pending-rewards (* blocks-since-last-reward reward-rate))
    )
      (ok pending-rewards))
    err-nft-not-staked))

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-staked-nfts: (var-get total-staked-nfts),
    total-rewards-distributed: (var-get total-rewards-distributed),
    current-block: stacks-block-height,
    reward-rate-per-block: reward-rate
  }))

;; Get reward token balance
(define-read-only (get-reward-balance (account principal))
  (ok (ft-get-balance staking-reward-token account)))