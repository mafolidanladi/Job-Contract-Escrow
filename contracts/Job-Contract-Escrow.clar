(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_CONTRACT_NOT_FOUND (err u101))
(define-constant ERR_INSUFFICIENT_FUNDS (err u102))
(define-constant ERR_INVALID_STATUS (err u103))
(define-constant ERR_MILESTONE_NOT_FOUND (err u104))
(define-constant ERR_ALREADY_COMPLETED (err u105))
(define-constant ERR_DISPUTE_EXISTS (err u106))
(define-constant ERR_INVALID_PARTICIPANT (err u107))
(define-constant ERR_PAYMENT_FAILED (err u108))
(define-constant ERR_INVALID_AMOUNT (err u109))
(define-constant ERR_CONTRACT_EXPIRED (err u110))

(define-constant STATUS_CREATED u0)
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_COMPLETED u2)
(define-constant STATUS_CANCELLED u3)
(define-constant STATUS_DISPUTED u4)

(define-constant MILESTONE_PENDING u0)
(define-constant MILESTONE_COMPLETED u1)
(define-constant MILESTONE_APPROVED u2)
(define-constant MILESTONE_DISPUTED u3)

(define-data-var next-contract-id uint u1)
(define-data-var next-milestone-id uint u1)

(define-map contracts
    uint
    {
        employer: principal,
        contractor: principal,
        total-amount: uint,
        paid-amount: uint,
        status: uint,
        title: (string-ascii 256),
        description: (string-ascii 1024),
        deadline: uint,
        created-at: uint,
    }
)

(define-map milestones
    uint
    {
        contract-id: uint,
        title: (string-ascii 256),
        description: (string-ascii 512),
        amount: uint,
        status: uint,
        due-date: uint,
        completed-at: (optional uint),
        approved-at: (optional uint),
    }
)

(define-map contract-milestones
    uint
    (list 20 uint)
)

(define-map disputes
    uint
    {
        contract-id: uint,
        milestone-id: (optional uint),
        raised-by: principal,
        reason: (string-ascii 512),
        status: uint,
        created-at: uint,
        resolved-at: (optional uint),
    }
)

(define-map user-contracts
    principal
    (list 50 uint)
)

(define-read-only (get-contract (contract-id uint))
    (map-get? contracts contract-id)
)

(define-read-only (get-milestone (milestone-id uint))
    (map-get? milestones milestone-id)
)

(define-read-only (get-contract-milestones (contract-id uint))
    (default-to (list) (map-get? contract-milestones contract-id))
)

(define-read-only (get-user-contracts (user principal))
    (default-to (list) (map-get? user-contracts user))
)

(define-read-only (get-dispute (dispute-id uint))
    (map-get? disputes dispute-id)
)

(define-private (add-contract-to-user
        (user principal)
        (contract-id uint)
    )
    (let ((current-contracts (get-user-contracts user)))
        (map-set user-contracts user
            (unwrap-panic (as-max-len? (append current-contracts contract-id) u50))
        )
    )
)

(define-private (add-milestone-to-contract
        (contract-id uint)
        (milestone-id uint)
    )
    (let ((current-milestones (get-contract-milestones contract-id)))
        (map-set contract-milestones contract-id
            (unwrap-panic (as-max-len? (append current-milestones milestone-id) u20))
        )
    )
)

(define-public (create-contract
        (contractor principal)
        (title (string-ascii 256))
        (description (string-ascii 1024))
        (total-amount uint)
        (deadline uint)
    )
    (let (
            (contract-id (var-get next-contract-id))
            (current-block u1000)
        )
        (asserts! (> total-amount u0) ERR_INVALID_AMOUNT)
        (asserts! (> deadline current-block) ERR_CONTRACT_EXPIRED)
        (asserts! (not (is-eq tx-sender contractor)) ERR_INVALID_PARTICIPANT)

        (try! (stx-transfer? total-amount tx-sender (as-contract tx-sender)))

        (map-set contracts contract-id {
            employer: tx-sender,
            contractor: contractor,
            total-amount: total-amount,
            paid-amount: u0,
            status: STATUS_CREATED,
            title: title,
            description: description,
            deadline: deadline,
            created-at: current-block,
        })

        (add-contract-to-user tx-sender contract-id)
        (add-contract-to-user contractor contract-id)
        (var-set next-contract-id (+ contract-id u1))

        (ok contract-id)
    )
)

(define-public (create-milestone
        (contract-id uint)
        (title (string-ascii 256))
        (description (string-ascii 512))
        (amount uint)
        (due-date uint)
    )
    (let (
            (contract-data (unwrap! (get-contract contract-id) ERR_CONTRACT_NOT_FOUND))
            (milestone-id (var-get next-milestone-id))
            (current-block u1000)
        )
        (asserts! (is-eq tx-sender (get employer contract-data))
            ERR_NOT_AUTHORIZED
        )
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (> due-date current-block) ERR_CONTRACT_EXPIRED)
        (asserts! (is-eq (get status contract-data) STATUS_CREATED)
            ERR_INVALID_STATUS
        )

        (map-set milestones milestone-id {
            contract-id: contract-id,
            title: title,
            description: description,
            amount: amount,
            status: MILESTONE_PENDING,
            due-date: due-date,
            completed-at: none,
            approved-at: none,
        })

        (add-milestone-to-contract contract-id milestone-id)
        (var-set next-milestone-id (+ milestone-id u1))

        (ok milestone-id)
    )
)

(define-public (activate-contract (contract-id uint))
    (let (
            (contract-data (unwrap! (get-contract contract-id) ERR_CONTRACT_NOT_FOUND))
            (milestones-list (get-contract-milestones contract-id))
        )
        (asserts! (is-eq tx-sender (get employer contract-data))
            ERR_NOT_AUTHORIZED
        )
        (asserts! (is-eq (get status contract-data) STATUS_CREATED)
            ERR_INVALID_STATUS
        )
        (asserts! (> (len milestones-list) u0) ERR_MILESTONE_NOT_FOUND)

        (map-set contracts contract-id
            (merge contract-data { status: STATUS_ACTIVE })
        )

        (ok true)
    )
)

(define-public (complete-milestone (milestone-id uint))
    (let (
            (milestone-data (unwrap! (get-milestone milestone-id) ERR_MILESTONE_NOT_FOUND))
            (contract-data (unwrap! (get-contract (get contract-id milestone-data))
                ERR_CONTRACT_NOT_FOUND
            ))
            (current-block u1000)
        )
        (asserts! (is-eq tx-sender (get contractor contract-data))
            ERR_NOT_AUTHORIZED
        )
        (asserts! (is-eq (get status milestone-data) MILESTONE_PENDING)
            ERR_INVALID_STATUS
        )
        (asserts! (is-eq (get status contract-data) STATUS_ACTIVE)
            ERR_INVALID_STATUS
        )

        (map-set milestones milestone-id
            (merge milestone-data {
                status: MILESTONE_COMPLETED,
                completed-at: (some current-block),
            })
        )

        (ok true)
    )
)

(define-public (approve-milestone (milestone-id uint))
    (let (
            (milestone-data (unwrap! (get-milestone milestone-id) ERR_MILESTONE_NOT_FOUND))
            (contract-data (unwrap! (get-contract (get contract-id milestone-data))
                ERR_CONTRACT_NOT_FOUND
            ))
            (current-block u1000)
            (milestone-amount (get amount milestone-data))
            (contractor (get contractor contract-data))
        )
        (asserts! (is-eq tx-sender (get employer contract-data))
            ERR_NOT_AUTHORIZED
        )
        (asserts! (is-eq (get status milestone-data) MILESTONE_COMPLETED)
            ERR_INVALID_STATUS
        )
        (asserts! (is-eq (get status contract-data) STATUS_ACTIVE)
            ERR_INVALID_STATUS
        )

        (try! (as-contract (stx-transfer? milestone-amount tx-sender contractor)))

        (map-set milestones milestone-id
            (merge milestone-data {
                status: MILESTONE_APPROVED,
                approved-at: (some current-block),
            })
        )

        (map-set contracts (get contract-id milestone-data)
            (merge contract-data { paid-amount: (+ (get paid-amount contract-data) milestone-amount) })
        )

        (ok true)
    )
)

(define-public (complete-contract (contract-id uint))
    (let (
            (contract-data (unwrap! (get-contract contract-id) ERR_CONTRACT_NOT_FOUND))
            (milestones-list (get-contract-milestones contract-id))
        )
        (asserts!
            (or (is-eq tx-sender (get employer contract-data)) (is-eq tx-sender (get contractor contract-data)))
            ERR_NOT_AUTHORIZED
        )
        (asserts! (is-eq (get status contract-data) STATUS_ACTIVE)
            ERR_INVALID_STATUS
        )
        (asserts!
            (is-eq (get paid-amount contract-data)
                (get total-amount contract-data)
            )
            ERR_INVALID_STATUS
        )

        (map-set contracts contract-id
            (merge contract-data { status: STATUS_COMPLETED })
        )

        (ok true)
    )
)

(define-public (cancel-contract (contract-id uint))
    (let (
            (contract-data (unwrap! (get-contract contract-id) ERR_CONTRACT_NOT_FOUND))
            (remaining-amount (- (get total-amount contract-data) (get paid-amount contract-data)))
            (employer (get employer contract-data))
        )
        (asserts! (is-eq tx-sender employer) ERR_NOT_AUTHORIZED)
        (asserts! (not (is-eq (get status contract-data) STATUS_COMPLETED))
            ERR_ALREADY_COMPLETED
        )

        (if (> remaining-amount u0)
            (try! (as-contract (stx-transfer? remaining-amount tx-sender employer)))
            true
        )

        (map-set contracts contract-id
            (merge contract-data { status: STATUS_CANCELLED })
        )

        (ok true)
    )
)

(define-public (raise-dispute
        (contract-id uint)
        (milestone-id (optional uint))
        (reason (string-ascii 512))
    )
    (let (
            (contract-data (unwrap! (get-contract contract-id) ERR_CONTRACT_NOT_FOUND))
            (dispute-id (var-get next-contract-id))
            (current-block u1000)
        )
        (asserts!
            (or (is-eq tx-sender (get employer contract-data)) (is-eq tx-sender (get contractor contract-data)))
            ERR_NOT_AUTHORIZED
        )
        (asserts! (is-eq (get status contract-data) STATUS_ACTIVE)
            ERR_INVALID_STATUS
        )

        (map-set disputes dispute-id {
            contract-id: contract-id,
            milestone-id: milestone-id,
            raised-by: tx-sender,
            reason: reason,
            status: u0,
            created-at: current-block,
            resolved-at: none,
        })

        (map-set contracts contract-id
            (merge contract-data { status: STATUS_DISPUTED })
        )

        (ok dispute-id)
    )
)
