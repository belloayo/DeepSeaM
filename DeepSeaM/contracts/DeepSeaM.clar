;; DeepSea Mining Consortium - Decentralized Ocean Resource Extraction Succession Protocol
;; A sophisticated smart contract system for managing succession protocols 
;; and resource allocation in deep sea mining operations on the Stacks blockchain

;; Error codes
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-VESSEL-ALREADY-SUBMERGED (err u101))
(define-constant ERR-VESSEL-NOT-FOUND (err u102))
(define-constant ERR-INVALID-CAPTAIN (err u103))
(define-constant ERR-PROTOCOL-ACTIVATED (err u104))
(define-constant ERR-INSUFFICIENT-RESOURCES (err u105))
(define-constant ERR-INVALID-DIVE-DURATION (err u106))
(define-constant ERR-ZERO-EXTRACTION (err u107))
(define-constant ERR-INVALID-NAVIGATOR (err u108))
(define-constant ERR-INVALID-MINERAL-TYPE (err u109))
(define-constant ERR-INVALID-DEPTH-LOG (err u110))
(define-constant ERR-INVALID-EXTRACTION-RATIO (err u111))

;; Constants for validation
(define-constant VALID-MINERAL-TYPES (list 
    "RARE-EARTH-METALS"
    "SONAR-EQUIPMENT"
    "PRECIOUS-GEMS"
    "DEEP-SEA-TECH"
    "MINING-PODS"
    "OCEAN-CHARTS"
))

(define-constant MAX-EXTRACTION-RATIO u100)
(define-constant MIN-EXTRACTION-RATIO u1)
(define-constant MAX-DIVE-DURATION u31536000) ;; 365 days in seconds
(define-constant MIN-DIVE-DURATION u2592000) ;; 30 days in seconds

;; Data Maps - Core storage structures for DeepSea operations
(define-map deepsea-vessels
    principal
    {
        submerged: bool,
        navigator: principal,
        last-protocol-update: uint,
        protocol-activated: bool,
        total-extraction: uint
    }
)

(define-map deepsea-beneficiaries
    { vessel-captain: principal, beneficiary: principal }
    {
        mineral-extraction: uint,
        mineral-type: (string-ascii 14),
        depth-log: (optional (string-utf8 256))
    }
)

(define-map deepsea-captain-records
    principal
    {
        last-surface-time: uint,
        dive-mission: uint
    }
)

;; Define data variables
(define-data-var fleet-admiral principal tx-sender)
(define-data-var minimum-dive-mission uint MIN-DIVE-DURATION)
(define-data-var maximum-dive-mission uint MAX-DIVE-DURATION)

;; Private validation functions
(define-private (validate-depth-log (log (optional (string-utf8 256))))
    (match log
        depth-entry (and 
            (is-some log)
            (< (len depth-entry) u256)
            (> (len depth-entry) u0)
            (not (is-eq depth-entry u""))
        )
        true
    )
)

(define-private (validate-mineral-type (mineral (string-ascii 14)))
    (and
        (not (is-eq mineral ""))
        (is-some (index-of VALID-MINERAL-TYPES mineral))
    )
)

(define-private (validate-extraction-ratio (extraction uint))
    (and 
        (>= extraction MIN-EXTRACTION-RATIO)
        (<= extraction MAX-EXTRACTION-RATIO)
    )
)

(define-private (validate-dive-duration (dive uint))
    (and 
        (>= dive MIN-DIVE-DURATION)
        (<= dive MAX-DIVE-DURATION)
        (> dive u0)
    )
)

(define-private (sanitize-log (input (string-utf8 256)))
    (let 
        (
            (default-log u"INVALID")
        )
        (if (> (len input) u0)
            input
            default-log
        )
    )
)

(define-private (sanitize-mission (mission uint))
    (if (and (>= mission MIN-DIVE-DURATION) (<= mission MAX-DIVE-DURATION))
        mission
        MIN-DIVE-DURATION
    )
)

(define-private (sanitize-extraction (extraction uint))
    (if (and (>= extraction MIN-EXTRACTION-RATIO) (<= extraction MAX-EXTRACTION-RATIO))
        extraction
        MIN-EXTRACTION-RATIO
    )
)

;; Public functions - Core DeepSea functionality

;; Deploy new deep sea mining vessel with consortium protocol
(define-public (deploy-vessel (navigator principal))
    (let
        (
            (captain tx-sender)
        )
        (asserts! (not (is-eq navigator captain)) ERR-INVALID-NAVIGATOR)
        (asserts! (is-none (map-get? deepsea-vessels captain)) ERR-VESSEL-ALREADY-SUBMERGED)
        (ok (map-set deepsea-vessels
            captain
            {
                submerged: true,
                navigator: navigator,
                last-protocol-update: block-height,
                protocol-activated: false,
                total-extraction: u0
            }
        ))
    )
)

;; Designate vessel beneficiary with comprehensive input validation
(define-public (designate-beneficiary (beneficiary principal) (extraction uint) (mineral (string-ascii 14)) (log (optional (string-utf8 256))))
    (let
        (
            (captain tx-sender)
            (vessel-data (unwrap! (map-get? deepsea-vessels captain) ERR-VESSEL-NOT-FOUND))
            (current-beneficiary-data (map-get? deepsea-beneficiaries { vessel-captain: captain, beneficiary: beneficiary }))
            (current-extraction (default-to u0 (get mineral-extraction current-beneficiary-data)))
            (sanitized-extraction (sanitize-extraction extraction))
            (is-valid-extraction (validate-extraction-ratio sanitized-extraction))
        )
        (asserts! (not (is-eq beneficiary captain)) ERR-INVALID-CAPTAIN)
        (asserts! (not (get protocol-activated vessel-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! is-valid-extraction ERR-ZERO-EXTRACTION)
        (asserts! (validate-mineral-type mineral) ERR-INVALID-MINERAL-TYPE)
        (asserts! (validate-depth-log log) ERR-INVALID-DEPTH-LOG)
        (asserts! (<= (- (+ (get total-extraction vessel-data) sanitized-extraction) current-extraction) MAX-EXTRACTION-RATIO) ERR-INVALID-EXTRACTION-RATIO)
        
        ;; Update total extraction in vessel
        (map-set deepsea-vessels
            captain
            (merge vessel-data { 
                total-extraction: (- (+ (get total-extraction vessel-data) sanitized-extraction) current-extraction), 
                last-protocol-update: block-height
            })
        )
        
        ;; Set beneficiary data
        (ok (map-set deepsea-beneficiaries
            { vessel-captain: captain, beneficiary: beneficiary }
            {
                mineral-extraction: sanitized-extraction,
                mineral-type: mineral,
                depth-log: log
            }
        ))
    )
)

;; Submit surface report with enhanced mission validation
(define-public (submit-surface-report (optional-mission (optional uint)))
    (let
        (
            (captain tx-sender)
            (current-time block-height)
            (raw-mission (match optional-mission
                mission mission
                (var-get minimum-dive-mission)
            ))
            (sanitized-mission (sanitize-mission raw-mission))
        )
        (asserts! (validate-dive-duration sanitized-mission) ERR-INVALID-DIVE-DURATION)
        
        (ok (map-set deepsea-captain-records
            captain
            {
                last-surface-time: current-time,
                dive-mission: sanitized-mission
            }
        ))
    )
)

;; Execute DeepSea succession protocol
(define-public (execute-succession-protocol (vessel-captain principal))
    (let
        (
            (navigator tx-sender)
            (vessel-data (unwrap! (map-get? deepsea-vessels vessel-captain) ERR-VESSEL-NOT-FOUND))
            (records-data (unwrap! (map-get? deepsea-captain-records vessel-captain) ERR-VESSEL-NOT-FOUND))
        )
        (asserts! (is-eq navigator (get navigator vessel-data)) ERR-ACCESS-DENIED)
        (asserts! (get submerged vessel-data) ERR-ACCESS-DENIED)
        (asserts! (not (get protocol-activated vessel-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! (> block-height (+ (get last-surface-time records-data) (get dive-mission records-data))) ERR-ACCESS-DENIED)
        (asserts! (> (get total-extraction vessel-data) u0) ERR-INVALID-CAPTAIN)
        
        (ok (map-set deepsea-vessels
            vessel-captain
            (merge vessel-data { 
                protocol-activated: true,
                submerged: false,
                last-protocol-update: block-height
            })
        ))
    )
)

;; Surface vessel from DeepSea network
(define-public (surface-vessel)
    (let
        (
            (captain tx-sender)
            (vessel-data (unwrap! (map-get? deepsea-vessels captain) ERR-VESSEL-NOT-FOUND))
        )
        (asserts! (not (get protocol-activated vessel-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set deepsea-vessels
            captain
            (merge vessel-data { 
                submerged: false,
                last-protocol-update: block-height
            })
        ))
    )
)

;; Update navigator in DeepSea system
(define-public (update-navigator (new-navigator principal))
    (let
        (
            (captain tx-sender)
            (vessel-data (unwrap! (map-get? deepsea-vessels captain) ERR-VESSEL-NOT-FOUND))
        )
        (asserts! (not (is-eq new-navigator captain)) ERR-INVALID-NAVIGATOR)
        (asserts! (not (get protocol-activated vessel-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set deepsea-vessels
            captain
            (merge vessel-data { 
                navigator: new-navigator,
                last-protocol-update: block-height
            })
        ))
    )
)

;; Read-only functions - DeepSea data access

;; Get vessel details from DeepSea registry
(define-read-only (get-vessel (captain principal))
    (map-get? deepsea-vessels captain)
)

;; Get beneficiary details from DeepSea system
(define-read-only (get-beneficiary (vessel-captain principal) (beneficiary principal))
    (map-get? deepsea-beneficiaries { vessel-captain: vessel-captain, beneficiary: beneficiary })
)

;; Check if vessel is submerged in DeepSea network
(define-read-only (is-vessel-submerged (captain principal))
    (match (map-get? deepsea-vessels captain)
        vessel-data (and (get submerged vessel-data) (not (get protocol-activated vessel-data)))
        false
    )
)

;; Get captain records from DeepSea monitoring
(define-read-only (get-captain-records (captain principal))
    (map-get? deepsea-captain-records captain)
)

;; Get valid mineral types supported by DeepSea
(define-read-only (get-valid-mineral-types)
    VALID-MINERAL-TYPES
)

;; Calculate time since last surface
(define-private (time-since-last-surface (captain principal))
    (match (map-get? deepsea-captain-records captain)
        records-data (- block-height  (get last-surface-time records-data))
        u0
    )
)