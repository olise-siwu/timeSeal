;; title: timeSeal
;; version: 1.0.0
;; summary: Immutable on-chain document hash registry with chronological timestamp proof
;; description: Creates an immutable on-chain hash of a document, serving as a cryptographic
;;              proof of existence and validating its chronological timestamp without revealing content.

;; constants
(define-constant ERR_ALREADY_SEALED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_UNAUTHORIZED (err u102))

;; data maps
;; Store document seals: hash -> seal data
(define-map document-seals
  (buff 32)  ;; document hash (SHA-256)
  {
    owner: principal,
    block-height: uint,
    timestamp: uint,
    metadata: (optional (string-utf8 256))
  }
)

;; Track seals by owner for easy querying
(define-map owner-seal-count principal uint)

;; public functions

;; Seal a document hash on-chain
;; @param document-hash: SHA-256 hash of the document (32 bytes)
;; @param metadata: Optional metadata string (max 256 chars)
;; @returns: (ok true) on success, error code if already sealed
(define-public (seal-document (document-hash (buff 32)) (metadata (optional (string-utf8 256))))
  (let
    (
      (caller tx-sender)
      (existing-seal (map-get? document-seals document-hash))
    )
    ;; Check if document hash already sealed
    (asserts! (is-none existing-seal) ERR_ALREADY_SEALED)

    ;; Store the seal
    (map-set document-seals document-hash {
      owner: caller,
      block-height: burn-block-height,
      timestamp: burn-block-height,
      metadata: metadata
    })

    ;; Update owner's seal count
    (map-set owner-seal-count caller
      (+ (default-to u0 (map-get? owner-seal-count caller)) u1))

    (ok true)
  )
)

;; Seal a document with a simple hash (no metadata)
;; @param document-hash: SHA-256 hash of the document (32 bytes)
;; @returns: (ok true) on success, error code if already sealed
(define-public (seal-document-simple (document-hash (buff 32)))
  (seal-document document-hash none)
)

;; read only functions

;; Verify a document seal exists and retrieve its data
;; @param document-hash: SHA-256 hash to verify
;; @returns: seal data if found, ERR_NOT_FOUND otherwise
(define-read-only (verify-seal (document-hash (buff 32)))
  (match (map-get? document-seals document-hash)
    seal-data (ok seal-data)
    ERR_NOT_FOUND
  )
)

;; Get the owner of a sealed document
;; @param document-hash: SHA-256 hash to query
;; @returns: owner principal if found, ERR_NOT_FOUND otherwise
(define-read-only (get-seal-owner (document-hash (buff 32)))
  (match (map-get? document-seals document-hash)
    seal-data (ok (get owner seal-data))
    ERR_NOT_FOUND
  )
)

;; Get the timestamp when document was sealed
;; @param document-hash: SHA-256 hash to query
;; @returns: timestamp if found, ERR_NOT_FOUND otherwise
(define-read-only (get-seal-timestamp (document-hash (buff 32)))
  (match (map-get? document-seals document-hash)
    seal-data (ok (get timestamp seal-data))
    ERR_NOT_FOUND
  )
)

;; Get the block height when document was sealed
;; @param document-hash: SHA-256 hash to query
;; @returns: block height if found, ERR_NOT_FOUND otherwise
(define-read-only (get-seal-block-height (document-hash (buff 32)))
  (match (map-get? document-seals document-hash)
    seal-data (ok (get block-height seal-data))
    ERR_NOT_FOUND
  )
)

;; Get metadata for a sealed document
;; @param document-hash: SHA-256 hash to query
;; @returns: metadata if found, ERR_NOT_FOUND otherwise
(define-read-only (get-seal-metadata (document-hash (buff 32)))
  (match (map-get? document-seals document-hash)
    seal-data (ok (get metadata seal-data))
    ERR_NOT_FOUND
  )
)

;; Check if a document hash has been sealed
;; @param document-hash: SHA-256 hash to check
;; @returns: true if sealed, false otherwise
(define-read-only (is-sealed (document-hash (buff 32)))
  (is-some (map-get? document-seals document-hash))
)

;; Get total number of seals created by an owner
;; @param owner: principal to query
;; @returns: number of seals created by owner
(define-read-only (get-owner-seal-count (owner principal))
  (default-to u0 (map-get? owner-seal-count owner))
)
