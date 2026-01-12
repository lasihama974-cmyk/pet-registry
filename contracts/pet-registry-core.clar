;; Tokenized Animal Vaccination & Ownership Registry
;; A blockchain-based system for managing pet ownership and vaccination records

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-pet-not-found (err u101))
(define-constant err-pet-already-exists (err u102))
(define-constant err-invalid-transfer (err u103))
(define-constant err-vaccination-not-found (err u104))
(define-constant err-invalid-data (err u105))
(define-constant err-unauthorized-vet (err u106))

;; Data Variables
(define-data-var pet-id-nonce uint u0)
(define-data-var vaccination-id-nonce uint u0)
(define-data-var total-pets-registered uint u0)
(define-data-var total-vaccinations-recorded uint u0)

;; Pet registration data structure
(define-map pets
  { pet-id: uint }
  {
    owner: principal,
    pet-name: (string-ascii 50),
    species: (string-ascii 30),
    breed: (string-ascii 50),
    birth-date: uint,
    microchip-id: (string-ascii 50),
    registration-date: uint,
    is-active: bool
  }
)

;; Vaccination records
(define-map vaccinations
  { vaccination-id: uint }
  {
    pet-id: uint,
    vaccine-name: (string-ascii 50),
    vaccine-type: (string-ascii 30),
    administration-date: uint,
    veterinarian-license: (string-ascii 50),
    clinic-name: (string-ascii 100),
    batch-number: (string-ascii 50),
    expiration-date: uint,
    next-due-date: uint,
    notes: (string-ascii 200)
  }
)

;; Pet ownership history
(define-map ownership-history
  { pet-id: uint, transfer-index: uint }
  {
    previous-owner: principal,
    new-owner: principal,
    transfer-date: uint,
    transfer-reason: (string-ascii 100)
  }
)

;; Owner's pet list
(define-map owner-pets
  { owner: principal, index: uint }
  { pet-id: uint }
)

(define-map owner-pet-count
  { owner: principal }
  { count: uint }
)

;; Pet vaccination list
(define-map pet-vaccination-list
  { pet-id: uint, index: uint }
  { vaccination-id: uint }
)

(define-map pet-vaccination-count
  { pet-id: uint }
  { count: uint }
)

;; Authorized veterinarians
(define-map authorized-vets
  { vet-principal: principal }
  { 
    license-number: (string-ascii 50),
    clinic-name: (string-ascii 100),
    is-active: bool
  }
)

;; Transfer history count per pet
(define-map pet-transfer-count
  { pet-id: uint }
  { count: uint }
)

;; Read-only functions

(define-read-only (get-pet-details (pet-id uint))
  (map-get? pets { pet-id: pet-id })
)

(define-read-only (get-vaccination-record (vaccination-id uint))
  (map-get? vaccinations { vaccination-id: vaccination-id })
)

(define-read-only (get-pet-owner (pet-id uint))
  (match (map-get? pets { pet-id: pet-id })
    pet-data (ok (get owner pet-data))
    err-pet-not-found
  )
)

(define-read-only (get-owner-pet-count (owner principal))
  (default-to { count: u0 } (map-get? owner-pet-count { owner: owner }))
)

(define-read-only (get-owner-pet-by-index (owner principal) (index uint))
  (map-get? owner-pets { owner: owner, index: index })
)

(define-read-only (get-pet-vaccination-count (pet-id uint))
  (default-to { count: u0 } (map-get? pet-vaccination-count { pet-id: pet-id }))
)

(define-read-only (get-pet-vaccination-by-index (pet-id uint) (index uint))
  (map-get? pet-vaccination-list { pet-id: pet-id, index: index })
)

(define-read-only (get-ownership-history (pet-id uint) (transfer-index uint))
  (map-get? ownership-history { pet-id: pet-id, transfer-index: transfer-index })
)

(define-read-only (get-transfer-count (pet-id uint))
  (default-to { count: u0 } (map-get? pet-transfer-count { pet-id: pet-id }))
)

(define-read-only (get-total-pets)
  (var-get total-pets-registered)
)

(define-read-only (get-total-vaccinations)
  (var-get total-vaccinations-recorded)
)

(define-read-only (is-authorized-vet (vet-address principal))
  (match (map-get? authorized-vets { vet-principal: vet-address })
    vet-data (get is-active vet-data)
    false
  )
)

(define-read-only (get-vet-details (vet-address principal))
  (map-get? authorized-vets { vet-principal: vet-address })
)

(define-read-only (check-pet-exists (pet-id uint))
  (is-some (map-get? pets { pet-id: pet-id }))
)

;; Private functions

(define-private (is-pet-owner (pet-id uint) (caller principal))
  (match (map-get? pets { pet-id: pet-id })
    pet-data (is-eq (get owner pet-data) caller)
    false
  )
)

(define-private (add-pet-to-owner (owner principal) (pet-id uint))
  (let
    (
      (current-count (get count (get-owner-pet-count owner)))
    )
    (begin
      (map-set owner-pets 
        { owner: owner, index: current-count }
        { pet-id: pet-id }
      )
      (map-set owner-pet-count
        { owner: owner }
        { count: (+ current-count u1) }
      )
      true
    )
  )
)

(define-private (add-vaccination-to-pet (pet-id uint) (vaccination-id uint))
  (let
    (
      (current-count (get count (get-pet-vaccination-count pet-id)))
    )
    (begin
      (map-set pet-vaccination-list
        { pet-id: pet-id, index: current-count }
        { vaccination-id: vaccination-id }
      )
      (map-set pet-vaccination-count
        { pet-id: pet-id }
        { count: (+ current-count u1) }
      )
      true
    )
  )
)

(define-private (record-ownership-transfer (pet-id uint) (previous-owner principal) (new-owner principal) (reason (string-ascii 100)))
  (let
    (
      (transfer-count (get count (get-transfer-count pet-id)))
    )
    (begin
      (map-set ownership-history
        { pet-id: pet-id, transfer-index: transfer-count }
        {
          previous-owner: previous-owner,
          new-owner: new-owner,
          transfer-date: stacks-block-height,
          transfer-reason: reason
        }
      )
      (map-set pet-transfer-count
        { pet-id: pet-id }
        { count: (+ transfer-count u1) }
      )
      true
    )
  )
)

;; Public functions

(define-public (register-pet 
  (pet-name (string-ascii 50))
  (species (string-ascii 30))
  (breed (string-ascii 50))
  (birth-date uint)
  (microchip-id (string-ascii 50))
)
  (let
    (
      (new-pet-id (+ (var-get pet-id-nonce) u1))
    )
    (asserts! (> (len pet-name) u0) err-invalid-data)
    (asserts! (> (len species) u0) err-invalid-data)
    (asserts! (> birth-date u0) err-invalid-data)
    
    (map-set pets
      { pet-id: new-pet-id }
      {
        owner: tx-sender,
        pet-name: pet-name,
        species: species,
        breed: breed,
        birth-date: birth-date,
        microchip-id: microchip-id,
        registration-date: stacks-block-height,
        is-active: true
      }
    )
    
    (var-set pet-id-nonce new-pet-id)
    (var-set total-pets-registered (+ (var-get total-pets-registered) u1))
    (add-pet-to-owner tx-sender new-pet-id)
    
    (ok new-pet-id)
  )
)

(define-public (record-vaccination
  (pet-id uint)
  (vaccine-name (string-ascii 50))
  (vaccine-type (string-ascii 30))
  (administration-date uint)
  (veterinarian-license (string-ascii 50))
  (clinic-name (string-ascii 100))
  (batch-number (string-ascii 50))
  (expiration-date uint)
  (next-due-date uint)
  (notes (string-ascii 200))
)
  (let
    (
      (new-vaccination-id (+ (var-get vaccination-id-nonce) u1))
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-pet-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner pet-data)) (is-authorized-vet tx-sender)) err-not-authorized)
    (asserts! (> (len vaccine-name) u0) err-invalid-data)
    (asserts! (> administration-date u0) err-invalid-data)
    
    (map-set vaccinations
      { vaccination-id: new-vaccination-id }
      {
        pet-id: pet-id,
        vaccine-name: vaccine-name,
        vaccine-type: vaccine-type,
        administration-date: administration-date,
        veterinarian-license: veterinarian-license,
        clinic-name: clinic-name,
        batch-number: batch-number,
        expiration-date: expiration-date,
        next-due-date: next-due-date,
        notes: notes
      }
    )
    
    (var-set vaccination-id-nonce new-vaccination-id)
    (var-set total-vaccinations-recorded (+ (var-get total-vaccinations-recorded) u1))
    (add-vaccination-to-pet pet-id new-vaccination-id)
    
    (ok new-vaccination-id)
  )
)

(define-public (transfer-pet-ownership
  (pet-id uint)
  (new-owner principal)
  (reason (string-ascii 100))
)
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-pet-not-found))
      (current-owner (get owner pet-data))
    )
    (asserts! (is-eq tx-sender current-owner) err-not-authorized)
    (asserts! (not (is-eq current-owner new-owner)) err-invalid-transfer)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { owner: new-owner })
    )
    
    (add-pet-to-owner new-owner pet-id)
    (record-ownership-transfer pet-id current-owner new-owner reason)
    
    (ok true)
  )
)

(define-public (authorize-veterinarian
  (vet-address principal)
  (license-number (string-ascii 50))
  (clinic-name (string-ascii 100))
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (asserts! (> (len license-number) u0) err-invalid-data)
    
    (map-set authorized-vets
      { vet-principal: vet-address }
      {
        license-number: license-number,
        clinic-name: clinic-name,
        is-active: true
      }
    )
    
    (ok true)
  )
)

(define-public (deactivate-veterinarian (vet-address principal))
  (let
    (
      (vet-data (unwrap! (map-get? authorized-vets { vet-principal: vet-address }) err-unauthorized-vet))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    
    (map-set authorized-vets
      { vet-principal: vet-address }
      (merge vet-data { is-active: false })
    )
    
    (ok true)
  )
)

(define-public (update-pet-status (pet-id uint) (is-active bool))
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-pet-not-found))
    )
    (asserts! (is-eq tx-sender (get owner pet-data)) err-not-authorized)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { is-active: is-active })
    )
    
    (ok true)
  )
)

(define-public (update-pet-microchip
  (pet-id uint)
  (new-microchip-id (string-ascii 50))
)
  (let
    (
      (pet-data (unwrap! (map-get? pets { pet-id: pet-id }) err-pet-not-found))
    )
    (asserts! (is-eq tx-sender (get owner pet-data)) err-not-authorized)
    (asserts! (> (len new-microchip-id) u0) err-invalid-data)
    
    (map-set pets
      { pet-id: pet-id }
      (merge pet-data { microchip-id: new-microchip-id })
    )
    
    (ok true)
  )
)

;; title: pet-registry-core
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

