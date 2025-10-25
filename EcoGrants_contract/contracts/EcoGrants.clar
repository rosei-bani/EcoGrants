;; title: EcoGrants
;; version: 1.0.0
;; summary: Environmental grant distribution with impact measurement
;; description: A smart contract for managing environmental grants, tracking impact metrics,
;;              and distributing funds to approved environmental projects.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-grant-not-active (err u106))
(define-constant err-grant-already-completed (err u107))
(define-constant err-invalid-impact-score (err u108))

;; data vars
;;
(define-data-var grant-nonce uint u0)
(define-data-var total-grants-funded uint u0)
(define-data-var total-impact-score uint u0)

;; data maps
;;
;; Grant storage
(define-map grants
    { grant-id: uint }
    {
        project-name: (string-ascii 100),
        recipient: principal,
        amount: uint,
        category: (string-ascii 50),
        status: (string-ascii 20),
        impact-score: uint,
        created-at: uint,
        completed-at: (optional uint),
        description: (string-ascii 500)
    }
)

;; Impact measurements for each grant
(define-map impact-metrics
    { grant-id: uint }
    {
        carbon-offset: uint,        ;; in kg CO2
        trees-planted: uint,
        water-saved: uint,          ;; in liters
        waste-recycled: uint,       ;; in kg
        biodiversity-score: uint    ;; 0-100 scale
    }
)

;; Track grants by recipient
(define-map recipient-grants
    { recipient: principal }
    { grant-ids: (list 100 uint) }
)

;; Authorized evaluators who can update impact scores
(define-map evaluators
    { evaluator: principal }
    { authorized: bool }
)

;; public functions
;;

;; Create a new grant proposal
(define-public (create-grant
    (project-name (string-ascii 100))
    (recipient principal)
    (amount uint)
    (category (string-ascii 50))
    (description (string-ascii 500)))
    (let
        (
            (grant-id (+ (var-get grant-nonce) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Create the grant
        (map-set grants
            { grant-id: grant-id }
            {
                project-name: project-name,
                recipient: recipient,
                amount: amount,
                category: category,
                status: "pending",
                impact-score: u0,
                created-at: stacks-block-height,
                completed-at: none,
                description: description
            }
        )

        ;; Initialize impact metrics
        (map-set impact-metrics
            { grant-id: grant-id }
            {
                carbon-offset: u0,
                trees-planted: u0,
                water-saved: u0,
                waste-recycled: u0,
                biodiversity-score: u0
            }
        )

        ;; Update recipient grants list
        (update-recipient-grants recipient grant-id)

        ;; Increment nonce
        (var-set grant-nonce grant-id)

        (ok grant-id)
    )
)

;; Approve and activate a grant
(define-public (approve-grant (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status grant) "pending") err-grant-not-active)

        ;; Update grant status
        (map-set grants
            { grant-id: grant-id }
            (merge grant { status: "active" })
        )

        (ok true)
    )
)

;; Distribute funds to a grant recipient
(define-public (distribute-funds (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
            (amount (get amount grant))
            (recipient (get recipient grant))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status grant) "active") err-grant-not-active)

        ;; Transfer funds to recipient
        (try! (stx-transfer? amount tx-sender recipient))

        ;; Update grant status
        (map-set grants
            { grant-id: grant-id }
            (merge grant { status: "funded" })
        )

        ;; Update total grants funded
        (var-set total-grants-funded (+ (var-get total-grants-funded) u1))

        (ok true)
    )
)

;; Update impact metrics for a grant
(define-public (update-impact-metrics
    (grant-id uint)
    (carbon-offset uint)
    (trees-planted uint)
    (water-saved uint)
    (waste-recycled uint)
    (biodiversity-score uint))
    (let
        (
            (grant (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
            (is-evaluator (default-to false (get authorized (map-get? evaluators { evaluator: tx-sender }))))
        )
        (asserts! (or (is-eq tx-sender contract-owner) is-evaluator) err-unauthorized)
        (asserts! (is-eq (get status grant) "funded") err-grant-not-active)
        (asserts! (<= biodiversity-score u100) err-invalid-impact-score)

        ;; Update impact metrics
        (map-set impact-metrics
            { grant-id: grant-id }
            {
                carbon-offset: carbon-offset,
                trees-planted: trees-planted,
                water-saved: water-saved,
                waste-recycled: waste-recycled,
                biodiversity-score: biodiversity-score
            }
        )

        ;; Calculate and update impact score (weighted formula)
        (let
            (
                (impact-score (calculate-impact-score carbon-offset trees-planted water-saved waste-recycled biodiversity-score))
            )
            (map-set grants
                { grant-id: grant-id }
                (merge grant { impact-score: impact-score })
            )

            (ok impact-score)
        )
    )
)

;; Complete a grant
(define-public (complete-grant (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status grant) "funded") err-grant-not-active)

        ;; Update grant status
        (map-set grants
            { grant-id: grant-id }
            (merge grant
                {
                    status: "completed",
                    completed-at: (some stacks-block-height)
                }
            )
        )

        ;; Update total impact score
        (var-set total-impact-score (+ (var-get total-impact-score) (get impact-score grant)))

        (ok true)
    )
)

;; Add or remove evaluator authorization
(define-public (set-evaluator (evaluator principal) (authorized bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set evaluators
            { evaluator: evaluator }
            { authorized: authorized }
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get grant details
(define-read-only (get-grant (grant-id uint))
    (map-get? grants { grant-id: grant-id })
)

;; Get impact metrics for a grant
(define-read-only (get-impact-metrics (grant-id uint))
    (map-get? impact-metrics { grant-id: grant-id })
)

;; Get grants by recipient
(define-read-only (get-recipient-grants (recipient principal))
    (map-get? recipient-grants { recipient: recipient })
)

;; Get total grants funded
(define-read-only (get-total-grants-funded)
    (ok (var-get total-grants-funded))
)

;; Get total impact score
(define-read-only (get-total-impact-score)
    (ok (var-get total-impact-score))
)

;; Get current grant nonce
(define-read-only (get-grant-nonce)
    (ok (var-get grant-nonce))
)

;; Check if an address is an authorized evaluator
(define-read-only (is-evaluator (evaluator principal))
    (default-to false (get authorized (map-get? evaluators { evaluator: evaluator })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

;; Helper function to update recipient grants list
(define-private (update-recipient-grants (recipient principal) (grant-id uint))
    (let
        (
            (existing-grants (default-to { grant-ids: (list) } (map-get? recipient-grants { recipient: recipient })))
            (current-list (get grant-ids existing-grants))
        )
        (map-set recipient-grants
            { recipient: recipient }
            { grant-ids: (unwrap-panic (as-max-len? (append current-list grant-id) u100)) }
        )
    )
)

;; Calculate impact score based on metrics (weighted formula)
(define-private (calculate-impact-score
    (carbon-offset uint)
    (trees-planted uint)
    (water-saved uint)
    (waste-recycled uint)
    (biodiversity-score uint))
    (let
        (
            ;; Weighted calculation (normalize and sum)
            (carbon-score (/ carbon-offset u100))      ;; Weight: 1x
            (tree-score (/ trees-planted u10))         ;; Weight: 1x
            (water-score (/ water-saved u1000))        ;; Weight: 1x
            (waste-score (/ waste-recycled u100))      ;; Weight: 1x
            (bio-score (* biodiversity-score u2))      ;; Weight: 2x (double weight)
        )
        (+ carbon-score (+ tree-score (+ water-score (+ waste-score bio-score))))
    )
)
