;; EquipmentChain - Industrial Asset Lifecycle Management
;; A decentralized equipment tracking system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-equipment-not-found (err u101))
(define-constant err-unauthorized-modifier (err u102))
(define-constant err-equipment-exists (err u103))
(define-constant err-invalid-condition (err u104))

;; Data Variables
(define-data-var equipment-counter uint u0)

;; Equipment Condition Options
(define-constant CONDITION-NEW u0)
(define-constant CONDITION-OPERATIONAL u1)
(define-constant CONDITION-MAINTENANCE u2)
(define-constant CONDITION-RETIRED u3)

;; Data Maps
(define-map equipment-catalog
    { equipment-id: uint }
    {
        serial-number: (string-ascii 100),
        primary-owner: principal,
        assigned-operator: principal,
        condition: uint,
        onboarded-at: uint,
        last-serviced: uint,
        facility-location: (string-ascii 100),
        equipment-class: (string-ascii 100)
    }
)

(define-map maintenance-records
    { equipment-id: uint, record-id: uint }
    {
        technician: principal,
        condition: uint,
        service-location: (string-ascii 100),
        recorded-at: uint,
        service-notes: (string-ascii 256)
    }
)

(define-map record-counter
    { equipment-id: uint }
    { total-records: uint }
)

(define-map certified-technicians
    { technician: principal, primary-owner: principal }
    { is-certified: bool }
)

;; Read-only functions
(define-read-only (lookup-equipment (equipment-id uint))
    (map-get? equipment-catalog { equipment-id: equipment-id })
)

(define-read-only (lookup-record (equipment-id uint) (record-id uint))
    (map-get? maintenance-records { equipment-id: equipment-id, record-id: record-id })
)

(define-read-only (lookup-record-count (equipment-id uint))
    (default-to { total-records: u0 } (map-get? record-counter { equipment-id: equipment-id }))
)

(define-read-only (validate-technician (technician principal) (primary-owner principal))
    (default-to false (get is-certified (map-get? certified-technicians { technician: technician, primary-owner: primary-owner })))
)

;; Private functions
(define-private (register-record (equipment-id uint))
    (let
        (
            (existing-total (get total-records (lookup-record-count equipment-id)))
            (new-total (+ existing-total u1))
        )
        (map-set record-counter
            { equipment-id: equipment-id }
            { total-records: new-total }
        )
        new-total
    )
)

;; Public functions
(define-public (onboard-equipment (serial-number (string-ascii 100)) (facility-location (string-ascii 100)) (equipment-class (string-ascii 100)))
    (let
        (
            (equipment-id (var-get equipment-counter))
        )
        ;; Create equipment catalog entry
        (map-set equipment-catalog
            { equipment-id: equipment-id }
            {
                serial-number: serial-number,
                primary-owner: tx-sender,
                assigned-operator: tx-sender,
                condition: CONDITION-NEW,
                onboarded-at: burn-block-height,
                last-serviced: burn-block-height,
                facility-location: facility-location,
                equipment-class: equipment-class
            }
        )
        ;; Initialize record counter
        (map-set record-counter
            { equipment-id: equipment-id }
            { total-records: u0 }
        )
        ;; Log initial record
        (map-set maintenance-records
            { equipment-id: equipment-id, record-id: u0 }
            {
                technician: tx-sender,
                condition: CONDITION-NEW,
                service-location: facility-location,
                recorded-at: burn-block-height,
                service-notes: "Equipment onboarded and registered in system"
            }
        )
        ;; Increment record counter
        (register-record equipment-id)
        ;; Increment equipment counter
        (var-set equipment-counter (+ equipment-id u1))
        (ok equipment-id)
    )
)

(define-public (modify-equipment-condition (equipment-id uint) (new-condition uint) (service-location (string-ascii 100)) (service-notes (string-ascii 256)))
    (let
        (
            (equipment-data (unwrap! (lookup-equipment equipment-id) err-equipment-not-found))
            (next-record (get total-records (lookup-record-count equipment-id)))
        )
        ;; Check if caller is assigned operator or certified technician
        (asserts! (or 
            (is-eq tx-sender (get assigned-operator equipment-data))
            (validate-technician tx-sender (get primary-owner equipment-data))
        ) err-unauthorized-modifier)
        
        ;; Validate condition
        (asserts! (<= new-condition CONDITION-RETIRED) err-invalid-condition)
        
        ;; Update equipment catalog
        (map-set equipment-catalog
            { equipment-id: equipment-id }
            (merge equipment-data {
                condition: new-condition,
                last-serviced: burn-block-height
            })
        )
        
        ;; Add maintenance record entry
        (map-set maintenance-records
            { equipment-id: equipment-id, record-id: next-record }
            {
                technician: tx-sender,
                condition: new-condition,
                service-location: service-location,
                recorded-at: burn-block-height,
                service-notes: service-notes
            }
        )
        
        ;; Register record
        (register-record equipment-id)
        (ok true)
    )
)

(define-public (reassign-equipment (equipment-id uint) (new-operator principal) (service-location (string-ascii 100)) (service-notes (string-ascii 256)))
    (let
        (
            (equipment-data (unwrap! (lookup-equipment equipment-id) err-equipment-not-found))
            (next-record (get total-records (lookup-record-count equipment-id)))
        )
        ;; Check if caller is assigned operator or certified technician
        (asserts! (or 
            (is-eq tx-sender (get assigned-operator equipment-data))
            (validate-technician tx-sender (get primary-owner equipment-data))
        ) err-unauthorized-modifier)
        
        ;; Update equipment operator
        (map-set equipment-catalog
            { equipment-id: equipment-id }
            (merge equipment-data {
                assigned-operator: new-operator,
                last-serviced: burn-block-height,
                condition: CONDITION-MAINTENANCE
            })
        )
        
        ;; Add maintenance record entry
        (map-set maintenance-records
            { equipment-id: equipment-id, record-id: next-record }
            {
                technician: new-operator,
                condition: CONDITION-MAINTENANCE,
                service-location: service-location,
                recorded-at: burn-block-height,
                service-notes: service-notes
            }
        )
        
        ;; Register record
        (register-record equipment-id)
        (ok true)
    )
)

(define-public (certify-technician (technician principal))
    (begin
        (map-set certified-technicians
            { technician: technician, primary-owner: tx-sender }
            { is-certified: true }
        )
        (ok true)
    )
)

(define-public (decertify-technician (technician principal))
    (begin
        (map-set certified-technicians
            { technician: technician, primary-owner: tx-sender }
            { is-certified: false }
        )
        (ok true)
    )
)