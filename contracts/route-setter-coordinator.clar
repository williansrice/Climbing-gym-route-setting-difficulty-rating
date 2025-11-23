;; Route Setter Coordinator Smart Contract
;; Design climbing routes, assign difficulty ratings, document holds, schedule rotations, and maintain member engagement

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-route-inactive (err u105))
(define-constant err-insufficient-feedback (err u106))

;; Data Variables
(define-data-var route-nonce uint u0)
(define-data-var attempt-nonce uint u0)
(define-data-var rotation-nonce uint u0)
(define-data-var setter-nonce uint u0)
(define-data-var min-feedback-count uint u5) ;; Minimum feedback needed for grade adjustment

;; Data Maps

;; Routes: route-id -> route details
(define-map routes
  uint
  {
    route-name: (string-ascii 50),
    setter-id: uint,
    wall-location: (string-ascii 30),
    zone: (string-ascii 20),
    climbing-style: (string-ascii 20), ;; "boulder", "top-rope", "lead"
    initial-grade: uint, ;; Numeric difficulty (0-17 for V-scale)
    consensus-grade: uint,
    hold-color: (string-ascii 20),
    hold-count: uint,
    created-at: uint,
    active: bool,
    total-attempts: uint,
    successful-attempts: uint
  }
)

;; Route Setters: setter-id -> setter details
(define-map route-setters
  uint
  {
    setter-name: (string-ascii 50),
    wallet-address: principal,
    routes-created: uint,
    active: bool,
    registered-at: uint
  }
)

;; Setter wallets mapping
(define-map setter-wallets principal uint)

;; Route Attempts: attempt-id -> attempt details
(define-map route-attempts
  uint
  {
    route-id: uint,
    member-wallet: principal,
    timestamp: uint,
    success: bool,
    attempts-count: uint,
    rating: uint ;; 1-5 stars
  }
)

;; Route Ratings: route-id -> aggregated ratings
(define-map route-ratings
  uint
  {
    total-ratings: uint,
    rating-sum: uint,
    feedback-count: uint,
    perceived-difficulty-sum: uint ;; Sum of perceived grades from climbers
  }
)

;; Rotation Schedule: rotation-id -> rotation details
(define-map rotation-schedule
  uint
  {
    setter-id: uint,
    wall-location: (string-ascii 30),
    scheduled-block: uint,
    target-route-count: uint,
    completed: bool,
    routes-retired: (list 10 uint),
    routes-created: (list 10 uint)
  }
)

;; Member Stats: member-wallet -> statistics
(define-map member-stats
  principal
  {
    total-attempts: uint,
    successful-climbs: uint,
    highest-grade-completed: uint,
    routes-rated: uint
  }
)

;; Read-only functions

(define-read-only (get-route (route-id uint))
  (map-get? routes route-id)
)

(define-read-only (get-route-setter (setter-id uint))
  (map-get? route-setters setter-id)
)

(define-read-only (get-attempt (attempt-id uint))
  (map-get? route-attempts attempt-id)
)

(define-read-only (get-route-rating (route-id uint))
  (map-get? route-ratings route-id)
)

(define-read-only (get-rotation (rotation-id uint))
  (map-get? rotation-schedule rotation-id)
)

(define-read-only (get-member-stats (member principal))
  (default-to 
    { total-attempts: u0, successful-climbs: u0, highest-grade-completed: u0, routes-rated: u0 }
    (map-get? member-stats member)
  )
)

(define-read-only (get-setter-by-wallet (wallet principal))
  (map-get? setter-wallets wallet)
)

(define-read-only (calculate-consensus-grade (route-id uint))
  (let
    (
      (rating-data (unwrap! (map-get? route-ratings route-id) err-not-found))
      (feedback-count (get feedback-count rating-data))
    )
    (if (>= feedback-count (var-get min-feedback-count))
      (ok (/ (get perceived-difficulty-sum rating-data) feedback-count))
      err-insufficient-feedback
    )
  )
)

;; Public functions

;; Register a route setter
(define-public (register-setter (setter-name (string-ascii 50)))
  (let
    (
      (setter-id (+ (var-get setter-nonce) u1))
    )
    (asserts! (> (len setter-name) u0) err-invalid-input)
    (asserts! (is-none (map-get? setter-wallets tx-sender)) err-already-exists)
    
    (map-set route-setters setter-id
      {
        setter-name: setter-name,
        wallet-address: tx-sender,
        routes-created: u0,
        active: true,
        registered-at: block-height
      }
    )
    (map-set setter-wallets tx-sender setter-id)
    (var-set setter-nonce setter-id)
    (ok setter-id)
  )
)

;; Create a new climbing route
(define-public (create-route
    (route-name (string-ascii 50))
    (wall-location (string-ascii 30))
    (zone (string-ascii 20))
    (climbing-style (string-ascii 20))
    (initial-grade uint)
    (hold-color (string-ascii 20))
    (hold-count uint))
  (let
    (
      (route-id (+ (var-get route-nonce) u1))
      (setter-id (unwrap! (map-get? setter-wallets tx-sender) err-unauthorized))
      (setter-data (unwrap! (map-get? route-setters setter-id) err-not-found))
    )
    (asserts! (get active setter-data) err-unauthorized)
    (asserts! (> (len route-name) u0) err-invalid-input)
    (asserts! (<= initial-grade u17) err-invalid-input) ;; Max V17
    (asserts! (> hold-count u0) err-invalid-input)
    
    ;; Create route
    (map-set routes route-id
      {
        route-name: route-name,
        setter-id: setter-id,
        wall-location: wall-location,
        zone: zone,
        climbing-style: climbing-style,
        initial-grade: initial-grade,
        consensus-grade: initial-grade,
        hold-color: hold-color,
        hold-count: hold-count,
        created-at: block-height,
        active: true,
        total-attempts: u0,
        successful-attempts: u0
      }
    )
    
    ;; Initialize route ratings
    (map-set route-ratings route-id
      {
        total-ratings: u0,
        rating-sum: u0,
        feedback-count: u0,
        perceived-difficulty-sum: u0
      }
    )
    
    ;; Update setter stats
    (map-set route-setters setter-id
      (merge setter-data { routes-created: (+ (get routes-created setter-data) u1) })
    )
    
    (var-set route-nonce route-id)
    (ok route-id)
  )
)

;; Record a member's attempt on a route
(define-public (record-attempt
    (route-id uint)
    (success bool)
    (attempts-count uint)
    (rating uint)
    (perceived-difficulty uint))
  (let
    (
      (attempt-id (+ (var-get attempt-nonce) u1))
      (route-data (unwrap! (map-get? routes route-id) err-not-found))
      (rating-data (unwrap! (map-get? route-ratings route-id) err-not-found))
      (member-data (get-member-stats tx-sender))
    )
    (asserts! (get active route-data) err-route-inactive)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-input)
    (asserts! (<= perceived-difficulty u17) err-invalid-input)
    (asserts! (> attempts-count u0) err-invalid-input)
    
    ;; Record attempt
    (map-set route-attempts attempt-id
      {
        route-id: route-id,
        member-wallet: tx-sender,
        timestamp: block-height,
        success: success,
        attempts-count: attempts-count,
        rating: rating
      }
    )
    
    ;; Update route statistics
    (map-set routes route-id
      (merge route-data 
        {
          total-attempts: (+ (get total-attempts route-data) u1),
          successful-attempts: (if success (+ (get successful-attempts route-data) u1) (get successful-attempts route-data))
        }
      )
    )
    
    ;; Update route ratings
    (map-set route-ratings route-id
      (merge rating-data
        {
          total-ratings: (+ (get total-ratings rating-data) u1),
          rating-sum: (+ (get rating-sum rating-data) rating),
          feedback-count: (+ (get feedback-count rating-data) u1),
          perceived-difficulty-sum: (+ (get perceived-difficulty-sum rating-data) perceived-difficulty)
        }
      )
    )
    
    ;; Update member stats
    (map-set member-stats tx-sender
      {
        total-attempts: (+ (get total-attempts member-data) u1),
        successful-climbs: (if success (+ (get successful-climbs member-data) u1) (get successful-climbs member-data)),
        highest-grade-completed: (if (and success (> (get initial-grade route-data) (get highest-grade-completed member-data)))
          (get initial-grade route-data)
          (get highest-grade-completed member-data)
        ),
        routes-rated: (+ (get routes-rated member-data) u1)
      }
    )
    
    (var-set attempt-nonce attempt-id)
    (ok attempt-id)
  )
)

;; Update route grade based on consensus
(define-public (update-route-grade (route-id uint))
  (let
    (
      (route-data (unwrap! (map-get? routes route-id) err-not-found))
      (setter-data (unwrap! (map-get? route-setters (get setter-id route-data)) err-not-found))
      (new-grade (unwrap! (calculate-consensus-grade route-id) err-insufficient-feedback))
    )
    (asserts! (is-eq (get wallet-address setter-data) tx-sender) err-unauthorized)
    (asserts! (get active route-data) err-route-inactive)
    
    (map-set routes route-id
      (merge route-data { consensus-grade: new-grade })
    )
    (ok new-grade)
  )
)

;; Schedule a route rotation session
(define-public (schedule-rotation
    (wall-location (string-ascii 30))
    (scheduled-block uint)
    (target-route-count uint))
  (let
    (
      (rotation-id (+ (var-get rotation-nonce) u1))
      (setter-id (unwrap! (map-get? setter-wallets tx-sender) err-unauthorized))
      (setter-data (unwrap! (map-get? route-setters setter-id) err-not-found))
    )
    (asserts! (get active setter-data) err-unauthorized)
    (asserts! (> scheduled-block block-height) err-invalid-input)
    (asserts! (> target-route-count u0) err-invalid-input)
    
    (map-set rotation-schedule rotation-id
      {
        setter-id: setter-id,
        wall-location: wall-location,
        scheduled-block: scheduled-block,
        target-route-count: target-route-count,
        completed: false,
        routes-retired: (list),
        routes-created: (list)
      }
    )
    (var-set rotation-nonce rotation-id)
    (ok rotation-id)
  )
)

;; Retire a route
(define-public (retire-route (route-id uint))
  (let
    (
      (route-data (unwrap! (map-get? routes route-id) err-not-found))
      (setter-data (unwrap! (map-get? route-setters (get setter-id route-data)) err-not-found))
    )
    (asserts! (is-eq (get wallet-address setter-data) tx-sender) err-unauthorized)
    
    (map-set routes route-id
      (merge route-data { active: false })
    )
    (ok true)
  )
)

;; Deactivate a setter (admin only)
(define-public (deactivate-setter (setter-id uint))
  (let
    (
      (setter-data (unwrap! (map-get? route-setters setter-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set route-setters setter-id
      (merge setter-data { active: false })
    )
    (ok true)
  )
)

;; Update minimum feedback count (admin only)
(define-public (set-min-feedback-count (new-count uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-count u0) err-invalid-input)
    (var-set min-feedback-count new-count)
    (ok true)
  )
)

;; Get route performance summary
(define-read-only (get-route-performance (route-id uint))
  (let
    (
      (route-data (unwrap! (map-get? routes route-id) err-not-found))
      (rating-data (unwrap! (map-get? route-ratings route-id) err-not-found))
      (success-rate (if (> (get total-attempts route-data) u0)
        (/ (* (get successful-attempts route-data) u100) (get total-attempts route-data))
        u0
      ))
      (avg-rating (if (> (get total-ratings rating-data) u0)
        (/ (get rating-sum rating-data) (get total-ratings rating-data))
        u0
      ))
    )
    (ok {
      route-id: route-id,
      total-attempts: (get total-attempts route-data),
      success-rate: success-rate,
      average-rating: avg-rating,
      feedback-count: (get feedback-count rating-data),
      active: (get active route-data)
    })
  )
)


;; title: route-setter-coordinator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

