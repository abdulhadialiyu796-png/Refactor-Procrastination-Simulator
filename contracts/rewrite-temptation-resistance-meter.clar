;; title: rewrite-temptation-resistance-meter
;; version: 1.0.0
;; summary: Measures willpower needed to not throw away entire codebase and start over in Rust/Go/Zig
;; description: A smart contract that tracks the collective struggle against rewriting
;;              everything from scratch. Monitors temptation levels, trending technologies,
;;              and resistance scores across development cycles.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-already-voted (err u204))

;; Resistance thresholds
(define-constant resistance-low u25)
(define-constant resistance-medium u50)
(define-constant resistance-high u75)
(define-constant resistance-critical u90)

;; Severity levels
(define-constant severity-minor u1)
(define-constant severity-moderate u5)
(define-constant severity-major u8)
(define-constant severity-critical u10)

;; Data Variables
(define-data-var temptation-counter uint u0)
(define-data-var total-resistance-score uint u100)
(define-data-var team-morale uint u75)
(define-data-var codebase-health uint u60)
(define-data-var rewrite-recommendation bool false)

;; Data Maps
;; Stores temptation records
(define-map temptations
  { temptation-id: uint }
  {
    reporter: principal,
    technology: (string-ascii 64),
    severity: uint,
    reason: (string-ascii 256),
    stacks-block-height: uint,
    resistance-spent: uint,
    resisted: bool
  }
)

;; Technology trend tracking
(define-map technology-mentions
  { technology: (string-ascii 64) }
  {
    mention-count: uint,
    total-severity: uint,
    last-mentioned: uint
  }
)

;; Developer resistance tracking
(define-map developer-resistance
  { developer: principal }
  {
    total-temptations: uint,
    resisted-count: uint,
    succumbed-count: uint,
    resistance-score: uint
  }
)

;; Morale votes
(define-map morale-votes
  { vote-id: uint }
  {
    voter: principal,
    morale-impact: int,
    stacks-block-height: uint
  }
)

(define-data-var vote-counter uint u0)

;; Track who has voted recently
(define-map recent-voters
  { voter: principal, block-window: uint }
  { has-voted: bool }
)

;; Public Functions

;; Log a rewrite temptation
(define-public (log-temptation (technology (string-ascii 64)) (severity uint) (reason (string-ascii 256)))
  (let
    (
      (temptation-id (+ (var-get temptation-counter) u1))
      (reporter tx-sender)
      (resistance-cost (calculate-resistance-cost severity))
      (current-resistance (var-get total-resistance-score))
    )
    (asserts! (> (len technology) u0) err-invalid-input)
    (asserts! (and (>= severity severity-minor) (<= severity severity-critical)) err-invalid-input)
    (asserts! (> (len reason) u0) err-invalid-input)
    
    ;; Create temptation record
    (map-set temptations
      { temptation-id: temptation-id }
      {
        reporter: reporter,
        technology: technology,
        severity: severity,
        reason: reason,
        stacks-block-height: stacks-block-height,
        resistance-spent: resistance-cost,
        resisted: (>= current-resistance resistance-cost)
      }
    )
    
    ;; Update technology mentions
    (update-technology-tracking technology severity)
    
    ;; Update developer resistance
    (update-developer-resistance reporter severity (>= current-resistance resistance-cost))
    
    ;; Deduct resistance if temptation was strong
    (if (>= current-resistance resistance-cost)
      (var-set total-resistance-score (- current-resistance resistance-cost))
      (var-set total-resistance-score u0)
    )
    
    ;; Update rewrite recommendation
    (update-rewrite-recommendation)
    
    (var-set temptation-counter temptation-id)
    (ok temptation-id)
  )
)

;; Restore resistance through good practices
(define-public (restore-resistance (amount uint))
  (let
    (
      (current-resistance (var-get total-resistance-score))
      (new-resistance (+ current-resistance amount))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-resistance u100) err-invalid-input)
    
    (var-set total-resistance-score new-resistance)
    (ok new-resistance)
  )
)

;; Vote on team morale
(define-public (vote-morale (morale-change int))
  (let
    (
      (vote-id (+ (var-get vote-counter) u1))
      (voter tx-sender)
      (block-window (/ stacks-block-height u100))
      (current-morale (var-get team-morale))
    )
    (asserts! (and (>= morale-change -10) (<= morale-change 10)) err-invalid-input)
    (asserts! (is-none (map-get? recent-voters { voter: voter, block-window: block-window })) err-already-voted)
    
    ;; Record vote
    (map-set morale-votes
      { vote-id: vote-id }
      {
        voter: voter,
        morale-impact: morale-change,
        stacks-block-height: stacks-block-height
      }
    )
    
    ;; Mark voter as voted in this window
    (map-set recent-voters
      { voter: voter, block-window: block-window }
      { has-voted: true }
    )
    
    ;; Update morale
    (let
      (
        (new-morale-raw (+ (to-int current-morale) morale-change))
        (new-morale (if (< new-morale-raw 0) u0 (if (> new-morale-raw 100) u100 (to-uint new-morale-raw))))
      )
      (var-set team-morale new-morale)
      (var-set vote-counter vote-id)
      (ok new-morale)
    )
  )
)

;; Update codebase health score
(define-public (update-codebase-health (new-health uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-health u100) err-invalid-input)
    
    (var-set codebase-health new-health)
    (update-rewrite-recommendation)
    (ok new-health)
  )
)

;; Mark a temptation as resisted
(define-public (mark-temptation-resisted (temptation-id uint))
  (let
    (
      (temptation (unwrap! (map-get? temptations { temptation-id: temptation-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get reporter temptation)) err-unauthorized)
    
    (map-set temptations
      { temptation-id: temptation-id }
      (merge temptation { resisted: true })
    )
    
    ;; Bonus resistance for successfully resisting
    (let
      (
        (current-resistance (var-get total-resistance-score))
        (bonus u5)
        (new-resistance (if (> (+ current-resistance bonus) u100) u100 (+ current-resistance bonus)))
      )
      (var-set total-resistance-score new-resistance)
      (ok true)
    )
  )
)

;; Read-only Functions

;; Get temptation details
(define-read-only (get-temptation (temptation-id uint))
  (ok (map-get? temptations { temptation-id: temptation-id }))
)

;; Get technology stats
(define-read-only (get-technology-stats (technology (string-ascii 64)))
  (ok (map-get? technology-mentions { technology: technology }))
)

;; Get developer resistance stats
(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-resistance { developer: developer }))
)

;; Get global metrics
(define-read-only (get-global-metrics)
  (ok {
    total-temptations: (var-get temptation-counter),
    resistance-score: (var-get total-resistance-score),
    team-morale: (var-get team-morale),
    codebase-health: (var-get codebase-health),
    rewrite-recommended: (var-get rewrite-recommendation)
  })
)

;; Check if should rewrite
(define-read-only (should-rewrite)
  (ok (var-get rewrite-recommendation))
)

;; Get resistance level category
(define-read-only (get-resistance-category)
  (let
    (
      (score (var-get total-resistance-score))
    )
    (if (< score resistance-low)
      (ok "critical")
      (if (< score resistance-medium)
        (ok "low")
        (if (< score resistance-high)
          (ok "medium")
          (ok "high"))))
  )
)

;; Calculate resistance cost
(define-read-only (calculate-resistance-cost (severity uint))
  (* severity u2)
)

;; Private Functions

;; Update technology tracking
(define-private (update-technology-tracking (technology (string-ascii 64)) (severity uint))
  (match (map-get? technology-mentions { technology: technology })
    existing-data
      (map-set technology-mentions
        { technology: technology }
        {
          mention-count: (+ (get mention-count existing-data) u1),
          total-severity: (+ (get total-severity existing-data) severity),
          last-mentioned: stacks-block-height
        }
      )
    (map-set technology-mentions
      { technology: technology }
      {
        mention-count: u1,
        total-severity: severity,
        last-mentioned: stacks-block-height
      }
    )
  )
)

;; Update developer resistance stats
(define-private (update-developer-resistance (developer principal) (severity uint) (resisted bool))
  (match (map-get? developer-resistance { developer: developer })
    existing-data
      (let
        (
          (new-resisted (if resisted (+ (get resisted-count existing-data) u1) (get resisted-count existing-data)))
          (new-succumbed (if resisted (get succumbed-count existing-data) (+ (get succumbed-count existing-data) u1)))
          (total-attempts (+ (get total-temptations existing-data) u1))
          (resistance-score (if (> total-attempts u0) (/ (* new-resisted u100) total-attempts) u0))
        )
        (map-set developer-resistance
          { developer: developer }
          {
            total-temptations: total-attempts,
            resisted-count: new-resisted,
            succumbed-count: new-succumbed,
            resistance-score: resistance-score
          }
        )
      )
    (map-set developer-resistance
      { developer: developer }
      {
        total-temptations: u1,
        resisted-count: (if resisted u1 u0),
        succumbed-count: (if resisted u0 u1),
        resistance-score: (if resisted u100 u0)
      }
    )
  )
)

;; Update rewrite recommendation based on metrics
(define-private (update-rewrite-recommendation)
  (let
    (
      (resistance (var-get total-resistance-score))
      (morale (var-get team-morale))
      (health (var-get codebase-health))
    )
    (var-set rewrite-recommendation 
      (and 
        (< resistance resistance-low)
        (< morale u30)
        (< health u40)
      )
    )
  )
)

