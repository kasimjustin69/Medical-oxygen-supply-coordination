;; Medical Oxygen Supply Coordination Contract
;; Manages oxygen deliveries, patient monitoring, equipment maintenance, and emergency supplies

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-delivery-pending (err u105))
(define-constant err-insufficient-inventory (err u106))

;; Delivery Status
(define-constant status-pending u1)
(define-constant status-in-transit u2)
(define-constant status-delivered u3)
(define-constant status-cancelled u4)

;; Emergency Priority Levels
(define-constant priority-low u1)
(define-constant priority-medium u2)
(define-constant priority-high u3)
(define-constant priority-critical u4)

;; Data Variables
(define-data-var patient-counter uint u0)
(define-data-var delivery-counter uint u0)
(define-data-var equipment-counter uint u0)
(define-data-var supplier-counter uint u0)
(define-data-var emergency-counter uint u0)

;; Data Maps

;; Patient Registry
(define-map patients
  { patient-id: uint }
  {
    name: (string-ascii 100),
    delivery-address: (string-ascii 200),
    oxygen-prescription: uint,
    registered-date: uint,
    active: bool,
    total-deliveries: uint,
    last-delivery-date: uint
  }
)

;; Delivery Orders
(define-map delivery-orders
  { order-id: uint }
  {
    patient-id: uint,
    supplier-id: uint,
    quantity: uint,
    order-date: uint,
    scheduled-date: uint,
    delivery-date: uint,
    status: uint,
    confirmed-by: (optional principal)
  }
)

;; Patient Usage Logs
(define-map usage-logs
  { patient-id: uint, log-date: uint }
  {
    quantity-used: uint,
    remaining-quantity: uint,
    refill-needed: bool,
    notes: (string-ascii 200)
  }
)

;; Equipment Registry
(define-map equipment
  { equipment-id: uint }
  {
    equipment-type: (string-ascii 50),
    assigned-patient-id: uint,
    installation-date: uint,
    last-maintenance-date: uint,
    next-maintenance-date: uint,
    certified: bool,
    oxygen-purity-level: uint
  }
)

;; Maintenance Records
(define-map maintenance-records
  { equipment-id: uint, maintenance-date: uint }
  {
    performed-by: principal,
    maintenance-type: (string-ascii 50),
    issues-found: (string-ascii 200),
    resolution: (string-ascii 200),
    next-service-date: uint
  }
)

;; Supplier Registry
(define-map suppliers
  { supplier-id: uint }
  {
    name: (string-ascii 100),
    service-area: (string-ascii 100),
    capacity: uint,
    current-inventory: uint,
    active: bool,
    total-deliveries: uint,
    performance-rating: uint
  }
)

;; Emergency Requests
(define-map emergency-requests
  { request-id: uint }
  {
    patient-id: uint,
    priority-level: uint,
    quantity-needed: uint,
    request-date: uint,
    fulfilled: bool,
    fulfilled-by: (optional uint),
    fulfillment-date: uint
  }
)

;; Public Functions

;; Register a new patient
(define-public (register-patient (name (string-ascii 100)) (address (string-ascii 200)) (prescription uint))
  (let
    (
      (new-patient-id (+ (var-get patient-counter) u1))
    )
    (asserts! (> prescription u0) err-invalid-input)
    (map-set patients
      { patient-id: new-patient-id }
      {
        name: name,
        delivery-address: address,
        oxygen-prescription: prescription,
        registered-date: stacks-block-height,
        active: true,
        total-deliveries: u0,
        last-delivery-date: u0
      }
    )
    (var-set patient-counter new-patient-id)
    (ok new-patient-id)
  )
)

;; Create a delivery order
(define-public (create-delivery-order (patient-id uint) (supplier-id uint) (quantity uint))
  (let
    (
      (new-order-id (+ (var-get delivery-counter) u1))
      (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
      (supplier (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-not-found))
    )
    (asserts! (get active patient) err-unauthorized)
    (asserts! (get active supplier) err-unauthorized)
    (asserts! (>= (get current-inventory supplier) quantity) err-insufficient-inventory)
    (asserts! (> quantity u0) err-invalid-input)
    
    (map-set delivery-orders
      { order-id: new-order-id }
      {
        patient-id: patient-id,
        supplier-id: supplier-id,
        quantity: quantity,
        order-date: stacks-block-height,
        scheduled-date: (+ stacks-block-height u144),
        delivery-date: u0,
        status: status-pending,
        confirmed-by: none
      }
    )
    
    ;; Update supplier inventory
    (map-set suppliers
      { supplier-id: supplier-id }
      (merge supplier { current-inventory: (- (get current-inventory supplier) quantity) })
    )
    
    (var-set delivery-counter new-order-id)
    (ok new-order-id)
  )
)

;; Confirm delivery
(define-public (confirm-delivery (order-id uint))
  (let
    (
      (order (unwrap! (map-get? delivery-orders { order-id: order-id }) err-not-found))
      (patient (unwrap! (map-get? patients { patient-id: (get patient-id order) }) err-not-found))
      (supplier (unwrap! (map-get? suppliers { supplier-id: (get supplier-id order) }) err-not-found))
    )
    (asserts! (is-eq (get status order) status-pending) err-delivery-pending)
    
    (map-set delivery-orders
      { order-id: order-id }
      (merge order {
        status: status-delivered,
        delivery-date: stacks-block-height,
        confirmed-by: (some tx-sender)
      })
    )
    
    ;; Update patient record
    (map-set patients
      { patient-id: (get patient-id order) }
      (merge patient {
        total-deliveries: (+ (get total-deliveries patient) u1),
        last-delivery-date: stacks-block-height
      })
    )
    
    ;; Update supplier record
    (map-set suppliers
      { supplier-id: (get supplier-id order) }
      (merge supplier {
        total-deliveries: (+ (get total-deliveries supplier) u1)
      })
    )
    
    (ok true)
  )
)

;; Log patient usage
(define-public (log-usage (patient-id uint) (quantity-used uint) (remaining uint) (refill-needed bool) (notes (string-ascii 200)))
  (let
    (
      (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
    )
    (asserts! (get active patient) err-unauthorized)
    
    (map-set usage-logs
      { patient-id: patient-id, log-date: stacks-block-height }
      {
        quantity-used: quantity-used,
        remaining-quantity: remaining,
        refill-needed: refill-needed,
        notes: notes
      }
    )
    (ok true)
  )
)

;; Register equipment
(define-public (register-equipment (equipment-type (string-ascii 50)) (patient-id uint) (purity-level uint))
  (let
    (
      (new-equipment-id (+ (var-get equipment-counter) u1))
      (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active patient) err-unauthorized)
    (asserts! (and (>= purity-level u90) (<= purity-level u100)) err-invalid-input)
    
    (map-set equipment
      { equipment-id: new-equipment-id }
      {
        equipment-type: equipment-type,
        assigned-patient-id: patient-id,
        installation-date: stacks-block-height,
        last-maintenance-date: stacks-block-height,
        next-maintenance-date: (+ stacks-block-height u4320),
        certified: true,
        oxygen-purity-level: purity-level
      }
    )
    
    (var-set equipment-counter new-equipment-id)
    (ok new-equipment-id)
  )
)

;; Schedule maintenance
(define-public (schedule-maintenance (equipment-id uint) (next-service-date uint))
  (let
    (
      (equip (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> next-service-date stacks-block-height) err-invalid-input)
    
    (map-set equipment
      { equipment-id: equipment-id }
      (merge equip { next-maintenance-date: next-service-date })
    )
    (ok true)
  )
)

;; Complete maintenance
(define-public (complete-maintenance (equipment-id uint) (maintenance-type (string-ascii 50)) (issues (string-ascii 200)) (resolution (string-ascii 200)) (purity-level uint))
  (let
    (
      (equip (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= purity-level u90) (<= purity-level u100)) err-invalid-input)
    
    (map-set maintenance-records
      { equipment-id: equipment-id, maintenance-date: stacks-block-height }
      {
        performed-by: tx-sender,
        maintenance-type: maintenance-type,
        issues-found: issues,
        resolution: resolution,
        next-service-date: (+ stacks-block-height u4320)
      }
    )
    
    (map-set equipment
      { equipment-id: equipment-id }
      (merge equip {
        last-maintenance-date: stacks-block-height,
        next-maintenance-date: (+ stacks-block-height u4320),
        oxygen-purity-level: purity-level
      })
    )
    (ok true)
  )
)

;; Register supplier
(define-public (register-supplier (name (string-ascii 100)) (service-area (string-ascii 100)) (capacity uint))
  (let
    (
      (new-supplier-id (+ (var-get supplier-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> capacity u0) err-invalid-input)
    
    (map-set suppliers
      { supplier-id: new-supplier-id }
      {
        name: name,
        service-area: service-area,
        capacity: capacity,
        current-inventory: capacity,
        active: true,
        total-deliveries: u0,
        performance-rating: u100
      }
    )
    
    (var-set supplier-counter new-supplier-id)
    (ok new-supplier-id)
  )
)

;; Update supplier inventory
(define-public (update-inventory (supplier-id uint) (new-inventory uint))
  (let
    (
      (supplier (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-inventory (get capacity supplier)) err-invalid-input)
    
    (map-set suppliers
      { supplier-id: supplier-id }
      (merge supplier { current-inventory: new-inventory })
    )
    (ok true)
  )
)

;; Submit emergency request
(define-public (submit-emergency-request (patient-id uint) (priority-level uint) (quantity uint))
  (let
    (
      (new-request-id (+ (var-get emergency-counter) u1))
      (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
    )
    (asserts! (get active patient) err-unauthorized)
    (asserts! (and (>= priority-level priority-low) (<= priority-level priority-critical)) err-invalid-input)
    (asserts! (> quantity u0) err-invalid-input)
    
    (map-set emergency-requests
      { request-id: new-request-id }
      {
        patient-id: patient-id,
        priority-level: priority-level,
        quantity-needed: quantity,
        request-date: stacks-block-height,
        fulfilled: false,
        fulfilled-by: none,
        fulfillment-date: u0
      }
    )
    
    (var-set emergency-counter new-request-id)
    (ok new-request-id)
  )
)

;; Fulfill emergency request
(define-public (fulfill-emergency (request-id uint) (supplier-id uint))
  (let
    (
      (request (unwrap! (map-get? emergency-requests { request-id: request-id }) err-not-found))
      (supplier (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get fulfilled request)) err-already-exists)
    (asserts! (>= (get current-inventory supplier) (get quantity-needed request)) err-insufficient-inventory)
    
    (map-set emergency-requests
      { request-id: request-id }
      (merge request {
        fulfilled: true,
        fulfilled-by: (some supplier-id),
        fulfillment-date: stacks-block-height
      })
    )
    
    ;; Update supplier inventory
    (map-set suppliers
      { supplier-id: supplier-id }
      (merge supplier {
        current-inventory: (- (get current-inventory supplier) (get quantity-needed request)),
        total-deliveries: (+ (get total-deliveries supplier) u1)
      })
    )
    
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-patient-info (patient-id uint))
  (ok (map-get? patients { patient-id: patient-id }))
)

(define-read-only (get-delivery-status (order-id uint))
  (ok (map-get? delivery-orders { order-id: order-id }))
)

(define-read-only (get-usage-history (patient-id uint) (log-date uint))
  (ok (map-get? usage-logs { patient-id: patient-id, log-date: log-date }))
)

(define-read-only (get-equipment-info (equipment-id uint))
  (ok (map-get? equipment { equipment-id: equipment-id }))
)

(define-read-only (get-maintenance-record (equipment-id uint) (maintenance-date uint))
  (ok (map-get? maintenance-records { equipment-id: equipment-id, maintenance-date: maintenance-date }))
)

(define-read-only (get-supplier-info (supplier-id uint))
  (ok (map-get? suppliers { supplier-id: supplier-id }))
)

(define-read-only (get-emergency-request (request-id uint))
  (ok (map-get? emergency-requests { request-id: request-id }))
)

(define-read-only (get-patient-count)
  (ok (var-get patient-counter))
)

(define-read-only (get-delivery-count)
  (ok (var-get delivery-counter))
)

(define-read-only (get-supplier-count)
  (ok (var-get supplier-counter))
)

(define-read-only (get-emergency-count)
  (ok (var-get emergency-counter))
)

;; title: oxygen-supply-coordinator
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

