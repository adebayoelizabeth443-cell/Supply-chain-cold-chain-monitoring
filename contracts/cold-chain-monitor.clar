;; Cold Chain Monitor Smart Contract
;; Tracks temperature-sensitive goods across supply chain with IoT integration

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-temp (err u103))
(define-constant err-shipment-completed (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invalid-status (err u106))

;; Shipment status types
(define-constant status-created u0)
(define-constant status-in-transit u1)
(define-constant status-delivered u2)
(define-constant status-violated u3)
(define-constant status-claimed u4)

;; Data Variables
(define-data-var shipment-nonce uint u0)
(define-data-var facility-nonce uint u0)
(define-data-var reading-nonce uint u0)
(define-data-var claim-nonce uint u0)

;; Data Maps
(define-map shipments
  { shipment-id: uint }
  {
    owner: principal,
    origin: (string-ascii 100),
    destination: (string-ascii 100),
    min-temp: int,
    max-temp: int,
    status: uint,
    created-at: uint,
    completed-at: uint,
    violation-count: uint,
    insured: bool,
    insurance-value: uint
  }
)

(define-map temperature-readings
  { reading-id: uint }
  {
    shipment-id: uint,
    facility-id: uint,
    temperature: int,
    timestamp: uint,
    location: (string-ascii 100),
    sensor-id: (string-ascii 50),
    is-violation: bool
  }
)

(define-map facilities
  { facility-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    certified: bool,
    manager: principal,
    created-at: uint
  }
)

(define-map insurance-claims
  { claim-id: uint }
  {
    shipment-id: uint,
    claimant: principal,
    amount: uint,
    status: uint,
    filed-at: uint,
    resolved-at: uint,
    approved: bool
  }
)

(define-map shipment-alerts
  { shipment-id: uint, alert-index: uint }
  {
    triggered-at: uint,
    temperature: int,
    location: (string-ascii 100),
    severity: uint
  }
)

;; Authorization maps
(define-map authorized-facilities { facility-id: uint } { authorized: bool })
(define-map facility-operators { operator: principal } { facility-id: uint })

;; Read-only functions
(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-temperature-reading (reading-id uint))
  (map-get? temperature-readings { reading-id: reading-id })
)

(define-read-only (get-facility (facility-id uint))
  (map-get? facilities { facility-id: facility-id })
)

(define-read-only (get-insurance-claim (claim-id uint))
  (map-get? insurance-claims { claim-id: claim-id })
)

(define-read-only (get-shipment-alert (shipment-id uint) (alert-index uint))
  (map-get? shipment-alerts { shipment-id: shipment-id, alert-index: alert-index })
)

(define-read-only (is-facility-authorized (facility-id uint))
  (default-to false (get authorized (map-get? authorized-facilities { facility-id: facility-id })))
)

(define-read-only (get-current-shipment-nonce)
  (var-get shipment-nonce)
)

(define-read-only (get-current-reading-nonce)
  (var-get reading-nonce)
)

;; Private functions
(define-private (check-temperature-violation (temp int) (min-temp int) (max-temp int))
  (or (< temp min-temp) (> temp max-temp))
)

;; Public functions

;; Create a new facility
(define-public (register-facility (name (string-ascii 100)) (location (string-ascii 200)))
  (let
    (
      (facility-id (+ (var-get facility-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set facilities
      { facility-id: facility-id }
      {
        name: name,
        location: location,
        certified: true,
        manager: tx-sender,
        created-at: stacks-block-height
      }
    )
    (map-set authorized-facilities { facility-id: facility-id } { authorized: true })
    (var-set facility-nonce facility-id)
    (ok facility-id)
  )
)

;; Create a new shipment
(define-public (create-shipment 
    (origin (string-ascii 100))
    (destination (string-ascii 100))
    (min-temp int)
    (max-temp int)
    (insured bool)
    (insurance-value uint)
  )
  (let
    (
      (shipment-id (+ (var-get shipment-nonce) u1))
    )
    (asserts! (< min-temp max-temp) err-invalid-temp)
    (map-set shipments
      { shipment-id: shipment-id }
      {
        owner: tx-sender,
        origin: origin,
        destination: destination,
        min-temp: min-temp,
        max-temp: max-temp,
        status: status-created,
        created-at: stacks-block-height,
        completed-at: u0,
        violation-count: u0,
        insured: insured,
        insurance-value: insurance-value
      }
    )
    (var-set shipment-nonce shipment-id)
    (ok shipment-id)
  )
)

;; Record temperature reading from IoT sensor
(define-public (record-temperature
    (shipment-id uint)
    (facility-id uint)
    (temperature int)
    (location (string-ascii 100))
    (sensor-id (string-ascii 50))
  )
  (let
    (
      (reading-id (+ (var-get reading-nonce) u1))
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (is-violation (check-temperature-violation temperature (get min-temp shipment) (get max-temp shipment)))
      (current-violations (get violation-count shipment))
    )
    (asserts! (is-facility-authorized facility-id) err-unauthorized)
    (asserts! (< (get status shipment) status-delivered) err-shipment-completed)
    
    ;; Record the temperature reading
    (map-set temperature-readings
      { reading-id: reading-id }
      {
        shipment-id: shipment-id,
        facility-id: facility-id,
        temperature: temperature,
        timestamp: stacks-block-height,
        location: location,
        sensor-id: sensor-id,
        is-violation: is-violation
      }
    )
    
    ;; Update shipment if violation detected
    (if is-violation
      (begin
        (map-set shipments
          { shipment-id: shipment-id }
          (merge shipment {
            violation-count: (+ current-violations u1),
            status: status-violated
          })
        )
        (map-set shipment-alerts
          { shipment-id: shipment-id, alert-index: current-violations }
          {
            triggered-at: stacks-block-height,
            temperature: temperature,
            location: location,
            severity: u3
          }
        )
      )
      true
    )
    
    (var-set reading-nonce reading-id)
    (ok reading-id)
  )
)

;; Update shipment status
(define-public (update-shipment-status (shipment-id uint) (new-status uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner shipment)) err-unauthorized)
    (asserts! (<= new-status status-claimed) err-invalid-status)
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment {
        status: new-status,
        completed-at: (if (>= new-status status-delivered) stacks-block-height (get completed-at shipment))
      })
    )
    (ok true)
  )
)

;; File insurance claim for spoiled goods
(define-public (file-insurance-claim (shipment-id uint) (claim-amount uint))
  (let
    (
      (claim-id (+ (var-get claim-nonce) u1))
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner shipment)) err-unauthorized)
    (asserts! (get insured shipment) err-unauthorized)
    (asserts! (is-eq (get status shipment) status-violated) err-invalid-status)
    (asserts! (<= claim-amount (get insurance-value shipment)) err-invalid-temp)
    
    (map-set insurance-claims
      { claim-id: claim-id }
      {
        shipment-id: shipment-id,
        claimant: tx-sender,
        amount: claim-amount,
        status: u0,
        filed-at: stacks-block-height,
        resolved-at: u0,
        approved: false
      }
    )
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { status: status-claimed })
    )
    
    (var-set claim-nonce claim-id)
    (ok claim-id)
  )
)

;; Process insurance claim (contract owner only)
(define-public (process-claim (claim-id uint) (approved bool))
  (let
    (
      (claim (unwrap! (get-insurance-claim claim-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set insurance-claims
      { claim-id: claim-id }
      (merge claim {
        status: u1,
        resolved-at: stacks-block-height,
        approved: approved
      })
    )
    (ok approved)
  )
)

;; Authorize or revoke facility certification
(define-public (set-facility-authorization (facility-id uint) (authorized bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (get-facility facility-id)) err-not-found)
    (map-set authorized-facilities { facility-id: facility-id } { authorized: authorized })
    (ok true)
  )
)

;; Assign operator to facility
(define-public (assign-facility-operator (operator principal) (facility-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (get-facility facility-id)) err-not-found)
    (map-set facility-operators { operator: operator } { facility-id: facility-id })
    (ok true)
  )
)

;; title: cold-chain-monitor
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

