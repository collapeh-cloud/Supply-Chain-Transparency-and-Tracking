(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-participant (err u105))

(define-map products
  { product-id: uint }
  {
    name: (string-ascii 100),
    manufacturer: principal,
    created-at: uint,
    current-location: (string-ascii 100),
    current-holder: principal,
    status: (string-ascii 20)
  }
)

(define-map product-history
  { product-id: uint, checkpoint-id: uint }
  {
    location: (string-ascii 100),
    handler: principal,
    timestamp: uint,
    status: (string-ascii 20),
    notes: (string-ascii 200)
  }
)

(define-map authorized-participants
  { participant: principal }
  { role: (string-ascii 50), active: bool }
)

(define-map product-checkpoints
  { product-id: uint }
  { checkpoint-count: uint }
)

(define-data-var product-counter uint u0)

(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-checkpoint (product-id uint) (checkpoint-id uint))
  (map-get? product-history { product-id: product-id, checkpoint-id: checkpoint-id })
)

(define-read-only (get-checkpoint-count (product-id uint))
  (default-to { checkpoint-count: u0 } (map-get? product-checkpoints { product-id: product-id }))
)

(define-read-only (get-participant (participant principal))
  (map-get? authorized-participants { participant: participant })
)

(define-read-only (is-participant-authorized (participant principal))
  (match (map-get? authorized-participants { participant: participant })
    participant-data (get active participant-data)
    false
  )
)

(define-read-only (get-product-count)
  (var-get product-counter)
)

(define-public (add-participant (participant principal) (role (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? authorized-participants { participant: participant })) err-already-exists)
    (ok (map-set authorized-participants
      { participant: participant }
      { role: role, active: true }
    ))
  )
)

(define-public (deactivate-participant (participant principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? authorized-participants { participant: participant })
      participant-data
        (ok (map-set authorized-participants
          { participant: participant }
          { role: (get role participant-data), active: false }
        ))
      err-not-found
    )
  )
)

(define-public (reactivate-participant (participant principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? authorized-participants { participant: participant })
      participant-data
        (ok (map-set authorized-participants
          { participant: participant }
          { role: (get role participant-data), active: true }
        ))
      err-not-found
    )
  )
)

(define-public (register-product 
  (name (string-ascii 100))
  (initial-location (string-ascii 100))
  (status (string-ascii 20))
)
  (let
    (
      (new-product-id (+ (var-get product-counter) u1))
      (current-block stacks-block-height)
    )
    (asserts! (is-participant-authorized tx-sender) err-unauthorized)
    (var-set product-counter new-product-id)
    (map-set products
      { product-id: new-product-id }
      {
        name: name,
        manufacturer: tx-sender,
        created-at: current-block,
        current-location: initial-location,
        current-holder: tx-sender,
        status: status
      }
    )
    (map-set product-checkpoints
      { product-id: new-product-id }
      { checkpoint-count: u0 }
    )
    (ok new-product-id)
  )
)

(define-public (add-checkpoint
  (product-id uint)
  (location (string-ascii 100))
  (status (string-ascii 20))
  (notes (string-ascii 200))
)
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
      (checkpoint-data (get-checkpoint-count product-id))
      (new-checkpoint-id (+ (get checkpoint-count checkpoint-data) u1))
      (current-block stacks-block-height)
    )
    (asserts! (is-participant-authorized tx-sender) err-unauthorized)
    (map-set product-history
      { product-id: product-id, checkpoint-id: new-checkpoint-id }
      {
        location: location,
        handler: tx-sender,
        timestamp: current-block,
        status: status,
        notes: notes
      }
    )
    (map-set product-checkpoints
      { product-id: product-id }
      { checkpoint-count: new-checkpoint-id }
    )
    (ok new-checkpoint-id)
  )
)

(define-public (transfer-product
  (product-id uint)
  (new-holder principal)
  (new-location (string-ascii 100))
  (status (string-ascii 20))
  (notes (string-ascii 200))
)
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
      (checkpoint-data (get-checkpoint-count product-id))
      (new-checkpoint-id (+ (get checkpoint-count checkpoint-data) u1))
      (current-block stacks-block-height)
    )
    (asserts! (is-participant-authorized tx-sender) err-unauthorized)
    (asserts! (is-participant-authorized new-holder) err-invalid-participant)
    (asserts! (is-eq (get current-holder product) tx-sender) err-unauthorized)
    (map-set products
      { product-id: product-id }
      (merge product {
        current-location: new-location,
        current-holder: new-holder,
        status: status
      })
    )
    (map-set product-history
      { product-id: product-id, checkpoint-id: new-checkpoint-id }
      {
        location: new-location,
        handler: tx-sender,
        timestamp: current-block,
        status: status,
        notes: notes
      }
    )
    (map-set product-checkpoints
      { product-id: product-id }
      { checkpoint-count: new-checkpoint-id }
    )
    (ok new-checkpoint-id)
  )
)

(define-public (update-product-status
  (product-id uint)
  (new-status (string-ascii 20))
  (notes (string-ascii 200))
)
  (let
    (
      (product (unwrap! (map-get? products { product-id: product-id }) err-not-found))
      (checkpoint-data (get-checkpoint-count product-id))
      (new-checkpoint-id (+ (get checkpoint-count checkpoint-data) u1))
      (current-block stacks-block-height)
    )
    (asserts! (is-participant-authorized tx-sender) err-unauthorized)
    (map-set products
      { product-id: product-id }
      (merge product { status: new-status })
    )
    (map-set product-history
      { product-id: product-id, checkpoint-id: new-checkpoint-id }
      {
        location: (get current-location product),
        handler: tx-sender,
        timestamp: current-block,
        status: new-status,
        notes: notes
      }
    )
    (map-set product-checkpoints
      { product-id: product-id }
      { checkpoint-count: new-checkpoint-id }
    )
    (ok new-checkpoint-id)
  )
)

;; title: Supply-Chain-Transparency-and-Tracking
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

