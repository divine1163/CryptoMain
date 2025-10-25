
;; title: CryptoMain
;; version: 1.0.0
;; summary: Cryptocurrency Adoption Index Smart Contract
;; description: Tracks institutional inflows, regulatory clarity, and mainstream integration metrics
;; for measuring cryptocurrency adoption across different regions and time periods.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-value (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Maximum score values for validation
(define-constant max-score u100)

;; data vars
;;
(define-data-var total-regions uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;

;; Store adoption metrics for each region and time period
;; Region identifier -> Metrics data
(define-map adoption-metrics
    {region: (string-ascii 50), period: uint}
    {
        institutional-inflow: uint,
        regulatory-clarity: uint,
        mainstream-integration: uint,
        composite-score: uint,
        last-updated: uint,
        updated-by: principal
    }
)

;; Track authorized reporters who can submit metrics
(define-map authorized-reporters principal bool)

;; Store region metadata
(define-map region-info
    (string-ascii 50)
    {
        name: (string-ascii 100),
        active: bool,
        created-at: uint
    }
)

;; public functions
;;

;; Initialize contract by adding contract owner as authorized reporter
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-reporters contract-owner true))
    )
)

;; Add a new authorized reporter
(define-public (add-reporter (reporter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (is-contract-paused)) err-unauthorized)
        (ok (map-set authorized-reporters reporter true))
    )
)

;; Remove an authorized reporter
(define-public (remove-reporter (reporter principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-reporters reporter))
    )
)

;; Register a new region
(define-public (register-region (region (string-ascii 50)) (name (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? region-info region)) err-already-exists)
        (map-set region-info region {
            name: name,
            active: true,
            created-at: block-height
        })
        (var-set total-regions (+ (var-get total-regions) u1))
        (ok true)
    )
)

;; Submit adoption metrics for a region and period
(define-public (submit-metrics
    (region (string-ascii 50))
    (period uint)
    (institutional-inflow uint)
    (regulatory-clarity uint)
    (mainstream-integration uint))
    (let
        (
            (composite (calculate-composite-score institutional-inflow regulatory-clarity mainstream-integration))
        )
        (asserts! (is-authorized-reporter tx-sender) err-unauthorized)
        (asserts! (not (is-contract-paused)) err-unauthorized)
        (asserts! (is-some (map-get? region-info region)) err-not-found)
        (asserts! (<= institutional-inflow max-score) err-invalid-value)
        (asserts! (<= regulatory-clarity max-score) err-invalid-value)
        (asserts! (<= mainstream-integration max-score) err-invalid-value)

        (map-set adoption-metrics
            {region: region, period: period}
            {
                institutional-inflow: institutional-inflow,
                regulatory-clarity: regulatory-clarity,
                mainstream-integration: mainstream-integration,
                composite-score: composite,
                last-updated: block-height,
                updated-by: tx-sender
            }
        )
        (ok composite)
    )
)

;; Update existing metrics
(define-public (update-metrics
    (region (string-ascii 50))
    (period uint)
    (institutional-inflow uint)
    (regulatory-clarity uint)
    (mainstream-integration uint))
    (let
        (
            (existing-metrics (map-get? adoption-metrics {region: region, period: period}))
            (composite (calculate-composite-score institutional-inflow regulatory-clarity mainstream-integration))
        )
        (asserts! (is-authorized-reporter tx-sender) err-unauthorized)
        (asserts! (not (is-contract-paused)) err-unauthorized)
        (asserts! (is-some existing-metrics) err-not-found)
        (asserts! (<= institutional-inflow max-score) err-invalid-value)
        (asserts! (<= regulatory-clarity max-score) err-invalid-value)
        (asserts! (<= mainstream-integration max-score) err-invalid-value)

        (map-set adoption-metrics
            {region: region, period: period}
            {
                institutional-inflow: institutional-inflow,
                regulatory-clarity: regulatory-clarity,
                mainstream-integration: mainstream-integration,
                composite-score: composite,
                last-updated: block-height,
                updated-by: tx-sender
            }
        )
        (ok composite)
    )
)

;; Toggle region active status
(define-public (toggle-region-status (region (string-ascii 50)))
    (let
        (
            (region-data (unwrap! (map-get? region-info region) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set region-info region (merge region-data {active: (not (get active region-data))}))
        (ok true)
    )
)

;; Pause/unpause contract
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set contract-paused paused)
        (ok true)
    )
)

;; read only functions
;;

;; Get adoption metrics for a specific region and period
(define-read-only (get-adoption-metrics (region (string-ascii 50)) (period uint))
    (map-get? adoption-metrics {region: region, period: period})
)

;; Get region information
(define-read-only (get-region-info (region (string-ascii 50)))
    (map-get? region-info region)
)

;; Check if a principal is an authorized reporter
(define-read-only (is-authorized-reporter (reporter principal))
    (default-to false (map-get? authorized-reporters reporter))
)

;; Get total number of registered regions
(define-read-only (get-total-regions)
    (ok (var-get total-regions))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (var-get contract-paused)
)

;; Get the contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Get composite score for a region and period
(define-read-only (get-composite-score (region (string-ascii 50)) (period uint))
    (match (map-get? adoption-metrics {region: region, period: period})
        metrics (ok (get composite-score metrics))
        err-not-found
    )
)

;; Get institutional inflow score
(define-read-only (get-institutional-inflow (region (string-ascii 50)) (period uint))
    (match (map-get? adoption-metrics {region: region, period: period})
        metrics (ok (get institutional-inflow metrics))
        err-not-found
    )
)

;; Get regulatory clarity score
(define-read-only (get-regulatory-clarity (region (string-ascii 50)) (period uint))
    (match (map-get? adoption-metrics {region: region, period: period})
        metrics (ok (get regulatory-clarity metrics))
        err-not-found
    )
)

;; Get mainstream integration score
(define-read-only (get-mainstream-integration (region (string-ascii 50)) (period uint))
    (match (map-get? adoption-metrics {region: region, period: period})
        metrics (ok (get mainstream-integration metrics))
        err-not-found
    )
)

;; private functions
;;

;; Calculate composite adoption score (weighted average)
;; Institutional inflow: 40%, Regulatory clarity: 30%, Mainstream integration: 30%
(define-private (calculate-composite-score
    (institutional uint)
    (regulatory uint)
    (mainstream uint))
    (/ (+ (* institutional u40) (* regulatory u30) (* mainstream u30)) u100)
)
