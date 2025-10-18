;; title: renewable-energy
;; version: 1.0.0
;; summary: IP Registry for Clean Energy Technology and Sustainable Innovation Patents
;; description: A smart contract for registering, managing, and transferring intellectual property rights
;;              for renewable energy technologies and sustainable innovations on the Stacks blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var patent-nonce uint u0)

;; data maps
;;
;; Map to store patent details
(define-map patents
    { patent-id: uint }
    {
        title: (string-ascii 256),
        description: (string-utf8 1024),
        owner: principal,
        inventor: principal,
        filing-date: uint,
        category: (string-ascii 64),
        status: (string-ascii 20),
        ipfs-hash: (optional (string-ascii 64))
    }
)

;; Map to track patents owned by each principal
(define-map owner-patents
    { owner: principal, patent-id: uint }
    { active: bool }
)

;; Map to store patent transfer history
(define-map transfer-history
    { patent-id: uint, transfer-index: uint }
    {
        from: principal,
        to: principal,
        timestamp: uint
    }
)

;; Map to track number of transfers per patent
(define-map transfer-count
    { patent-id: uint }
    { count: uint }
)

;; public functions
;;

;; Register a new patent
(define-public (register-patent
    (title (string-ascii 256))
    (description (string-utf8 1024))
    (category (string-ascii 64))
    (ipfs-hash (optional (string-ascii 64))))
    (let
        (
            (patent-id (+ (var-get patent-nonce) u1))
            (current-block block-height)
        )
        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)
        (asserts! (> (len category) u0) err-invalid-input)

        ;; Store patent details
        (map-set patents
            { patent-id: patent-id }
            {
                title: title,
                description: description,
                owner: tx-sender,
                inventor: tx-sender,
                filing-date: current-block,
                category: category,
                status: "active",
                ipfs-hash: ipfs-hash
            }
        )

        ;; Track ownership
        (map-set owner-patents
            { owner: tx-sender, patent-id: patent-id }
            { active: true }
        )

        ;; Initialize transfer count
        (map-set transfer-count
            { patent-id: patent-id }
            { count: u0 }
        )

        ;; Increment nonce
        (var-set patent-nonce patent-id)

        (ok patent-id)
    )
)

;; Transfer patent ownership
(define-public (transfer-patent (patent-id uint) (new-owner principal))
    (let
        (
            (patent (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found))
            (current-owner (get owner patent))
            (transfer-idx (default-to u0 (get count (map-get? transfer-count { patent-id: patent-id }))))
            (new-transfer-idx (+ transfer-idx u1))
        )
        ;; Verify caller is current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Validate new owner
        (asserts! (not (is-eq new-owner current-owner)) err-invalid-input)

        ;; Update patent owner
        (map-set patents
            { patent-id: patent-id }
            (merge patent { owner: new-owner })
        )

        ;; Update ownership tracking - remove from old owner
        (map-set owner-patents
            { owner: current-owner, patent-id: patent-id }
            { active: false }
        )

        ;; Add to new owner
        (map-set owner-patents
            { owner: new-owner, patent-id: patent-id }
            { active: true }
        )

        ;; Record transfer history
        (map-set transfer-history
            { patent-id: patent-id, transfer-index: new-transfer-idx }
            {
                from: current-owner,
                to: new-owner,
                timestamp: block-height
            }
        )

        ;; Update transfer count
        (map-set transfer-count
            { patent-id: patent-id }
            { count: new-transfer-idx }
        )

        (ok true)
    )
)

;; Update patent status (active, expired, revoked)
(define-public (update-patent-status (patent-id uint) (new-status (string-ascii 20)))
    (let
        (
            (patent (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found))
            (current-owner (get owner patent))
        )
        ;; Verify caller is owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update status
        (map-set patents
            { patent-id: patent-id }
            (merge patent { status: new-status })
        )

        (ok true)
    )
)

;; Update patent IPFS hash (for additional documentation)
(define-public (update-ipfs-hash (patent-id uint) (new-hash (string-ascii 64)))
    (let
        (
            (patent (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found))
            (current-owner (get owner patent))
        )
        ;; Verify caller is owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update IPFS hash
        (map-set patents
            { patent-id: patent-id }
            (merge patent { ipfs-hash: (some new-hash) })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get patent details by ID
(define-read-only (get-patent (patent-id uint))
    (ok (map-get? patents { patent-id: patent-id }))
)

;; Get patent owner
(define-read-only (get-patent-owner (patent-id uint))
    (ok (get owner (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found)))
)

;; Check if a principal owns a specific patent
(define-read-only (is-patent-owner (owner principal) (patent-id uint))
    (ok (default-to false (get active (map-get? owner-patents { owner: owner, patent-id: patent-id }))))
)

;; Get total number of patents registered
(define-read-only (get-total-patents)
    (ok (var-get patent-nonce))
)

;; Get transfer history for a patent
(define-read-only (get-transfer (patent-id uint) (transfer-index uint))
    (ok (map-get? transfer-history { patent-id: patent-id, transfer-index: transfer-index }))
)

;; Get total number of transfers for a patent
(define-read-only (get-transfer-count (patent-id uint))
    (ok (default-to u0 (get count (map-get? transfer-count { patent-id: patent-id }))))
)

;; Get patent status
(define-read-only (get-patent-status (patent-id uint))
    (ok (get status (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found)))
)

;; Get patent category
(define-read-only (get-patent-category (patent-id uint))
    (ok (get category (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found)))
)

;; private functions
;;
