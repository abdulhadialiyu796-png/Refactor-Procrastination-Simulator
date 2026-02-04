;; title: temporary-solution-permanence-score
;; version: 1.0.0
;; summary: Tracks how many 'quick hacks' have survived 5+ product pivots and 10 engineer turnovers
;; description: A smart contract that gamifies technical debt by tracking temporary solutions
;;              that become permanent fixtures in the codebase. Monitors solution longevity,
;;              pivot survival rates, and engineer turnover impact.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Permanence score thresholds
(define-constant permanence-threshold-temporary u100)
(define-constant permanence-threshold-concerning u500)
(define-constant permanence-threshold-critical u1000)
(define-constant permanence-threshold-legendary u5000)

;; Data Variables
(define-data-var solution-counter uint u0)
(define-data-var total-pivots uint u0)
(define-data-var total-engineer-turnovers uint u0)
(define-data-var global-permanence-score uint u0)

;; Data Maps
;; Stores temporary solution records
(define-map solutions
  { solution-id: uint }
  {
    creator: principal,
    description: (string-ascii 256),
    creation-block: uint,
    pivot-count: uint,
    engineer-turnover-count: uint,
    permanence-score: uint,
    still-active: bool,
    last-updated: uint
  }
)

;; Maps creator to their solution IDs
(define-map creator-solutions
  { creator: principal }
  { solution-ids: (list 100 uint) }
)

;; Tracks pivot events
(define-map pivot-events
  { pivot-id: uint }
  {
    stacks-block-height: uint,
    description: (string-ascii 128),
    affected-solutions: uint
  }
)

;; Tracks engineer turnover events
(define-map turnover-events
  { turnover-id: uint }
  {
    stacks-block-height: uint,
    solutions-survived: uint
  }
)

;; Public Functions

;; Register a new temporary solution
(define-public (register-solution (description (string-ascii 256)))
  (let
    (
      (solution-id (+ (var-get solution-counter) u1))
      (creator tx-sender)
    )
    (asserts! (> (len description) u0) err-invalid-input)
    
    ;; Create solution record
    (map-set solutions
      { solution-id: solution-id }
      {
        creator: creator,
        description: description,
        creation-block: stacks-block-height,
        pivot-count: u0,
        engineer-turnover-count: u0,
        permanence-score: u10,
        still-active: true,
        last-updated: stacks-block-height
      }
    )
    
    ;; Update creator's solution list
    (match (map-get? creator-solutions { creator: creator })
      existing-data
        (map-set creator-solutions
          { creator: creator }
          { solution-ids: (unwrap! (as-max-len? (append (get solution-ids existing-data) solution-id) u100) err-invalid-input) }
        )
      (map-set creator-solutions
        { creator: creator }
        { solution-ids: (list solution-id) }
      )
    )
    
    (var-set solution-counter solution-id)
    (ok solution-id)
  )
)

;; Record a product pivot event
(define-public (record-pivot (description (string-ascii 128)))
  (let
    (
      (pivot-id (+ (var-get total-pivots) u1))
      (active-solutions (count-active-solutions))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set pivot-events
      { pivot-id: pivot-id }
      {
        stacks-block-height: stacks-block-height,
        description: description,
        affected-solutions: active-solutions
      }
    )
    
    (var-set total-pivots pivot-id)
    (ok pivot-id)
  )
)

;; Record engineer turnover event
(define-public (record-turnover)
  (let
    (
      (turnover-id (+ (var-get total-engineer-turnovers) u1))
      (survived-count (count-active-solutions))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set turnover-events
      { turnover-id: turnover-id }
      {
        stacks-block-height: stacks-block-height,
        solutions-survived: survived-count
      }
    )
    
    (var-set total-engineer-turnovers turnover-id)
    (ok turnover-id)
  )
)

;; Update solution permanence after pivot
(define-public (update-solution-after-pivot (solution-id uint))
  (let
    (
      (solution (unwrap! (map-get? solutions { solution-id: solution-id }) err-not-found))
      (new-pivot-count (+ (get pivot-count solution) u1))
      (new-score (calculate-permanence-score new-pivot-count (get engineer-turnover-count solution)))
    )
    (asserts! (get still-active solution) err-invalid-input)
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set solutions
      { solution-id: solution-id }
      (merge solution {
        pivot-count: new-pivot-count,
        permanence-score: new-score,
        last-updated: stacks-block-height
      })
    )
    
    (ok new-score)
  )
)

;; Update solution permanence after turnover
(define-public (update-solution-after-turnover (solution-id uint))
  (let
    (
      (solution (unwrap! (map-get? solutions { solution-id: solution-id }) err-not-found))
      (new-turnover-count (+ (get engineer-turnover-count solution) u1))
      (new-score (calculate-permanence-score (get pivot-count solution) new-turnover-count))
    )
    (asserts! (get still-active solution) err-invalid-input)
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set solutions
      { solution-id: solution-id }
      (merge solution {
        engineer-turnover-count: new-turnover-count,
        permanence-score: new-score,
        last-updated: stacks-block-height
      })
    )
    
    (ok new-score)
  )
)

;; Mark a solution as finally refactored
(define-public (mark-solution-refactored (solution-id uint))
  (let
    (
      (solution (unwrap! (map-get? solutions { solution-id: solution-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator solution)) err-unauthorized)
    (asserts! (get still-active solution) err-invalid-input)
    
    (map-set solutions
      { solution-id: solution-id }
      (merge solution {
        still-active: false,
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get solution details
(define-read-only (get-solution (solution-id uint))
  (ok (map-get? solutions { solution-id: solution-id }))
)

;; Get solutions by creator
(define-read-only (get-creator-solutions (creator principal))
  (ok (map-get? creator-solutions { creator: creator }))
)

;; Get pivot event details
(define-read-only (get-pivot-event (pivot-id uint))
  (ok (map-get? pivot-events { pivot-id: pivot-id }))
)

;; Get turnover event details
(define-read-only (get-turnover-event (turnover-id uint))
  (ok (map-get? turnover-events { turnover-id: turnover-id }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-solutions: (var-get solution-counter),
    total-pivots: (var-get total-pivots),
    total-turnovers: (var-get total-engineer-turnovers),
    global-score: (var-get global-permanence-score)
  })
)

;; Calculate permanence score
(define-read-only (calculate-permanence-score (pivots uint) (turnovers uint))
  (let
    (
      (pivot-multiplier u100)
      (turnover-multiplier u150)
      (base-score u10)
    )
    (+ base-score
       (* pivots pivot-multiplier)
       (* turnovers turnover-multiplier))
  )
)

;; Get permanence category
(define-read-only (get-permanence-category (score uint))
  (if (< score permanence-threshold-temporary)
    (ok "temporary")
    (if (< score permanence-threshold-concerning)
      (ok "concerning")
      (if (< score permanence-threshold-critical)
        (ok "critical")
        (ok "legendary"))))
)

;; Check if solution exists
(define-read-only (solution-exists (solution-id uint))
  (is-some (map-get? solutions { solution-id: solution-id }))
)

;; Private Functions

;; Count active solutions
(define-private (count-active-solutions)
  ;; Simplified: returns total solutions as proxy
  ;; In production, would iterate through solutions
  (var-get solution-counter)
)

