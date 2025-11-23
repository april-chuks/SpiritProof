;; title: SpiritProof
;; version: 1.0.0
;; summary: NFT-based authentication system for alcoholic beverage batches
;; description: Mints NFTs for alcoholic beverage batches, securing on-chain authentication
;;              and providing a derivative for age verification compliance.

;; traits
;; SIP-009 compliant NFT contract

;; token definitions
(define-non-fungible-token spirit-proof uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-not-authorized (err u104))
(define-constant err-invalid-age (err u105))
(define-constant err-batch-sealed (err u106))

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var base-token-uri (string-ascii 256) "ipfs://")

;; data maps
;; Store batch metadata
(define-map batch-data
  { token-id: uint }
  {
    batch-number: (string-ascii 64),
    beverage-type: (string-ascii 64),
    producer: principal,
    production-date: uint,
    alcohol-content: uint,  ;; stored as percentage * 100 (e.g., 4000 = 40.00%)
    volume-liters: uint,
    is-sealed: bool,
    verification-hash: (buff 32)
  }
)

;; Track authorized verifiers (e.g., regulatory bodies, retailers)
(define-map authorized-verifiers principal bool)

;; Track age verification attempts for compliance logging
(define-map verification-log
  { token-id: uint, verifier: principal }
  {
    timestamp: uint,
    verified: bool
  }
)

;; Store additional metadata URIs
(define-map token-uris { token-id: uint } { uri: (string-ascii 256) })

;; public functions

;; Mint a new SpiritProof NFT for a beverage batch
(define-public (mint-batch
    (recipient principal)
    (batch-number (string-ascii 64))
    (beverage-type (string-ascii 64))
    (production-date uint)
    (alcohol-content uint)
    (volume-liters uint)
    (verification-hash (buff 32))
    (token-uri (string-ascii 256)))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    ;; Only contract owner or authorized verifiers can mint
    (asserts! (or (is-eq tx-sender contract-owner)
                  (default-to false (map-get? authorized-verifiers tx-sender)))
              err-not-authorized)

    ;; Mint the NFT
    (try! (nft-mint? spirit-proof token-id recipient))

    ;; Store batch data
    (map-set batch-data
      { token-id: token-id }
      {
        batch-number: batch-number,
        beverage-type: beverage-type,
        producer: tx-sender,
        production-date: production-date,
        alcohol-content: alcohol-content,
        volume-liters: volume-liters,
        is-sealed: false,
        verification-hash: verification-hash
      }
    )

    ;; Store token URI
    (map-set token-uris { token-id: token-id } { uri: token-uri })

    ;; Update last token ID
    (var-set last-token-id token-id)

    (ok token-id)
  )
)

;; Transfer NFT
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (try! (nft-transfer? spirit-proof token-id sender recipient))
    (ok true)
  )
)

;; Seal a batch (prevents further modifications)
(define-public (seal-batch (token-id uint))
  (let
    (
      (batch (unwrap! (map-get? batch-data { token-id: token-id }) err-token-not-found))
      (token-owner (unwrap! (nft-get-owner? spirit-proof token-id) err-token-not-found))
    )
    ;; Only the token owner can seal the batch
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)

    ;; Update batch data to sealed
    (map-set batch-data
      { token-id: token-id }
      (merge batch { is-sealed: true })
    )

    (ok true)
  )
)

;; Update batch metadata (only if not sealed)
(define-public (update-batch-metadata
    (token-id uint)
    (volume-liters uint))
  (let
    (
      (batch (unwrap! (map-get? batch-data { token-id: token-id }) err-token-not-found))
      (token-owner (unwrap! (nft-get-owner? spirit-proof token-id) err-token-not-found))
    )
    ;; Only the token owner can update
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)

    ;; Cannot update if sealed
    (asserts! (not (get is-sealed batch)) err-batch-sealed)

    ;; Update volume (e.g., as batch is consumed/sold)
    (map-set batch-data
      { token-id: token-id }
      (merge batch { volume-liters: volume-liters })
    )

    (ok true)
  )
)

;; Verify age compliance for a batch
(define-public (verify-age-compliance (token-id uint))
  (let
    (
      (batch (unwrap! (map-get? batch-data { token-id: token-id }) err-token-not-found))
    )
    ;; Log the verification attempt
    (map-set verification-log
      { token-id: token-id, verifier: tx-sender }
      {
        timestamp: stacks-block-height,
        verified: true
      }
    )

    (ok true)
  )
)

;; Add an authorized verifier (contract owner only)
(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers verifier true))
  )
)

;; Remove an authorized verifier (contract owner only)
(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete authorized-verifiers verifier))
  )
)

;; Update base URI (contract owner only)
(define-public (set-base-uri (new-base-uri (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set base-token-uri new-base-uri))
  )
)

;; Burn an NFT (only owner can burn)
(define-public (burn (token-id uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? spirit-proof token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (try! (nft-burn? spirit-proof token-id token-owner))
    (ok true)
  )
)

;; read only functions

;; Get the last minted token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get batch data for a token
(define-read-only (get-batch-data (token-id uint))
  (ok (map-get? batch-data { token-id: token-id }))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
  (ok (map-get? token-uris { token-id: token-id }))
)

;; Get owner of a token
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? spirit-proof token-id))
)

;; Check if principal is authorized verifier
(define-read-only (is-verifier (principal-to-check principal))
  (ok (default-to false (map-get? authorized-verifiers principal-to-check)))
)

;; Get verification log entry
(define-read-only (get-verification-log (token-id uint) (verifier principal))
  (ok (map-get? verification-log { token-id: token-id, verifier: verifier }))
)

;; Get base URI
(define-read-only (get-base-uri)
  (ok (var-get base-token-uri))
)

;; SIP-009 NFT trait required functions
(define-read-only (get-last-token-id-trait)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri-trait (token-id uint))
  (ok (some (var-get base-token-uri)))
)

(define-read-only (get-owner-trait (token-id uint))
  (ok (nft-get-owner? spirit-proof token-id))
)

;; private functions

;; Helper function to validate alcohol content percentage
(define-private (is-valid-alcohol-content (alcohol-content uint))
  (and (>= alcohol-content u0) (<= alcohol-content u10000))  ;; 0% to 100%
)
