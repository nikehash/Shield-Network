;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u1200))
(define-constant err-not-found (err u1201))
(define-constant err-already-verified (err u1202))
(define-constant err-already-reported (err u1203))
(define-constant err-threshold-not-met (err u1204))
(define-constant err-self-report (err u1205))
(define-constant err-invalid-parameters (err u1206))

;; Data Variables
(define-data-var verification-nonce uint u0)
(define-data-var report-nonce uint u0)
(define-data-var report-threshold uint u5) ;; Reports needed to flag as suspicious

;; Verification Status
(define-constant status-verified u1)
(define-constant status-suspicious u2)
(define-constant status-blacklisted u3)

;; Data Maps
(define-map verified-contracts
    principal
    {
        verified-by: principal,
        verified-at: uint,
        project-name: (string-ascii 64),
        project-url: (string-ascii 128),
        status: uint,
        endorsement-count: uint,
        report-count: uint,
        last-updated: uint
    }
)

(define-map user-reports
    { contract-address: principal, reporter: principal }
    {
        reported-at: uint,
        reason: (string-ascii 256),
        report-type: uint
    }
)

(define-map user-endorsements
    { contract-address: principal, endorser: principal }
    {
        endorsed-at: uint
    }
)

(define-map contract-reporters
    principal
    (list 100 principal)
)

(define-map contract-endorsers
    principal
    (list 200 principal)
)

(define-map user-verified-contracts
    principal
    (list 50 principal)
)

(define-map trusted-verifiers
    principal
    {
        added-at: uint,
        added-by: principal,
        is-active: bool
    }
)

;; Report Types
(define-constant report-phishing u1)
(define-constant report-scam u2)
(define-constant report-malicious u3)
(define-constant report-suspicious u4)

;; Private Functions
(define-private (is-trusted-verifier (verifier principal))
    (match (map-get? trusted-verifiers verifier)
        verifier-info (get is-active verifier-info)
        false
    )
)

;; Public Functions
(define-public (verify-contract
    (contract-address principal)
    (project-name (string-ascii 64))
    (project-url (string-ascii 128))
)
    (let
        (
            (verifier-contracts (default-to (list) (map-get? user-verified-contracts tx-sender)))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-trusted-verifier tx-sender)) err-owner-only)
        (asserts! (is-none (map-get? verified-contracts contract-address)) err-already-verified)
        
        (map-set verified-contracts contract-address
            {
                verified-by: tx-sender,
                verified-at: stacks-block-height,
                project-name: project-name,
                project-url: project-url,
                status: status-verified,
                endorsement-count: u0,
                report-count: u0,
                last-updated: stacks-block-height
            }
        )
        
        (map-set user-verified-contracts tx-sender 
            (unwrap-panic (as-max-len? (append verifier-contracts contract-address) u50))
        )
        (ok true)
    )
)

(define-public (report-contract (contract-address principal) (reason (string-ascii 256)) (report-type uint))
    (let
        (
            (contract-info (unwrap! (map-get? verified-contracts contract-address) err-not-found))
            (report-key { contract-address: contract-address, reporter: tx-sender })
            (reporters (default-to (list) (map-get? contract-reporters contract-address)))
            (new-report-count (+ (get report-count contract-info) u1))
        )
        (asserts! (not (is-eq tx-sender contract-address)) err-self-report)
        (asserts! (is-none (map-get? user-reports report-key)) err-already-reported)
        
        (map-set user-reports report-key
            {
                reported-at: stacks-block-height,
                reason: reason,
                report-type: report-type
            }
        )
        
        (map-set verified-contracts contract-address
            (merge contract-info 
                {
                    report-count: new-report-count,
                    status: (if (>= new-report-count (var-get report-threshold)) 
                              status-suspicious 
                              (get status contract-info)),
                    last-updated: stacks-block-height
                }
            )
        )
        
        (map-set contract-reporters contract-address 
            (unwrap-panic (as-max-len? (append reporters tx-sender) u100))
        )
        (ok new-report-count)
    )
)

(define-public (endorse-contract (contract-address principal))
    (let
        (
            (contract-info (unwrap! (map-get? verified-contracts contract-address) err-not-found))
            (endorse-key { contract-address: contract-address, endorser: tx-sender })
            (endorsers (default-to (list) (map-get? contract-endorsers contract-address)))
        )
        (asserts! (is-none (map-get? user-endorsements endorse-key)) err-already-reported)
        
        (map-set user-endorsements endorse-key { endorsed-at: stacks-block-height })
        
        (map-set verified-contracts contract-address
            (merge contract-info 
                {
                    endorsement-count: (+ (get endorsement-count contract-info) u1),
                    last-updated: stacks-block-height
                }
            )
        )
        
        (map-set contract-endorsers contract-address 
            (unwrap-panic (as-max-len? (append endorsers tx-sender) u200))
        )
        (ok true)
    )
)

(define-public (blacklist-contract (contract-address principal))
    (let
        (
            (contract-info (unwrap! (map-get? verified-contracts contract-address) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set verified-contracts contract-address
            (merge contract-info { status: status-blacklisted, last-updated: stacks-block-height })
        )
        (ok true)
    )
)

(define-public (add-trusted-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set trusted-verifiers verifier
            {
                added-at: stacks-block-height,
                added-by: tx-sender,
                is-active: true
            }
        )
        (ok true)
    )
)

(define-public (remove-trusted-verifier (verifier principal))
    (let
        (
            (verifier-info (unwrap! (map-get? trusted-verifiers verifier) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set trusted-verifiers verifier (merge verifier-info { is-active: false }))
        (ok true)
    )
)

;; Read-only Functions
(define-read-only (get-contract-info (contract-address principal))
    (map-get? verified-contracts contract-address)
)

(define-read-only (get-report-info (contract-address principal) (reporter principal))
    (map-get? user-reports { contract-address: contract-address, reporter: reporter })
)

(define-read-only (is-contract-verified (contract-address principal))
    (match (map-get? verified-contracts contract-address)
        info (ok (is-eq (get status info) status-verified))
        (ok false)
    )
)

(define-read-only (is-contract-safe (contract-address principal))
    (match (map-get? verified-contracts contract-address)
        info (ok (not (is-eq (get status info) status-blacklisted)))
        (ok true)
    )
)

(define-read-only (get-contract-reputation (contract-address principal))
    (match (map-get? verified-contracts contract-address)
        info (ok {
            endorsements: (get endorsement-count info),
            reports: (get report-count info),
            status: (get status info),
            reputation-score: (if (> (get endorsement-count info) u0)
                                (/ (* (get endorsement-count info) u100) 
                                   (+ (get endorsement-count info) (get report-count info)))
                                u0)
        })
        (err err-not-found)
    )
)

(define-read-only (get-contract-reporters (contract-address principal))
    (map-get? contract-reporters contract-address)
)

(define-read-only (get-contract-endorsers (contract-address principal))
    (map-get? contract-endorsers contract-address)
)

(define-read-only (is-trusted-verifier-check (verifier principal))
    (ok (is-trusted-verifier verifier))
)
