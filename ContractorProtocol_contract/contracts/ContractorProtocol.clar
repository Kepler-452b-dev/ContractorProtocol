;; title: ContractorProtocol
;; version: 1.0.0
;; summary: Provider governance platform enabling service operator selection through transparent rating oracles and performance-based contractor reputation mechanics
;; description: A decentralized platform for managing service contractors with reputation scoring, rating oracles, and governance mechanisms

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
(define-constant err-invalid-rating (err u104))
(define-constant err-contractor-not-active (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-insufficient-reputation (err u107))

;; Minimum reputation score required for certain actions
(define-constant min-reputation-threshold u50)

;; data vars
;;
(define-data-var next-contractor-id uint u1)
(define-data-var next-rating-id uint u1)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; data maps
;;

;; Contractor registry
(define-map contractors
    { contractor-id: uint }
    {
        address: principal,
        name: (string-ascii 50),
        reputation-score: uint,
        total-jobs-completed: uint,
        total-ratings: uint,
        status: (string-ascii 20),
        registered-at: uint
    }
)

;; Mapping from address to contractor-id
(define-map contractor-address-to-id
    { address: principal }
    { contractor-id: uint }
)

;; Rating Oracle registry
(define-map rating-oracles
    { oracle-address: principal }
    {
        is-active: bool,
        total-ratings-submitted: uint,
        registered-at: uint
    }
)

;; Individual ratings submitted by oracles
(define-map ratings
    { rating-id: uint }
    {
        contractor-id: uint,
        oracle-address: principal,
        rating-score: uint, ;; 0-100 scale
        job-reference: (string-ascii 100),
        comment: (string-ascii 500),
        submitted-at: uint
    }
)

;; Governance proposals
(define-map proposals
    { proposal-id: uint }
    {
        proposer: principal,
        description: (string-ascii 500),
        votes-for: uint,
        votes-against: uint,
        status: (string-ascii 20),
        created-at: uint
    }
)

(define-data-var next-proposal-id uint u1)

;; Vote tracking
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool } ;; true = for, false = against
)

;; public functions
;;

;; Register a new contractor
(define-public (register-contractor (name (string-ascii 50)))
    (let
        (
            (contractor-id (var-get next-contractor-id))
            (existing-contractor (map-get? contractor-address-to-id { address: tx-sender }))
        )
        (asserts! (is-none existing-contractor) err-already-exists)

        ;; Register contractor
        (map-set contractors
            { contractor-id: contractor-id }
            {
                address: tx-sender,
                name: name,
                reputation-score: u50, ;; Start with neutral reputation
                total-jobs-completed: u0,
                total-ratings: u0,
                status: "active",
                registered-at: stacks-block-height
            }
        )

        ;; Map address to contractor-id
        (map-set contractor-address-to-id
            { address: tx-sender }
            { contractor-id: contractor-id }
        )

        ;; Increment contractor ID counter
        (var-set next-contractor-id (+ contractor-id u1))

        (ok contractor-id)
    )
)

;; Register a rating oracle (only contract owner)
(define-public (register-oracle (oracle-address principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? rating-oracles { oracle-address: oracle-address })) err-already-exists)

        (map-set rating-oracles
            { oracle-address: oracle-address }
            {
                is-active: true,
                total-ratings-submitted: u0,
                registered-at: stacks-block-height
            }
        )

        (ok true)
    )
)

;; Deactivate a rating oracle (only contract owner)
(define-public (deactivate-oracle (oracle-address principal))
    (let
        (
            (oracle (unwrap! (map-get? rating-oracles { oracle-address: oracle-address }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set rating-oracles
            { oracle-address: oracle-address }
            (merge oracle { is-active: false })
        )

        (ok true)
    )
)

;; Submit a rating (only active oracles)
(define-public (submit-rating
    (contractor-id uint)
    (rating-score uint)
    (job-reference (string-ascii 100))
    (comment (string-ascii 500)))
    (let
        (
            (oracle (unwrap! (map-get? rating-oracles { oracle-address: tx-sender }) err-unauthorized))
            (contractor (unwrap! (map-get? contractors { contractor-id: contractor-id }) err-not-found))
            (rating-id (var-get next-rating-id))
        )
        ;; Verify oracle is active
        (asserts! (get is-active oracle) err-unauthorized)

        ;; Verify contractor is active
        (asserts! (is-eq (get status contractor) "active") err-contractor-not-active)

        ;; Verify rating is in valid range (0-100)
        (asserts! (<= rating-score u100) err-invalid-rating)

        ;; Store the rating
        (map-set ratings
            { rating-id: rating-id }
            {
                contractor-id: contractor-id,
                oracle-address: tx-sender,
                rating-score: rating-score,
                job-reference: job-reference,
                comment: comment,
                submitted-at: stacks-block-height
            }
        )

        ;; Update contractor's reputation and stats
        (let
            (
                (new-total-ratings (+ (get total-ratings contractor) u1))
                (current-reputation (get reputation-score contractor))
                (new-reputation (calculate-new-reputation current-reputation rating-score new-total-ratings))
            )
            (map-set contractors
                { contractor-id: contractor-id }
                (merge contractor {
                    reputation-score: new-reputation,
                    total-ratings: new-total-ratings,
                    total-jobs-completed: (+ (get total-jobs-completed contractor) u1)
                })
            )
        )

        ;; Update oracle stats
        (map-set rating-oracles
            { oracle-address: tx-sender }
            (merge oracle {
                total-ratings-submitted: (+ (get total-ratings-submitted oracle) u1)
            })
        )

        ;; Increment rating ID counter
        (var-set next-rating-id (+ rating-id u1))

        (ok rating-id)
    )
)

;; Update contractor status
(define-public (update-contractor-status (contractor-id uint) (new-status (string-ascii 20)))
    (let
        (
            (contractor (unwrap! (map-get? contractors { contractor-id: contractor-id }) err-not-found))
        )
        ;; Only the contractor themselves or contract owner can update status
        (asserts!
            (or
                (is-eq tx-sender (get address contractor))
                (is-eq tx-sender contract-owner)
            )
            err-unauthorized
        )

        (map-set contractors
            { contractor-id: contractor-id }
            (merge contractor { status: new-status })
        )

        (ok true)
    )
)

;; Create a governance proposal (requires minimum reputation)
(define-public (create-proposal (description (string-ascii 500)))
    (let
        (
            (contractor-id-data (map-get? contractor-address-to-id { address: tx-sender }))
            (proposal-id (var-get next-proposal-id))
        )
        ;; Check if proposer is a contractor with sufficient reputation
        (match contractor-id-data
            contractor-data
            (let
                (
                    (contractor (unwrap! (map-get? contractors { contractor-id: (get contractor-id contractor-data) }) err-not-found))
                )
                (asserts! (>= (get reputation-score contractor) min-reputation-threshold) err-insufficient-reputation)

                ;; Create proposal
                (map-set proposals
                    { proposal-id: proposal-id }
                    {
                        proposer: tx-sender,
                        description: description,
                        votes-for: u0,
                        votes-against: u0,
                        status: "active",
                        created-at: stacks-block-height
                    }
                )

                (var-set next-proposal-id (+ proposal-id u1))
                (ok proposal-id)
            )
            err-insufficient-reputation
        )
    )
)

;; Vote on a proposal (only registered contractors)
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (contractor-id-data (unwrap! (map-get? contractor-address-to-id { address: tx-sender }) err-unauthorized))
            (contractor (unwrap! (map-get? contractors { contractor-id: (get contractor-id contractor-id-data) }) err-not-found))
            (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
        )
        ;; Check proposal is active
        (asserts! (is-eq (get status proposal) "active") err-invalid-status)

        ;; Check contractor is active
        (asserts! (is-eq (get status contractor) "active") err-contractor-not-active)

        ;; Check if already voted
        (asserts! (is-none existing-vote) err-already-exists)

        ;; Record vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            { vote: vote-for }
        )

        ;; Update proposal vote counts
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                votes-for: (if vote-for (+ (get votes-for proposal) u1) (get votes-for proposal)),
                votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) u1))
            })
        )

        (ok true)
    )
)

;; Update platform fee (only owner)
(define-public (update-platform-fee (new-fee-percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee-percentage u100) err-invalid-rating)
        (var-set platform-fee-percentage new-fee-percentage)
        (ok true)
    )
)

;; read only functions
;;

;; Get contractor details
(define-read-only (get-contractor (contractor-id uint))
    (ok (map-get? contractors { contractor-id: contractor-id }))
)

;; Get contractor by address
(define-read-only (get-contractor-by-address (address principal))
    (match (map-get? contractor-address-to-id { address: address })
        contractor-id-data
        (ok (map-get? contractors { contractor-id: (get contractor-id contractor-id-data) }))
        (ok none)
    )
)

;; Get oracle details
(define-read-only (get-oracle (oracle-address principal))
    (ok (map-get? rating-oracles { oracle-address: oracle-address }))
)

;; Get rating details
(define-read-only (get-rating (rating-id uint))
    (ok (map-get? ratings { rating-id: rating-id }))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals { proposal-id: proposal-id }))
)

;; Get vote status
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get platform fee
(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percentage))
)

;; Get next contractor ID
(define-read-only (get-next-contractor-id)
    (ok (var-get next-contractor-id))
)

;; Get next rating ID
(define-read-only (get-next-rating-id)
    (ok (var-get next-rating-id))
)

;; Get next proposal ID
(define-read-only (get-next-proposal-id)
    (ok (var-get next-proposal-id))
)

;; Check if address is an active oracle
(define-read-only (is-active-oracle (oracle-address principal))
    (match (map-get? rating-oracles { oracle-address: oracle-address })
        oracle (ok (get is-active oracle))
        (ok false)
    )
)

;; private functions
;;

;; Calculate new reputation score using weighted average
(define-private (calculate-new-reputation (current-reputation uint) (new-rating uint) (total-ratings uint))
    (let
        (
            (weighted-current (* current-reputation (- total-ratings u1)))
            (total-score (+ weighted-current new-rating))
            (new-reputation (/ total-score total-ratings))
        )
        new-reputation
    )
)
