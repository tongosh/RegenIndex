;; title: RegenIndex
;; version: 1.0.0
;; summary: Healthspan extension protocol for synthetic exposure to longevity research
;; description: Creates synthetic exposure to aging biology research, regenerative medicine
;;              breakthroughs, and lifespan-extending biotechnology advancement

;; ==========================================
;; TRAITS
;; ==========================================

;; ==========================================
;; TOKEN DEFINITIONS
;; ==========================================

;; REGEN token - represents synthetic exposure to longevity research index
(define-fungible-token regen-token)

;; ==========================================
;; CONSTANTS
;; ==========================================

;; Contract owner
(define-constant CONTRACT_OWNER tx-sender)

;; Error codes
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INVALID_AMOUNT (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_MILESTONE_NOT_FOUND (err u103))
(define-constant ERR_ALREADY_STAKED (err u104))
(define-constant ERR_NOT_STAKED (err u105))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u106))
(define-constant ERR_ALREADY_VOTED (err u107))
(define-constant ERR_VOTING_CLOSED (err u108))
(define-constant ERR_MILESTONE_EXISTS (err u109))
(define-constant ERR_INVALID_RESEARCH_CATEGORY (err u110))
(define-constant ERR_TRANSFER_FAILED (err u111))

;; Protocol parameters
(define-constant INITIAL_SUPPLY u1000000000000) ;; 1 trillion base units
(define-constant STAKE_REWARD_RATE u5) ;; 5% annual equivalent per reward cycle
(define-constant VOTING_PERIOD u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-constant MIN_STAKE_AMOUNT u1000000) ;; Minimum stake amount

;; Research categories
(define-constant CATEGORY_AGING_BIOLOGY u1)
(define-constant CATEGORY_REGENERATIVE_MEDICINE u2)
(define-constant CATEGORY_LIFESPAN_BIOTECH u3)
(define-constant CATEGORY_CELLULAR_REPROGRAMMING u4)
(define-constant CATEGORY_SENOLYTICS u5)

;; ==========================================
;; DATA VARIABLES
;; ==========================================

;; Protocol state
(define-data-var protocol-paused bool false)
(define-data-var total-staked uint u0)
(define-data-var milestone-counter uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var index-value uint u10000) ;; Base index value (100.00)
(define-data-var last-rebase-block uint u0)
(define-data-var treasury-balance uint u0)

;; ==========================================
;; DATA MAPS
;; ==========================================

;; Research milestones tracking
(define-map research-milestones
  { milestone-id: uint }
  {
    category: uint,
    title: (string-ascii 64),
    description: (string-ascii 256),
    impact-score: uint,      ;; 1-100 scale
    verified: bool,
    timestamp: uint,
    reporter: principal
  }
)

;; User staking positions
(define-map staking-positions
  { staker: principal }
  {
    amount: uint,
    start-block: uint,
    accumulated-rewards: uint,
    last-claim-block: uint
  }
)

;; Governance proposals
(define-map governance-proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 64),
    description: (string-ascii 256),
    category-focus: uint,
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    executed: bool
  }
)

;; Voting records
(define-map vote-records
  { proposal-id: uint, voter: principal }
  { vote: bool, weight: uint }
)

;; Category weights for index calculation
(define-map category-weights
  { category: uint }
  { weight: uint, milestone-count: uint }
)

;; Authorized research validators
(define-map authorized-validators
  { validator: principal }
  { active: bool, validations-count: uint }
)

;; ==========================================
;; PRIVATE FUNCTIONS
;; ==========================================

;; Check if caller is contract owner
(define-private (is-owner)
  (is-eq tx-sender CONTRACT_OWNER)
)

;; Check if caller is authorized validator
(define-private (is-validator (account principal))
  (default-to false (get active (map-get? authorized-validators { validator: account })))
)

;; Calculate staking rewards
(define-private (calculate-rewards (staker principal))
  (match (map-get? staking-positions { staker: staker })
    position
    (let (
      (blocks-staked (- stacks-block-height (get last-claim-block position)))
      (staked-amount (get amount position))
      ;; Simplified reward calculation: amount * rate * blocks / blocks-per-year
      (reward (/ (* (* staked-amount STAKE_REWARD_RATE) blocks-staked) u525600))
    )
      reward
    )
    u0
  )
)

;; Validate research category
(define-private (valid-category (category uint))
  (and (>= category u1) (<= category u5))
)

;; Update index value based on milestones
(define-private (update-index-value (impact-score uint))
  (let (
    (current-index (var-get index-value))
    ;; Index increases based on impact score (max 1% per milestone)
    (adjustment (/ (* current-index impact-score) u10000))
    (new-index (+ current-index adjustment))
  )
    (var-set index-value new-index)
    new-index
  )
)

;; ==========================================
;; PUBLIC FUNCTIONS
;; ==========================================

;; Initialize protocol (can only be called once by owner)
(define-public (initialize)
  (begin
    (asserts! (is-owner) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (var-get last-rebase-block) u0) ERR_NOT_AUTHORIZED)
    ;; Mint initial supply to contract owner
    (try! (ft-mint? regen-token INITIAL_SUPPLY CONTRACT_OWNER))
    ;; Initialize category weights
    (map-set category-weights { category: CATEGORY_AGING_BIOLOGY } { weight: u25, milestone-count: u0 })
    (map-set category-weights { category: CATEGORY_REGENERATIVE_MEDICINE } { weight: u25, milestone-count: u0 })
    (map-set category-weights { category: CATEGORY_LIFESPAN_BIOTECH } { weight: u20, milestone-count: u0 })
    (map-set category-weights { category: CATEGORY_CELLULAR_REPROGRAMMING } { weight: u15, milestone-count: u0 })
    (map-set category-weights { category: CATEGORY_SENOLYTICS } { weight: u15, milestone-count: u0 })
    (var-set last-rebase-block stacks-block-height)
    (ok true)
  )
)

;; Transfer REGEN tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR_NOT_AUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (try! (ft-transfer? regen-token amount sender recipient))
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

;; Stake REGEN tokens
(define-public (stake (amount uint))
  (let (
    (staker tx-sender)
    (current-balance (ft-get-balance regen-token staker))
  )
    (asserts! (not (var-get protocol-paused)) ERR_NOT_AUTHORIZED)
    (asserts! (>= amount MIN_STAKE_AMOUNT) ERR_INVALID_AMOUNT)
    (asserts! (>= current-balance amount) ERR_INSUFFICIENT_BALANCE)

    ;; Transfer tokens to contract (lock them)
    (try! (ft-transfer? regen-token amount staker (as-contract tx-sender)))

    ;; Update or create staking position
    (match (map-get? staking-positions { staker: staker })
      existing-position
      ;; Add to existing position
      (let (
        (pending-rewards (calculate-rewards staker))
        (new-amount (+ (get amount existing-position) amount))
      )
        (map-set staking-positions
          { staker: staker }
          {
            amount: new-amount,
            start-block: (get start-block existing-position),
            accumulated-rewards: (+ (get accumulated-rewards existing-position) pending-rewards),
            last-claim-block: stacks-block-height
          }
        )
      )
      ;; Create new position
      (map-set staking-positions
        { staker: staker }
        {
          amount: amount,
          start-block: stacks-block-height,
          accumulated-rewards: u0,
          last-claim-block: stacks-block-height
        }
      )
    )

    ;; Update total staked
    (var-set total-staked (+ (var-get total-staked) amount))
    (ok true)
  )
)

;; Unstake REGEN tokens
(define-public (unstake (amount uint))
  (let (
    (staker tx-sender)
  )
    (match (map-get? staking-positions { staker: staker })
      position
      (begin
        (asserts! (>= (get amount position) amount) ERR_INSUFFICIENT_BALANCE)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)

        ;; Calculate and add pending rewards
        (let (
          (pending-rewards (calculate-rewards staker))
          (new-amount (- (get amount position) amount))
        )
          ;; Transfer tokens back to staker
          (try! (as-contract (ft-transfer? regen-token amount tx-sender staker)))

          ;; Update staking position
          (if (is-eq new-amount u0)
            (map-delete staking-positions { staker: staker })
            (map-set staking-positions
              { staker: staker }
              {
                amount: new-amount,
                start-block: (get start-block position),
                accumulated-rewards: (+ (get accumulated-rewards position) pending-rewards),
                last-claim-block: stacks-block-height
              }
            )
          )

          ;; Update total staked
          (var-set total-staked (- (var-get total-staked) amount))
          (ok true)
        )
      )
      ERR_NOT_STAKED
    )
  )
)

;; Claim staking rewards
(define-public (claim-rewards)
  (let (
    (staker tx-sender)
  )
    (match (map-get? staking-positions { staker: staker })
      position
      (let (
        (pending-rewards (calculate-rewards staker))
        (total-rewards (+ (get accumulated-rewards position) pending-rewards))
      )
        (asserts! (> total-rewards u0) ERR_INVALID_AMOUNT)

        ;; Mint reward tokens
        (try! (ft-mint? regen-token total-rewards staker))

        ;; Reset rewards tracking
        (map-set staking-positions
          { staker: staker }
          {
            amount: (get amount position),
            start-block: (get start-block position),
            accumulated-rewards: u0,
            last-claim-block: stacks-block-height
          }
        )
        (ok total-rewards)
      )
      ERR_NOT_STAKED
    )
  )
)

;; Register research milestone
(define-public (register-milestone
  (category uint)
  (title (string-ascii 64))
  (description (string-ascii 256))
  (impact-score uint)
)
  (let (
    (milestone-id (+ (var-get milestone-counter) u1))
  )
    (asserts! (or (is-owner) (is-validator tx-sender)) ERR_NOT_AUTHORIZED)
    (asserts! (valid-category category) ERR_INVALID_RESEARCH_CATEGORY)
    (asserts! (and (>= impact-score u1) (<= impact-score u100)) ERR_INVALID_AMOUNT)

    ;; Create milestone
    (map-set research-milestones
      { milestone-id: milestone-id }
      {
        category: category,
        title: title,
        description: description,
        impact-score: impact-score,
        verified: false,
        timestamp: stacks-block-height,
        reporter: tx-sender
      }
    )

    ;; Update category milestone count
    (match (map-get? category-weights { category: category })
      cat-data
      (map-set category-weights
        { category: category }
        {
          weight: (get weight cat-data),
          milestone-count: (+ (get milestone-count cat-data) u1)
        }
      )
      false
    )

    ;; Increment counter
    (var-set milestone-counter milestone-id)
    (ok milestone-id)
  )
)

;; Verify milestone (validator only)
(define-public (verify-milestone (milestone-id uint))
  (begin
    (asserts! (or (is-owner) (is-validator tx-sender)) ERR_NOT_AUTHORIZED)

    (match (map-get? research-milestones { milestone-id: milestone-id })
      milestone
      (begin
        ;; Update milestone as verified
        (map-set research-milestones
          { milestone-id: milestone-id }
          (merge milestone { verified: true })
        )
        ;; Update index value
        (update-index-value (get impact-score milestone))
        (ok true)
      )
      ERR_MILESTONE_NOT_FOUND
    )
  )
)

;; Create governance proposal
(define-public (create-proposal
  (title (string-ascii 64))
  (description (string-ascii 256))
  (category-focus uint)
)
  (let (
    (proposal-id (+ (var-get proposal-counter) u1))
    (proposer tx-sender)
  )
    ;; Must have staked tokens to propose
    (asserts! (is-some (map-get? staking-positions { staker: proposer })) ERR_NOT_STAKED)
    (asserts! (valid-category category-focus) ERR_INVALID_RESEARCH_CATEGORY)

    (map-set governance-proposals
      { proposal-id: proposal-id }
      {
        proposer: proposer,
        title: title,
        description: description,
        category-focus: category-focus,
        votes-for: u0,
        votes-against: u0,
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height VOTING_PERIOD),
        executed: false
      }
    )

    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on proposal
(define-public (vote (proposal-id uint) (support bool))
  (let (
    (voter tx-sender)
  )
    ;; Check if voter has staked tokens
    (match (map-get? staking-positions { staker: voter })
      position
      (match (map-get? governance-proposals { proposal-id: proposal-id })
        proposal
        (begin
          ;; Check voting period
          (asserts! (<= stacks-block-height (get end-block proposal)) ERR_VOTING_CLOSED)
          ;; Check if already voted
          (asserts! (is-none (map-get? vote-records { proposal-id: proposal-id, voter: voter })) ERR_ALREADY_VOTED)

          (let (
            (vote-weight (get amount position))
          )
            ;; Record vote
            (map-set vote-records
              { proposal-id: proposal-id, voter: voter }
              { vote: support, weight: vote-weight }
            )

            ;; Update proposal vote counts
            (if support
              (map-set governance-proposals
                { proposal-id: proposal-id }
                (merge proposal { votes-for: (+ (get votes-for proposal) vote-weight) })
              )
              (map-set governance-proposals
                { proposal-id: proposal-id }
                (merge proposal { votes-against: (+ (get votes-against proposal) vote-weight) })
              )
            )
            (ok true)
          )
        )
        ERR_PROPOSAL_NOT_FOUND
      )
      ERR_NOT_STAKED
    )
  )
)

;; Add authorized validator (owner only)
(define-public (add-validator (validator principal))
  (begin
    (asserts! (is-owner) ERR_NOT_AUTHORIZED)
    (map-set authorized-validators
      { validator: validator }
      { active: true, validations-count: u0 }
    )
    (ok true)
  )
)

;; Remove validator (owner only)
(define-public (remove-validator (validator principal))
  (begin
    (asserts! (is-owner) ERR_NOT_AUTHORIZED)
    (map-set authorized-validators
      { validator: validator }
      { active: false, validations-count: u0 }
    )
    (ok true)
  )
)

;; Pause/unpause protocol (owner only)
(define-public (set-protocol-paused (paused bool))
  (begin
    (asserts! (is-owner) ERR_NOT_AUTHORIZED)
    (var-set protocol-paused paused)
    (ok true)
  )
)

;; ==========================================
;; READ ONLY FUNCTIONS
;; ==========================================

;; Get token name
(define-read-only (get-name)
  (ok "RegenIndex")
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok "REGEN")
)

;; Get token decimals
(define-read-only (get-decimals)
  (ok u6)
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply regen-token))
)

;; Get balance
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance regen-token account))
)

;; Get current index value
(define-read-only (get-index-value)
  (ok (var-get index-value))
)

;; Get total staked
(define-read-only (get-total-staked)
  (ok (var-get total-staked))
)

;; Get staking position
(define-read-only (get-staking-position (staker principal))
  (map-get? staking-positions { staker: staker })
)

;; Get pending rewards
(define-read-only (get-pending-rewards (staker principal))
  (ok (calculate-rewards staker))
)

;; Get research milestone
(define-read-only (get-milestone (milestone-id uint))
  (map-get? research-milestones { milestone-id: milestone-id })
)

;; Get milestone count
(define-read-only (get-milestone-count)
  (ok (var-get milestone-counter))
)

;; Get governance proposal
(define-read-only (get-proposal (proposal-id uint))
  (map-get? governance-proposals { proposal-id: proposal-id })
)

;; Get proposal count
(define-read-only (get-proposal-count)
  (ok (var-get proposal-counter))
)

;; Get category weights
(define-read-only (get-category-info (category uint))
  (map-get? category-weights { category: category })
)

;; Check if validator
(define-read-only (check-validator (account principal))
  (ok (is-validator account))
)

;; Get protocol status
(define-read-only (get-protocol-status)
  (ok {
    paused: (var-get protocol-paused),
    index-value: (var-get index-value),
    total-staked: (var-get total-staked),
    milestone-count: (var-get milestone-counter),
    proposal-count: (var-get proposal-counter)
  })
)

;; Get vote record
(define-read-only (get-vote-record (proposal-id uint) (voter principal))
  (map-get? vote-records { proposal-id: proposal-id, voter: voter })
)
