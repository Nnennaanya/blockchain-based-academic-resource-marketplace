;; title: resource-registry
;; version: 1.0.0
;; summary: Smart contract to register and tokenize research papers or course materials
;; description: Manages resource registration, metadata, ownership, and access control

;; Error codes
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-unauthorized (err u302))
(define-constant err-invalid-data (err u303))
(define-constant err-already-exists (err u304))
(define-constant err-owner-already-set (err u305))
(define-constant err-not-active (err u306))

;; Resource categories
(define-constant category-research-paper "research-paper")
(define-constant category-course-material "course-material")
(define-constant category-dataset "dataset")
(define-constant category-textbook "textbook")

;; Data Variables
(define-data-var owner (optional principal) none)
(define-data-var resource-counter uint u0)
(define-data-var total-resources uint u0)

;; Data Maps
(define-map resources
  { resource-id: uint }
  {
    title: (string-ascii 200),
    creator: principal,
    category: (string-ascii 50),
    description: (string-ascii 500),
    content-hash: (string-ascii 64),
    price: uint,
    created-at: uint,
    updated-at: uint,
    active: bool,
    downloads: uint
  }
)

(define-map resource-ownership
  { resource-id: uint }
  { owner: principal, institution: (optional (string-ascii 100)) }
)

(define-map creator-resources
  { creator: principal }
  { resource-count: uint, total-revenue: uint }
)

(define-map resource-metadata
  { resource-id: uint }
  {
    authors: (string-ascii 300),
    publication-date: (optional uint),
    doi: (optional (string-ascii 100)),
    version: uint,
    keywords: (string-ascii 200)
  }
)

(define-map resource-collaborators
  { resource-id: uint, collaborator: principal }
  { role: (string-ascii 50), royalty-share: uint }
)

(define-map approved-curators
  { curator: principal }
  { authorized: bool }
)

;; Private Functions
(define-private (is-contract-owner)
  (match (var-get owner)
    owner-p (is-eq tx-sender owner-p)
    false
  )
)

(define-private (is-resource-owner (resource-id uint))
  (match (map-get? resource-ownership { resource-id: resource-id })
    ownership (is-eq tx-sender (get owner ownership))
    false
  )
)

(define-private (is-curator (curator principal))
  (default-to false (get authorized (map-get? approved-curators { curator: curator })))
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

;; Register a new resource
(define-public (register-resource 
    (title (string-ascii 200)) 
    (category (string-ascii 50)) 
    (description (string-ascii 500))
    (content-hash (string-ascii 64))
    (price uint))
  (let
    (
      (new-resource-id (+ (var-get resource-counter) u1))
      (creator tx-sender)
      (creator-stats (default-to { resource-count: u0, total-revenue: u0 } (map-get? creator-resources { creator: creator })))
    )
    (asserts! (> (len title) u0) err-invalid-data)
    (asserts! (> (len category) u0) err-invalid-data)
    (asserts! (> (len content-hash) u0) err-invalid-data)
    
    ;; Create resource
    (map-set resources
      { resource-id: new-resource-id }
      {
        title: title,
        creator: creator,
        category: category,
        description: description,
        content-hash: content-hash,
        price: price,
        created-at: new-resource-id,
        updated-at: new-resource-id,
        active: true,
        downloads: u0
      }
    )
    
    ;; Set ownership
    (map-set resource-ownership
      { resource-id: new-resource-id }
      { owner: creator, institution: none }
    )
    
    ;; Update creator stats
    (map-set creator-resources
      { creator: creator }
      { 
        resource-count: (+ (get resource-count creator-stats) u1),
        total-revenue: (get total-revenue creator-stats)
      }
    )
    
    ;; Update counters
    (var-set resource-counter new-resource-id)
    (var-set total-resources (+ (var-get total-resources) u1))
    
    (ok new-resource-id)
  )
)

;; Update resource metadata
(define-public (update-resource 
    (resource-id uint) 
    (title (string-ascii 200)) 
    (description (string-ascii 500))
    (price uint))
  (let
    (
      (resource-data (unwrap! (map-get? resources { resource-id: resource-id }) err-not-found))
    )
    (asserts! (is-resource-owner resource-id) err-unauthorized)
    (asserts! (get active resource-data) err-not-active)
    (asserts! (> (len title) u0) err-invalid-data)
    
    (map-set resources
      { resource-id: resource-id }
      (merge resource-data { 
        title: title, 
        description: description, 
        price: price,
        updated-at: (+ (var-get resource-counter) u1)
      })
    )
    (ok true)
  )
)

;; Set resource metadata
(define-public (set-metadata
    (resource-id uint)
    (authors (string-ascii 300))
    (publication-date (optional uint))
    (doi (optional (string-ascii 100)))
    (version uint)
    (keywords (string-ascii 200)))
  (begin
    (asserts! (is-resource-owner resource-id) err-unauthorized)
    
    (map-set resource-metadata
      { resource-id: resource-id }
      {
        authors: authors,
        publication-date: publication-date,
        doi: doi,
        version: version,
        keywords: keywords
      }
    )
    (ok true)
  )
)

;; Transfer resource ownership
(define-public (transfer-ownership (resource-id uint) (new-owner principal))
  (let
    (
      (ownership-data (unwrap! (map-get? resource-ownership { resource-id: resource-id }) err-not-found))
    )
    (asserts! (is-resource-owner resource-id) err-unauthorized)
    
    (map-set resource-ownership
      { resource-id: resource-id }
      (merge ownership-data { owner: new-owner })
    )
    (ok true)
  )
)

;; Add collaborator
(define-public (add-collaborator 
    (resource-id uint) 
    (collaborator principal) 
    (role (string-ascii 50))
    (royalty-share uint))
  (begin
    (asserts! (is-resource-owner resource-id) err-unauthorized)
    (asserts! (<= royalty-share u100) err-invalid-data)
    
    (map-set resource-collaborators
      { resource-id: resource-id, collaborator: collaborator }
      { role: role, royalty-share: royalty-share }
    )
    (ok true)
  )
)

;; Increment download counter
(define-public (record-download (resource-id uint))
  (let
    (
      (resource-data (unwrap! (map-get? resources { resource-id: resource-id }) err-not-found))
    )
    (asserts! (get active resource-data) err-not-active)
    
    (map-set resources
      { resource-id: resource-id }
      (merge resource-data { downloads: (+ (get downloads resource-data) u1) })
    )
    (ok true)
  )
)

;; Deactivate resource
(define-public (deactivate-resource (resource-id uint))
  (let
    (
      (resource-data (unwrap! (map-get? resources { resource-id: resource-id }) err-not-found))
    )
    (asserts! (is-resource-owner resource-id) err-unauthorized)
    
    (map-set resources
      { resource-id: resource-id }
      (merge resource-data { active: false })
    )
    (ok true)
  )
)

;; Add curator (owner only)
(define-public (add-curator (curator principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (map-set approved-curators
      { curator: curator }
      { authorized: true }
    )
    (ok true)
  )
)

;; Remove curator (owner only)
(define-public (remove-curator (curator principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (map-set approved-curators
      { curator: curator }
      { authorized: false }
    )
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-resource (resource-id uint))
  (ok (map-get? resources { resource-id: resource-id }))
)

(define-read-only (get-resource-ownership (resource-id uint))
  (ok (map-get? resource-ownership { resource-id: resource-id }))
)

(define-read-only (get-resource-metadata (resource-id uint))
  (ok (map-get? resource-metadata { resource-id: resource-id }))
)

(define-read-only (get-creator-stats (creator principal))
  (ok (map-get? creator-resources { creator: creator }))
)

(define-read-only (get-collaborator (resource-id uint) (collaborator principal))
  (ok (map-get? resource-collaborators { resource-id: resource-id, collaborator: collaborator }))
)

(define-read-only (get-total-resources)
  (ok (var-get total-resources))
)

(define-read-only (get-resource-counter)
  (ok (var-get resource-counter))
)

(define-read-only (is-curator-authorized (curator principal))
  (ok (is-curator curator))
)

