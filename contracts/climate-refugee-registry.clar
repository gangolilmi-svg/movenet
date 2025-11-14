;; MoveNet - Blockchain Climate Refugee Registry
;; A decentralized system for documenting climate-induced displacement events
;; and providing verifiable records for displaced populations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-inactive-org (err u106))
(define-constant err-profile-exists (err u107))

;; Data Variables
(define-data-var event-counter uint u0)
(define-data-var profile-counter uint u0)
(define-data-var organization-counter uint u0)
(define-data-var total-displaced-count uint u0)

;; Data Maps

;; Displacement Event Structure
(define-map displacement-events
  { event-id: uint }
  {
    timestamp: uint,
    location: (string-ascii 100),
    region: (string-ascii 50),
    cause: (string-ascii 50),
    affected-population: uint,
    severity-level: uint,
    verified: bool,
    registered-by: principal,
    status: (string-ascii 20),
    verification-count: uint,
    last-updated: uint,
    latitude: int,
    longitude: int
  }
)

;; Refugee Profile Structure
(define-map refugee-profiles
  { profile-id: uint }
  {
    event-id: uint,
    anonymous-hash: (buff 32),
    registration-date: uint,
    verified: bool,
    verification-count: uint,
    last-updated: uint,
    registered-by: principal,
    verification-org: (optional principal),
    status: (string-ascii 20),
    family-size: uint
  }
)

;; Organization Registry
(define-map humanitarian-organizations
  { org-id: uint }
  {
    name: (string-ascii 100),
    principal-address: principal,
    authorization-level: uint,
    registration-date: uint,
    verified-events: uint,
    verified-profiles: uint,
    active: bool,
    org-type: (string-ascii 50),
    region-coverage: (string-ascii 100)
  }
)

;; Event Notes for additional documentation
(define-map event-notes
  { event-id: uint, note-index: uint }
  {
    note: (string-ascii 500),
    added-by: principal,
    timestamp: uint
  }
)

;; Event Note Counter
(define-map event-note-counters
  { event-id: uint }
  { count: uint }
)

;; Principal to Organization mapping
(define-map principal-to-org
  { principal-address: principal }
  { org-id: uint }
)

;; Profile lookup by hash
(define-map hash-to-profile
  { hash: (buff 32) }
  { profile-id: uint }
)

;; Event statistics by region
(define-map region-statistics
  { region: (string-ascii 50) }
  {
    total-events: uint,
    total-displaced: uint,
    verified-events: uint
  }
)

;; Event statistics by cause
(define-map cause-statistics
  { cause: (string-ascii 50) }
  {
    total-events: uint,
    total-displaced: uint,
    average-severity: uint
  }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-org (caller principal))
  (match (map-get? principal-to-org { principal-address: caller })
    org-data
      (match (map-get? humanitarian-organizations { org-id: (get org-id org-data) })
        org-info (get active org-info)
        false
      )
    false
  )
)

(define-private (update-region-stats (region (string-ascii 50)) (displaced uint) (verified bool))
  (let
    (
      (current-stats (default-to
        { total-events: u0, total-displaced: u0, verified-events: u0 }
        (map-get? region-statistics { region: region })
      ))
    )
    (map-set region-statistics
      { region: region }
      {
        total-events: (+ (get total-events current-stats) u1),
        total-displaced: (+ (get total-displaced current-stats) displaced),
        verified-events: (if verified (+ (get verified-events current-stats) u1) (get verified-events current-stats))
      }
    )
  )
)

(define-private (update-cause-stats (cause (string-ascii 50)) (displaced uint) (severity uint))
  (let
    (
      (current-stats (default-to
        { total-events: u0, total-displaced: u0, average-severity: u0 }
        (map-get? cause-statistics { cause: cause })
      ))
      (total-events (get total-events current-stats))
      (new-total-events (+ total-events u1))
      (current-avg (get average-severity current-stats))
      (new-avg (/ (+ (* current-avg total-events) severity) new-total-events))
    )
    (map-set cause-statistics
      { cause: cause }
      {
        total-events: new-total-events,
        total-displaced: (+ (get total-displaced current-stats) displaced),
        average-severity: new-avg
      }
    )
  )
)

;; Public Functions

;; Register a new displacement event
(define-public (register-displacement-event
    (location (string-ascii 100))
    (region (string-ascii 50))
    (cause (string-ascii 50))
    (affected-population uint)
    (severity-level uint)
    (latitude int)
    (longitude int)
  )
  (let
    (
      (new-event-id (+ (var-get event-counter) u1))
    )
    (asserts! (> affected-population u0) err-invalid-input)
    (asserts! (<= severity-level u10) err-invalid-input)
    
    (map-set displacement-events
      { event-id: new-event-id }
      {
        timestamp: stacks-block-height,
        location: location,
        region: region,
        cause: cause,
        affected-population: affected-population,
        severity-level: severity-level,
        verified: false,
        registered-by: tx-sender,
        status: "active",
        verification-count: u0,
        last-updated: stacks-block-height,
        latitude: latitude,
        longitude: longitude
      }
    )
    
    (var-set event-counter new-event-id)
    (var-set total-displaced-count (+ (var-get total-displaced-count) affected-population))
    (update-region-stats region affected-population false)
    (update-cause-stats cause affected-population severity-level)
    
    (ok new-event-id)
  )
)

;; Create a refugee profile linked to a displacement event
(define-public (create-refugee-profile
    (event-id uint)
    (anonymous-hash (buff 32))
    (family-size uint)
  )
  (let
    (
      (new-profile-id (+ (var-get profile-counter) u1))
    )
    (asserts! (is-some (map-get? displacement-events { event-id: event-id })) err-not-found)
    (asserts! (is-none (map-get? hash-to-profile { hash: anonymous-hash })) err-profile-exists)
    (asserts! (> family-size u0) err-invalid-input)
    
    (map-set refugee-profiles
      { profile-id: new-profile-id }
      {
        event-id: event-id,
        anonymous-hash: anonymous-hash,
        registration-date: stacks-block-height,
        verified: false,
        verification-count: u0,
        last-updated: stacks-block-height,
        registered-by: tx-sender,
        verification-org: none,
        status: "pending",
        family-size: family-size
      }
    )
    
    (map-set hash-to-profile
      { hash: anonymous-hash }
      { profile-id: new-profile-id }
    )
    
    (var-set profile-counter new-profile-id)
    (ok new-profile-id)
  )
)

;; Verify a displacement event (authorized organizations only)
(define-public (verify-event (event-id uint))
  (let
    (
      (event-data (unwrap! (map-get? displacement-events { event-id: event-id }) err-not-found))
      (org-data (unwrap! (map-get? principal-to-org { principal-address: tx-sender }) err-unauthorized))
      (org-info (unwrap! (map-get? humanitarian-organizations { org-id: (get org-id org-data) }) err-unauthorized))
    )
    (asserts! (get active org-info) err-inactive-org)
    
    (map-set displacement-events
      { event-id: event-id }
      (merge event-data {
        verified: true,
        verification-count: (+ (get verification-count event-data) u1),
        last-updated: stacks-block-height
      })
    )
    
    (map-set humanitarian-organizations
      { org-id: (get org-id org-data) }
      (merge org-info {
        verified-events: (+ (get verified-events org-info) u1)
      })
    )
    
    (update-region-stats (get region event-data) u0 true)
    (ok true)
  )
)

;; Verify a refugee profile (authorized organizations only)
(define-public (verify-profile (profile-id uint))
  (let
    (
      (profile-data (unwrap! (map-get? refugee-profiles { profile-id: profile-id }) err-not-found))
      (org-data (unwrap! (map-get? principal-to-org { principal-address: tx-sender }) err-unauthorized))
      (org-info (unwrap! (map-get? humanitarian-organizations { org-id: (get org-id org-data) }) err-unauthorized))
    )
    (asserts! (get active org-info) err-inactive-org)
    
    (map-set refugee-profiles
      { profile-id: profile-id }
      (merge profile-data {
        verified: true,
        verification-count: (+ (get verification-count profile-data) u1),
        verification-org: (some tx-sender),
        status: "verified",
        last-updated: stacks-block-height
      })
    )
    
    (map-set humanitarian-organizations
      { org-id: (get org-id org-data) }
      (merge org-info {
        verified-profiles: (+ (get verified-profiles org-info) u1)
      })
    )
    
    (ok true)
  )
)

;; Register a humanitarian organization (contract owner only)
(define-public (register-organization
    (name (string-ascii 100))
    (principal-address principal)
    (authorization-level uint)
    (org-type (string-ascii 50))
    (region-coverage (string-ascii 100))
  )
  (let
    (
      (new-org-id (+ (var-get organization-counter) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (map-get? principal-to-org { principal-address: principal-address })) err-already-exists)
    
    (map-set humanitarian-organizations
      { org-id: new-org-id }
      {
        name: name,
        principal-address: principal-address,
        authorization-level: authorization-level,
        registration-date: stacks-block-height,
        verified-events: u0,
        verified-profiles: u0,
        active: true,
        org-type: org-type,
        region-coverage: region-coverage
      }
    )
    
    (map-set principal-to-org
      { principal-address: principal-address }
      { org-id: new-org-id }
    )
    
    (var-set organization-counter new-org-id)
    (ok new-org-id)
  )
)

;; Update event status
(define-public (update-event-status (event-id uint) (new-status (string-ascii 20)))
  (let
    (
      (event-data (unwrap! (map-get? displacement-events { event-id: event-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get registered-by event-data)) (is-authorized-org tx-sender)) err-unauthorized)
    
    (map-set displacement-events
      { event-id: event-id }
      (merge event-data {
        status: new-status,
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Add a note to a displacement event
(define-public (add-event-note (event-id uint) (note (string-ascii 500)))
  (let
    (
      (event-data (unwrap! (map-get? displacement-events { event-id: event-id }) err-not-found))
      (note-count-data (default-to { count: u0 } (map-get? event-note-counters { event-id: event-id })))
      (new-note-index (+ (get count note-count-data) u1))
    )
    (asserts! (is-authorized-org tx-sender) err-unauthorized)
    
    (map-set event-notes
      { event-id: event-id, note-index: new-note-index }
      {
        note: note,
        added-by: tx-sender,
        timestamp: stacks-block-height
      }
    )
    
    (map-set event-note-counters
      { event-id: event-id }
      { count: new-note-index }
    )
    
    (ok new-note-index)
  )
)

;; Deactivate an organization (contract owner only)
(define-public (deactivate-organization (org-id uint))
  (let
    (
      (org-info (unwrap! (map-get? humanitarian-organizations { org-id: org-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set humanitarian-organizations
      { org-id: org-id }
      (merge org-info { active: false })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get event details
(define-read-only (get-event-details (event-id uint))
  (ok (unwrap! (map-get? displacement-events { event-id: event-id }) err-not-found))
)

;; Get refugee profile
(define-read-only (get-refugee-profile (profile-id uint))
  (ok (unwrap! (map-get? refugee-profiles { profile-id: profile-id }) err-not-found))
)

;; Get profile by hash
(define-read-only (get-profile-by-hash (hash (buff 32)))
  (let
    (
      (profile-lookup (unwrap! (map-get? hash-to-profile { hash: hash }) err-not-found))
    )
    (ok (unwrap! (map-get? refugee-profiles { profile-id: (get profile-id profile-lookup) }) err-not-found))
  )
)

;; Get organization info
(define-read-only (get-organization-info (org-id uint))
  (ok (unwrap! (map-get? humanitarian-organizations { org-id: org-id }) err-not-found))
)

;; Get organization by principal
(define-read-only (get-organization-by-principal (principal-address principal))
  (let
    (
      (org-data (unwrap! (map-get? principal-to-org { principal-address: principal-address }) err-not-found))
    )
    (ok (unwrap! (map-get? humanitarian-organizations { org-id: (get org-id org-data) }) err-not-found))
  )
)

;; Check if event is verified
(define-read-only (check-event-verification (event-id uint))
  (let
    (
      (event-data (unwrap! (map-get? displacement-events { event-id: event-id }) err-not-found))
    )
    (ok (get verified event-data))
  )
)

;; Check if profile is verified
(define-read-only (check-profile-verification (profile-id uint))
  (let
    (
      (profile-data (unwrap! (map-get? refugee-profiles { profile-id: profile-id }) err-not-found))
    )
    (ok (get verified profile-data))
  )
)

;; Get total displaced count
(define-read-only (get-total-displaced-count)
  (ok (var-get total-displaced-count))
)

;; Get event counter
(define-read-only (get-event-counter)
  (ok (var-get event-counter))
)

;; Get profile counter
(define-read-only (get-profile-counter)
  (ok (var-get profile-counter))
)

;; Get organization counter
(define-read-only (get-organization-counter)
  (ok (var-get organization-counter))
)

;; Get region statistics
(define-read-only (get-region-statistics (region (string-ascii 50)))
  (ok (unwrap! (map-get? region-statistics { region: region }) err-not-found))
)

;; Get cause statistics
(define-read-only (get-cause-statistics (cause (string-ascii 50)))
  (ok (unwrap! (map-get? cause-statistics { cause: cause }) err-not-found))
)

;; Get event note
(define-read-only (get-event-note (event-id uint) (note-index uint))
  (ok (unwrap! (map-get? event-notes { event-id: event-id, note-index: note-index }) err-not-found))
)

;; Get event note count
(define-read-only (get-event-note-count (event-id uint))
  (let
    (
      (note-count-data (default-to { count: u0 } (map-get? event-note-counters { event-id: event-id })))
    )
    (ok (get count note-count-data))
  )
)

;; Check if principal is authorized organization
(define-read-only (is-authorized-organization (principal-address principal))
  (ok (is-authorized-org principal-address))
)

