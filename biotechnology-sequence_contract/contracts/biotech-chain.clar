;; Biotech-Chain IP Registry Smart Contract
;; A decentralized registry for genetic sequences and biotechnology innovation protection

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-available (err u105))

;; Data Variables
(define-data-var ip-count uint u0)

;; Data Maps
(define-map ip-registry
    uint
    {
        owner: principal,
        sequence-hash: (buff 32),
        innovation-type: (string-ascii 50),
        description: (string-utf8 500),
        registration-date: uint,
        patent-expires: uint,
        is-public: bool
    }
)

(define-map owner-ips
    principal
    (list 100 uint)
)

(define-map licenses
    {ip-id: uint, licensee: principal}
    {
        granted-by: principal,
        grant-date: uint,
        expiry-date: uint,
        is-active: bool
    }
)

(define-map sequence-to-id
    (buff 32)
    uint
)

;; Read-only functions
(define-read-only (get-ip-details (ip-id uint))
    (ok (map-get? ip-registry ip-id))
)

(define-read-only (get-owner-ips (owner principal))
    (ok (default-to (list) (map-get? owner-ips owner)))
)

(define-read-only (get-license (ip-id uint) (licensee principal))
    (ok (map-get? licenses {ip-id: ip-id, licensee: licensee}))
)

(define-read-only (get-ip-count)
    (ok (var-get ip-count))
)

(define-read-only (check-sequence-exists (seq-hash (buff 32)))
    (ok (map-get? sequence-to-id seq-hash))
)

(define-read-only (is-ip-owner (ip-id uint) (user principal))
    (match (map-get? ip-registry ip-id)
        ip-data (ok (is-eq (get owner ip-data) user))
        (ok false)
    )
)

;; Public functions
(define-public (register-ip 
    (sequence-hash (buff 32))
    (innovation-type (string-ascii 50))
    (description (string-utf8 500))
    (patent-duration uint)
    (is-public bool))
    
    (let
        (
            (new-ip-id (+ (var-get ip-count) u1))
            (current-block block-height)
        )
        
        ;; Check if sequence already registered
        (asserts! (is-none (map-get? sequence-to-id sequence-hash)) err-already-exists)
        
        ;; Register the IP
        (map-set ip-registry new-ip-id
            {
                owner: tx-sender,
                sequence-hash: sequence-hash,
                innovation-type: innovation-type,
                description: description,
                registration-date: current-block,
                patent-expires: (+ current-block patent-duration),
                is-public: is-public
            }
        )
        
        ;; Map sequence hash to ID
        (map-set sequence-to-id sequence-hash new-ip-id)
        
        ;; Update owner's IP list
        (let
            (
                (current-ips (default-to (list) (map-get? owner-ips tx-sender)))
            )
            (map-set owner-ips tx-sender (unwrap-panic (as-max-len? (append current-ips new-ip-id) u100)))
        )
        
        ;; Increment counter
        (var-set ip-count new-ip-id)
        
        (ok new-ip-id)
    )
)

(define-public (transfer-ip (ip-id uint) (new-owner principal))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry ip-id) err-not-found))
        )
        
        ;; Check ownership
        (asserts! (is-eq (get owner ip-data) tx-sender) err-unauthorized)
        
        ;; Update IP owner
        (map-set ip-registry ip-id (merge ip-data {owner: new-owner}))
        
        ;; Update new owner's IP list
        (let
            (
                (new-owner-ips (default-to (list) (map-get? owner-ips new-owner)))
            )
            (map-set owner-ips new-owner (unwrap-panic (as-max-len? (append new-owner-ips ip-id) u100)))
        )
        
        (ok true)
    )
)

(define-public (grant-license 
    (ip-id uint)
    (licensee principal)
    (duration uint))
    
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry ip-id) err-not-found))
            (current-block block-height)
        )
        
        ;; Check ownership
        (asserts! (is-eq (get owner ip-data) tx-sender) err-unauthorized)
        
        ;; Check patent not expired
        (asserts! (< current-block (get patent-expires ip-data)) err-not-available)
        
        ;; Grant license
        (map-set licenses {ip-id: ip-id, licensee: licensee}
            {
                granted-by: tx-sender,
                grant-date: current-block,
                expiry-date: (+ current-block duration),
                is-active: true
            }
        )
        
        (ok true)
    )
)

(define-public (revoke-license (ip-id uint) (licensee principal))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry ip-id) err-not-found))
            (license-data (unwrap! (map-get? licenses {ip-id: ip-id, licensee: licensee}) err-not-found))
        )
        
        ;; Check ownership
        (asserts! (is-eq (get owner ip-data) tx-sender) err-unauthorized)
        
        ;; Revoke license
        (map-set licenses {ip-id: ip-id, licensee: licensee}
            (merge license-data {is-active: false})
        )
        
        (ok true)
    )
)

(define-public (update-ip-visibility (ip-id uint) (new-visibility bool))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry ip-id) err-not-found))
        )
        
        ;; Check ownership
        (asserts! (is-eq (get owner ip-data) tx-sender) err-unauthorized)
        
        ;; Update visibility
        (map-set ip-registry ip-id (merge ip-data {is-public: new-visibility}))
        
        (ok true)
    )
)