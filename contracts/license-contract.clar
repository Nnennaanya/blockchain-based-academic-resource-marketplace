;; title: license-contract
;; version: 1.0.0
;; summary: Smart contract to handle access rights and royalty distribution
;; description: Manages license purchases, grants, royalty payments, and access verification

;; Error codes
(define-constant err-owner-only (err u400))
(define-constant err-not-found (err u401))
(define-constant err-unauthorized (err u402))
(define-constant err-invalid-amount (err u403))
(define-constant err-insufficient-payment (err u404))
(define-constant err-transfer-failed (err u405))
(define-constant err-expired-license (err u406))
(define-constant err-already-licensed (err u407))
(define-constant err-owner-already-set (err u408))

;; License types
(define-constant license-view-only "view-only")
(define-constant license-download "download")
(define-constant license-redistribute "redistribute")
(define-constant license-commercial "commercial")

;; Royalty constants
(define-constant platform-fee-percentage u5)
(define-constant basis-points u10000)

;; Data Variables
(define-data-var owner (optional principal) none)
(define-data-var license-counter uint u0)
(define-data-var total-licenses uint u0)
(define-data-var total-royalties-paid uint u0)

;; Data Maps
(define-map licenses
  { license-id: uint }
  {
    resource-id: uint,
    licensee: principal,
    license-type: (string-ascii 50),
    price-paid: uint,
    purchased-at: uint,
    expires-at: (optional uint),
    active: bool
  }
)

(define-map user-licenses
  { licensee: principal, resource-id: uint }
  { license-id: uint, active: bool }
)

(define-map resource-pricing
  { resource-id: uint, license-type: (string-ascii 50) }
  { price: uint, duration: (optional uint) }
)

(define-map royalty-recipients
  { resource-id: uint, recipient: principal }
  { share-percentage: uint, total-earned: uint }
)

(define-map resource-revenue
  { resource-id: uint }
  { total-revenue: uint, license-count: uint }
)

(define-map platform-revenue
  { key: (string-ascii 10) }
  { total-collected: uint }
)

;; Private Functions
(define-private (is-contract-owner)
  (match (var-get owner)
    owner-p (is-eq tx-sender owner-p)
    false
  )
)

(define-private (calculate-platform-fee (amount uint))
  (/ (* amount platform-fee-percentage) u100)
)

(define-private (calculate-royalty (amount uint) (percentage uint))
  (/ (* amount percentage) u100)
)

;; Public Functions

;; One-time owner setup
(define-public (set-owner (new-owner principal))
  (begin
    (asserts! (is-none (var-get owner)) err-owner-already-set)
    (var-set owner (some new-owner))
    (ok true)
  )
)

;; Set pricing for resource and license type
(define-public (set-license-pricing 
    (resource-id uint) 
    (license-type (string-ascii 50)) 
    (price uint)
    (duration (optional uint)))
  (begin
    ;; In production, add resource owner check
    (asserts! (> price u0) err-invalid-amount)
    
    (map-set resource-pricing
      { resource-id: resource-id, license-type: license-type }
      { price: price, duration: duration }
    )
    (ok true)
  )
)

;; Purchase a license
(define-public (purchase-license (resource-id uint) (license-type (string-ascii 50)))
  (let
    (
      (licensee tx-sender)
      (pricing (unwrap! (map-get? resource-pricing { resource-id: resource-id, license-type: license-type }) err-not-found))
      (price (get price pricing))
      (duration (get duration pricing))
      (new-license-id (+ (var-get license-counter) u1))
      (existing-license (map-get? user-licenses { licensee: licensee, resource-id: resource-id }))
      (resource-rev (default-to { total-revenue: u0, license-count: u0 } (map-get? resource-revenue { resource-id: resource-id })))
    )
    ;; Check if already licensed
    (asserts! (is-none existing-license) err-already-licensed)
    
    ;; Transfer payment to contract
    (unwrap! (stx-transfer? price tx-sender (as-contract tx-sender)) err-transfer-failed)
    
    ;; Create license
    (map-set licenses
      { license-id: new-license-id }
      {
        resource-id: resource-id,
        licensee: licensee,
        license-type: license-type,
        price-paid: price,
        purchased-at: new-license-id,
        expires-at: duration,
        active: true
      }
    )
    
    ;; Map user to license
    (map-set user-licenses
      { licensee: licensee, resource-id: resource-id }
      { license-id: new-license-id, active: true }
    )
    
    ;; Update resource revenue
    (map-set resource-revenue
      { resource-id: resource-id }
      { 
        total-revenue: (+ (get total-revenue resource-rev) price),
        license-count: (+ (get license-count resource-rev) u1)
      }
    )
    
    ;; Update counters
    (var-set license-counter new-license-id)
    (var-set total-licenses (+ (var-get total-licenses) u1))
    
    (ok new-license-id)
  )
)

;; Grant free license (resource owner or admin)
(define-public (grant-license 
    (resource-id uint) 
    (licensee principal) 
    (license-type (string-ascii 50))
    (duration (optional uint)))
  (let
    (
      (new-license-id (+ (var-get license-counter) u1))
      (existing-license (map-get? user-licenses { licensee: licensee, resource-id: resource-id }))
    )
    ;; In production, check if caller is resource owner or admin
    (asserts! (is-none existing-license) err-already-licensed)
    
    ;; Create license
    (map-set licenses
      { license-id: new-license-id }
      {
        resource-id: resource-id,
        licensee: licensee,
        license-type: license-type,
        price-paid: u0,
        purchased-at: new-license-id,
        expires-at: duration,
        active: true
      }
    )
    
    ;; Map user to license
    (map-set user-licenses
      { licensee: licensee, resource-id: resource-id }
      { license-id: new-license-id, active: true }
    )
    
    ;; Update counters
    (var-set license-counter new-license-id)
    (var-set total-licenses (+ (var-get total-licenses) u1))
    
    (ok new-license-id)
  )
)

;; Set royalty recipient for resource
(define-public (set-royalty-recipient 
    (resource-id uint) 
    (recipient principal) 
    (share-percentage uint))
  (begin
    ;; In production, verify caller is resource owner
    (asserts! (<= share-percentage u100) err-invalid-amount)
    
    (map-set royalty-recipients
      { resource-id: resource-id, recipient: recipient }
      { share-percentage: share-percentage, total-earned: u0 }
    )
    (ok true)
  )
)

;; Distribute royalties from resource revenue
(define-public (distribute-royalty (resource-id uint) (recipient principal))
  (let
    (
      (revenue-data (unwrap! (map-get? resource-revenue { resource-id: resource-id }) err-not-found))
      (royalty-data (unwrap! (map-get? royalty-recipients { resource-id: resource-id, recipient: recipient }) err-not-found))
      (total-revenue (get total-revenue revenue-data))
      (share-percentage (get share-percentage royalty-data))
      (platform-fee (calculate-platform-fee total-revenue))
      (distributable-amount (- total-revenue platform-fee))
      (royalty-amount (calculate-royalty distributable-amount share-percentage))
      (platform-data (default-to { total-collected: u0 } (map-get? platform-revenue { key: "platform" })))
    )
    (asserts! (> royalty-amount u0) err-invalid-amount)
    
    ;; Transfer royalty to recipient
    (unwrap! (as-contract (stx-transfer? royalty-amount tx-sender recipient)) err-transfer-failed)
    
    ;; Update recipient earnings
    (map-set royalty-recipients
      { resource-id: resource-id, recipient: recipient }
      (merge royalty-data { total-earned: (+ (get total-earned royalty-data) royalty-amount) })
    )
    
    ;; Update platform revenue
    (map-set platform-revenue
      { key: "platform" }
      { total-collected: (+ (get total-collected platform-data) platform-fee) }
    )
    
    ;; Reset resource revenue after distribution
    (map-set resource-revenue
      { resource-id: resource-id }
      (merge revenue-data { total-revenue: u0 })
    )
    
    (var-set total-royalties-paid (+ (var-get total-royalties-paid) royalty-amount))
    (ok royalty-amount)
  )
)

;; Revoke license
(define-public (revoke-license (license-id uint))
  (let
    (
      (license-data (unwrap! (map-get? licenses { license-id: license-id }) err-not-found))
      (resource-id (get resource-id license-data))
      (licensee (get licensee license-data))
    )
    ;; In production, verify caller is resource owner or admin
    
    (map-set licenses
      { license-id: license-id }
      (merge license-data { active: false })
    )
    
    (map-set user-licenses
      { licensee: licensee, resource-id: resource-id }
      { license-id: license-id, active: false }
    )
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-license (license-id uint))
  (ok (map-get? licenses { license-id: license-id }))
)

(define-read-only (get-user-license (licensee principal) (resource-id uint))
  (ok (map-get? user-licenses { licensee: licensee, resource-id: resource-id }))
)

(define-read-only (verify-license (licensee principal) (resource-id uint))
  (match (map-get? user-licenses { licensee: licensee, resource-id: resource-id })
    user-license (ok (get active user-license))
    (ok false)
  )
)

(define-read-only (get-license-pricing (resource-id uint) (license-type (string-ascii 50)))
  (ok (map-get? resource-pricing { resource-id: resource-id, license-type: license-type }))
)

(define-read-only (get-resource-revenue (resource-id uint))
  (ok (map-get? resource-revenue { resource-id: resource-id }))
)

(define-read-only (get-royalty-recipient (resource-id uint) (recipient principal))
  (ok (map-get? royalty-recipients { resource-id: resource-id, recipient: recipient }))
)

(define-read-only (get-total-licenses)
  (ok (var-get total-licenses))
)

(define-read-only (get-total-royalties-paid)
  (ok (var-get total-royalties-paid))
)

(define-read-only (get-platform-revenue)
  (ok (map-get? platform-revenue { key: "platform" }))
)

