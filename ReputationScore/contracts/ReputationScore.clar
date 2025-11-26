;; ReputationScore - Decentralized Trust Network Platform
;; A decentralized reputation system for building and verifying trust scores on Stacks blockchain

;; Constants
(define-constant network-coordinator tx-sender)
(define-constant err-coordinator-only (err u900))
(define-constant err-invalid-score-value (err u901))
(define-constant err-invalid-trust-level (err u902))
(define-constant err-unauthorized-action (err u903))
(define-constant err-already-validated (err u904))
(define-constant err-not-validated (err u905))

;; Data Variables
(define-data-var base-reputation-score uint u1000) ;; Base reputation score in points
(define-data-var trust-amplifier uint u150) ;; 1.5x trust factor (150%)
(define-data-var validator-count uint u0)

;; Data Maps
(define-map score-snapshots
  { snapshot-block: uint }
  {
    novice-score: uint,
    veteran-score: uint,
    expert-score: uint,
    trust-level: uint,
    recorded-at: uint
  }
)

(define-map reputation-validators
  { validator: principal }
  { is-trusted: bool, scores-validated: uint }
)

(define-map participant-settings
  { participant: principal }
  {
    reputation-cap: uint,
    auto-verify: bool,
    score-category: (string-ascii 10)
  }
)

(define-map reputation-ledger
  { reputation-id: (buff 32) }
  {
    subject: principal,
    score-points: uint,
    category-type: (string-ascii 10),
    award-block: uint,
    confirmed: bool
  }
)

;; Read-only functions

(define-read-only (get-current-score-snapshot)
  (let ((current-block stacks-block-height))
    (default-to
      {
        novice-score: (var-get base-reputation-score),
        veteran-score: (* (var-get base-reputation-score) u2),
        expert-score: (* (var-get base-reputation-score) u3),
        trust-level: u50,
        recorded-at: u0
      }
      (map-get? score-snapshots { snapshot-block: current-block })
    )
  )
)

(define-read-only (get-score-by-category (category-type (string-ascii 10)))
  (let ((scores (get-current-score-snapshot)))
    (if (is-eq category-type "basic")
      (ok (get novice-score scores))
      (if (is-eq category-type "standard")
        (ok (get veteran-score scores))
        (if (is-eq category-type "premium")
          (ok (get expert-score scores))
          (ok (get veteran-score scores))
        )
      )
    )
  )
)

(define-read-only (get-participant-settings (participant principal))
  (default-to
    {
      reputation-cap: u10000000,
      auto-verify: false,
      score-category: "standard"
    }
    (map-get? participant-settings { participant: participant })
  )
)

(define-read-only (calculate-total-reputation (category-type (string-ascii 10)) (quantity uint))
  (let ((score-value (unwrap! (get-score-by-category category-type) (err u0))))
    (ok (* score-value quantity))
  )
)

(define-read-only (get-trust-level)
  (ok (get trust-level (get-current-score-snapshot)))
)

(define-read-only (verify-validator-status (validator-address principal))
  (match (map-get? reputation-validators { validator: validator-address })
    validator-info (ok (get is-trusted validator-info))
    (ok false)
  )
)

;; Public functions

(define-public (register-as-validator)
  (let ((existing-validator (map-get? reputation-validators { validator: tx-sender })))
    (asserts! (is-none existing-validator) err-already-validated)
    (map-set reputation-validators
      { validator: tx-sender }
      { is-trusted: true, scores-validated: u0 }
    )
    (var-set validator-count (+ (var-get validator-count) u1))
    (ok true)
  )
)

(define-public (submit-score-snapshot 
    (novice uint) 
    (veteran uint) 
    (expert uint) 
    (trust uint))
  (let ((validator-info (unwrap! (map-get? reputation-validators { validator: tx-sender }) err-unauthorized-action)))
    (asserts! (get is-trusted validator-info) err-unauthorized-action)
    (asserts! (and (> novice u0) (> veteran novice) (> expert veteran)) err-invalid-score-value)
    (asserts! (<= trust u100) err-invalid-trust-level)
    
    (map-set score-snapshots
      { snapshot-block: stacks-block-height }
      {
        novice-score: novice,
        veteran-score: veteran,
        expert-score: expert,
        trust-level: trust,
        recorded-at: stacks-block-height
      }
    )
    
    (map-set reputation-validators
      { validator: tx-sender }
      { 
        is-trusted: true, 
        scores-validated: (+ (get scores-validated validator-info) u1)
      }
    )
    (ok true)
  )
)

(define-public (configure-participant-profile 
    (limit uint) 
    (auto-buy bool) 
    (category-type (string-ascii 10)))
  (begin
    (map-set participant-settings
      { participant: tx-sender }
      {
        reputation-cap: limit,
        auto-verify: auto-buy,
        score-category: category-type
      }
    )
    (ok true)
  )
)

(define-public (award-reputation 
    (reputation-id (buff 32)) 
    (category-type (string-ascii 10)))
  (let ((score-value (unwrap! (get-score-by-category category-type) err-invalid-score-value)))
    (map-set reputation-ledger
      { reputation-id: reputation-id }
      {
        subject: tx-sender,
        score-points: score-value,
        category-type: category-type,
        award-block: stacks-block-height,
        confirmed: false
      }
    )
    (ok score-value)
  )
)

(define-public (confirm-reputation (reputation-id (buff 32)))
  (let ((reputation-info (unwrap! (map-get? reputation-ledger { reputation-id: reputation-id }) err-not-validated)))
    (asserts! (is-eq (get subject reputation-info) tx-sender) err-unauthorized-action)
    (map-set reputation-ledger
      { reputation-id: reputation-id }
      (merge reputation-info { confirmed: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (update-base-reputation-score (new-score uint))
  (begin
    (asserts! (is-eq tx-sender network-coordinator) err-coordinator-only)
    (asserts! (> new-score u0) err-invalid-score-value)
    (var-set base-reputation-score new-score)
    (ok true)
  )
)

(define-public (update-trust-amplifier (new-amplifier uint))
  (begin
    (asserts! (is-eq tx-sender network-coordinator) err-coordinator-only)
    (asserts! (> new-amplifier u100) err-invalid-score-value)
    (var-set trust-amplifier new-amplifier)
    (ok true)
  )
)

(define-public (revoke-validator-trust (validator principal))
  (begin
    (asserts! (is-eq tx-sender network-coordinator) err-coordinator-only)
    (let ((validator-info (unwrap! (map-get? reputation-validators { validator: validator }) err-not-validated)))
      (map-set reputation-validators
        { validator: validator }
        (merge validator-info { is-trusted: false })
      )
      (ok true)
    )
  )
)