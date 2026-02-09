;; NGO Coalition Registry Smart Contract
;; A decentralized platform for NGOs to collaborate and share verified project data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-active (err u105))
(define-constant err-already-partner (err u106))
(define-constant err-not-partner (err u107))
(define-constant err-project-closed (err u108))
(define-constant err-invalid-status (err u109))

;; Data Variables
(define-data-var ngo-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var milestone-counter uint u0)
(define-data-var coalition-counter uint u0)

;; Data Maps

;; NGO Registry
(define-map ngos
  principal
  {
    ngo-id: uint,
    name: (string-ascii 100),
    description: (string-utf8 500),
    registration-block: uint,
    active: bool,
    projects-created: uint,
    projects-participated: uint,
    reputation-score: uint,
    verified: bool
  }
)

;; Project Registry
(define-map projects
  uint
  {
    project-id: uint,
    lead-ngo: principal,
    name: (string-ascii 100),
    description: (string-utf8 500),
    created-block: uint,
    status: (string-ascii 20),
    total-partners: uint,
    milestone-count: uint,
    resource-amount: uint,
    completed: bool,
    completion-block: (optional uint)
  }
)

;; Project Partners
(define-map project-partners
  { project-id: uint, partner: principal }
  {
    joined-block: uint,
    contribution-amount: uint,
    active: bool,
    approved: bool
  }
)

;; Coalition Partnerships
(define-map coalitions
  { ngo-one: principal, ngo-two: principal }
  {
    coalition-id: uint,
    established-block: uint,
    active: bool,
    shared-projects: uint
  }
)

;; Project Milestones
(define-map milestones
  uint
  {
    milestone-id: uint,
    project-id: uint,
    description: (string-utf8 500),
    recorded-by: principal,
    recorded-block: uint,
    verified: bool
  }
)

;; NGO Data Shares
(define-map data-shares
  { project-id: uint, data-hash: (buff 32) }
  {
    shared-by: principal,
    shared-block: uint,
    description: (string-utf8 200),
    accessible-to-partners: bool
  }
)

;; Resource Allocations
(define-map resource-allocations
  { project-id: uint, allocated-by: principal }
  {
    amount: uint,
    allocation-block: uint,
    description: (string-ascii 200)
  }
)

;; Read-only functions

(define-read-only (get-ngo (ngo-address principal))
  (ok (map-get? ngos ngo-address))
)

(define-read-only (get-project (project-id uint))
  (ok (map-get? projects project-id))
)

(define-read-only (get-project-partner (project-id uint) (partner principal))
  (ok (map-get? project-partners { project-id: project-id, partner: partner }))
)

(define-read-only (get-coalition (ngo-one principal) (ngo-two principal))
  (ok (map-get? coalitions { ngo-one: ngo-one, ngo-two: ngo-two }))
)

(define-read-only (get-milestone (milestone-id uint))
  (ok (map-get? milestones milestone-id))
)

(define-read-only (get-data-share (project-id uint) (data-hash (buff 32)))
  (ok (map-get? data-shares { project-id: project-id, data-hash: data-hash }))
)

(define-read-only (get-resource-allocation (project-id uint) (allocated-by principal))
  (ok (map-get? resource-allocations { project-id: project-id, allocated-by: allocated-by }))
)

(define-read-only (get-ngo-counter)
  (ok (var-get ngo-counter))
)

(define-read-only (get-project-counter)
  (ok (var-get project-counter))
)

(define-read-only (get-milestone-counter)
  (ok (var-get milestone-counter))
)

(define-read-only (is-ngo-registered (ngo-address principal))
  (ok (is-some (map-get? ngos ngo-address)))
)

(define-read-only (is-project-partner (project-id uint) (partner principal))
  (match (map-get? project-partners { project-id: project-id, partner: partner })
    partner-data (ok (get approved partner-data))
    (ok false)
  )
)

(define-read-only (is-coalition-active (ngo-one principal) (ngo-two principal))
  (match (map-get? coalitions { ngo-one: ngo-one, ngo-two: ngo-two })
    coalition-data (ok (get active coalition-data))
    (ok false)
  )
)

;; Public functions

;; Register a new NGO
(define-public (register-ngo (name (string-ascii 100)) (description (string-utf8 500)))
  (let
    (
      (caller tx-sender)
      (new-ngo-id (+ (var-get ngo-counter) u1))
    )
    (asserts! (is-none (map-get? ngos caller)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    
    (map-set ngos caller
      {
        ngo-id: new-ngo-id,
        name: name,
        description: description,
        registration-block: stacks-block-height,
        active: true,
        projects-created: u0,
        projects-participated: u0,
        reputation-score: u100,
        verified: false
      }
    )
    (var-set ngo-counter new-ngo-id)
    (ok new-ngo-id)
  )
)

;; Update NGO profile
(define-public (update-ngo-profile (name (string-ascii 100)) (description (string-utf8 500)))
  (let
    (
      (caller tx-sender)
      (ngo-data (unwrap! (map-get? ngos caller) err-not-found))
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (get active ngo-data) err-not-active)
    
    (map-set ngos caller
      (merge ngo-data { name: name, description: description })
    )
    (ok true)
  )
)

;; Deactivate NGO
(define-public (deactivate-ngo)
  (let
    (
      (caller tx-sender)
      (ngo-data (unwrap! (map-get? ngos caller) err-not-found))
    )
    (asserts! (get active ngo-data) err-not-active)
    
    (map-set ngos caller
      (merge ngo-data { active: false })
    )
    (ok true)
  )
)

;; Verify NGO (admin only)
(define-public (verify-ngo (ngo-address principal))
  (let
    (
      (ngo-data (unwrap! (map-get? ngos ngo-address) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set ngos ngo-address
      (merge ngo-data { verified: true })
    )
    (ok true)
  )
)

;; Create a new project
(define-public (create-project (name (string-ascii 100)) (description (string-utf8 500)))
  (let
    (
      (caller tx-sender)
      (ngo-data (unwrap! (map-get? ngos caller) err-not-found))
      (new-project-id (+ (var-get project-counter) u1))
    )
    (asserts! (get active ngo-data) err-not-active)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    
    (map-set projects new-project-id
      {
        project-id: new-project-id,
        lead-ngo: caller,
        name: name,
        description: description,
        created-block: stacks-block-height,
        status: "active",
        total-partners: u0,
        milestone-count: u0,
        resource-amount: u0,
        completed: false,
        completion-block: none
      }
    )
    
    (map-set ngos caller
      (merge ngo-data { projects-created: (+ (get projects-created ngo-data) u1) })
    )
    
    (var-set project-counter new-project-id)
    (ok new-project-id)
  )
)

;; Add a partner to a project
(define-public (add-project-partner (project-id uint) (partner principal))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (partner-ngo-data (unwrap! (map-get? ngos partner) err-not-found))
    )
    (asserts! (is-eq caller (get lead-ngo project-data)) err-unauthorized)
    (asserts! (not (get completed project-data)) err-project-closed)
    (asserts! (get active partner-ngo-data) err-not-active)
    (asserts! (is-none (map-get? project-partners { project-id: project-id, partner: partner })) err-already-partner)
    
    (map-set project-partners { project-id: project-id, partner: partner }
      {
        joined-block: stacks-block-height,
        contribution-amount: u0,
        active: true,
        approved: true
      }
    )
    
    (map-set projects project-id
      (merge project-data { total-partners: (+ (get total-partners project-data) u1) })
    )
    
    (map-set ngos partner
      (merge partner-ngo-data { projects-participated: (+ (get projects-participated partner-ngo-data) u1) })
    )
    
    (ok true)
  )
)

;; Remove a partner from a project
(define-public (remove-project-partner (project-id uint) (partner principal))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (partner-data (unwrap! (map-get? project-partners { project-id: project-id, partner: partner }) err-not-partner))
    )
    (asserts! (is-eq caller (get lead-ngo project-data)) err-unauthorized)
    (asserts! (not (get completed project-data)) err-project-closed)
    
    (map-set project-partners { project-id: project-id, partner: partner }
      (merge partner-data { active: false })
    )
    
    (ok true)
  )
)

;; Record a project milestone
(define-public (record-milestone (project-id uint) (description (string-utf8 500)))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (new-milestone-id (+ (var-get milestone-counter) u1))
      (is-lead (is-eq caller (get lead-ngo project-data)))
      (is-partner (is-some (map-get? project-partners { project-id: project-id, partner: caller })))
    )
    (asserts! (or is-lead is-partner) err-unauthorized)
    (asserts! (not (get completed project-data)) err-project-closed)
    (asserts! (> (len description) u0) err-invalid-input)
    
    (map-set milestones new-milestone-id
      {
        milestone-id: new-milestone-id,
        project-id: project-id,
        description: description,
        recorded-by: caller,
        recorded-block: stacks-block-height,
        verified: false
      }
    )
    
    (map-set projects project-id
      (merge project-data { milestone-count: (+ (get milestone-count project-data) u1) })
    )
    
    (var-set milestone-counter new-milestone-id)
    (ok new-milestone-id)
  )
)

;; Verify a milestone (lead NGO only)
(define-public (verify-milestone (milestone-id uint))
  (let
    (
      (caller tx-sender)
      (milestone-data (unwrap! (map-get? milestones milestone-id) err-not-found))
      (project-data (unwrap! (map-get? projects (get project-id milestone-data)) err-not-found))
    )
    (asserts! (is-eq caller (get lead-ngo project-data)) err-unauthorized)
    
    (map-set milestones milestone-id
      (merge milestone-data { verified: true })
    )
    (ok true)
  )
)

;; Complete a project
(define-public (complete-project (project-id uint))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (lead-ngo-data (unwrap! (map-get? ngos caller) err-not-found))
    )
    (asserts! (is-eq caller (get lead-ngo project-data)) err-unauthorized)
    (asserts! (not (get completed project-data)) err-project-closed)
    
    (map-set projects project-id
      (merge project-data 
        { 
          completed: true, 
          status: "completed",
          completion-block: (some stacks-block-height)
        }
      )
    )
    
    (map-set ngos caller
      (merge lead-ngo-data { reputation-score: (+ (get reputation-score lead-ngo-data) u10) })
    )
    
    (ok true)
  )
)

;; Establish coalition between two NGOs
(define-public (establish-coalition (partner-ngo principal))
  (let
    (
      (caller tx-sender)
      (caller-ngo-data (unwrap! (map-get? ngos caller) err-not-found))
      (partner-ngo-data (unwrap! (map-get? ngos partner-ngo) err-not-found))
      (new-coalition-id (+ (var-get coalition-counter) u1))
    )
    (asserts! (get active caller-ngo-data) err-not-active)
    (asserts! (get active partner-ngo-data) err-not-active)
    (asserts! (not (is-eq caller partner-ngo)) err-invalid-input)
    (asserts! (is-none (map-get? coalitions { ngo-one: caller, ngo-two: partner-ngo })) err-already-exists)
    (asserts! (is-none (map-get? coalitions { ngo-one: partner-ngo, ngo-two: caller })) err-already-exists)
    
    (map-set coalitions { ngo-one: caller, ngo-two: partner-ngo }
      {
        coalition-id: new-coalition-id,
        established-block: stacks-block-height,
        active: true,
        shared-projects: u0
      }
    )
    
    (var-set coalition-counter new-coalition-id)
    (ok new-coalition-id)
  )
)

;; Dissolve coalition
(define-public (dissolve-coalition (partner-ngo principal))
  (let
    (
      (caller tx-sender)
      (coalition-data-forward (map-get? coalitions { ngo-one: caller, ngo-two: partner-ngo }))
      (coalition-data-reverse (map-get? coalitions { ngo-one: partner-ngo, ngo-two: caller }))
    )
    (if (is-some coalition-data-forward)
      (begin
        (map-set coalitions { ngo-one: caller, ngo-two: partner-ngo }
          (merge (unwrap-panic coalition-data-forward) { active: false })
        )
        (ok true)
      )
      (if (is-some coalition-data-reverse)
        (begin
          (map-set coalitions { ngo-one: partner-ngo, ngo-two: caller }
            (merge (unwrap-panic coalition-data-reverse) { active: false })
          )
          (ok true)
        )
        err-not-found
      )
    )
  )
)

;; Share project data
(define-public (share-project-data (project-id uint) (data-hash (buff 32)) (description (string-utf8 200)))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (is-lead (is-eq caller (get lead-ngo project-data)))
      (is-partner (is-some (map-get? project-partners { project-id: project-id, partner: caller })))
    )
    (asserts! (or is-lead is-partner) err-unauthorized)
    (asserts! (> (len description) u0) err-invalid-input)
    
    (map-set data-shares { project-id: project-id, data-hash: data-hash }
      {
        shared-by: caller,
        shared-block: stacks-block-height,
        description: description,
        accessible-to-partners: true
      }
    )
    (ok true)
  )
)

;; Allocate resources to a project
(define-public (allocate-resources (project-id uint) (amount uint) (description (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
      (is-lead (is-eq caller (get lead-ngo project-data)))
      (is-partner (is-some (map-get? project-partners { project-id: project-id, partner: caller })))
    )
    (asserts! (or is-lead is-partner) err-unauthorized)
    (asserts! (not (get completed project-data)) err-project-closed)
    (asserts! (> amount u0) err-invalid-input)
    
    (map-set resource-allocations { project-id: project-id, allocated-by: caller }
      {
        amount: amount,
        allocation-block: stacks-block-height,
        description: description
      }
    )
    
    (map-set projects project-id
      (merge project-data { resource-amount: (+ (get resource-amount project-data) amount) })
    )
    
    (ok true)
  )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status (string-ascii 20)))
  (let
    (
      (caller tx-sender)
      (project-data (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (is-eq caller (get lead-ngo project-data)) err-unauthorized)
    (asserts! (not (get completed project-data)) err-project-closed)
    
    (map-set projects project-id
      (merge project-data { status: new-status })
    )
    (ok true)
  )
)

;; Increase NGO reputation
(define-public (increase-reputation (ngo-address principal) (points uint))
  (let
    (
      (ngo-data (unwrap! (map-get? ngos ngo-address) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set ngos ngo-address
      (merge ngo-data { reputation-score: (+ (get reputation-score ngo-data) points) })
    )
    (ok true)
  )
)

;; title: ngo-coalition-registry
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

