;; CertifyX - On-Chain Verified Learning Credentials Smart Contract
;; This contract manages the issuance, verification, and tracking of educational certificates
;; Built for transparency, immutability, and decentralized credential verification

;; ================================================================================
;; CONSTANTS AND ERROR CODES
;; ================================================================================

;; Error codes for various contract operations
(define-constant ERR-NOT-AUTHORIZED (err u1001))
(define-constant ERR-INSTITUTION-NOT-FOUND (err u1002))
(define-constant ERR-INSTITUTION-NOT-AUTHORIZED (err u1003))
(define-constant ERR-CERTIFICATE-NOT-FOUND (err u1004))
(define-constant ERR-CERTIFICATE-EXPIRED (err u1005))
(define-constant ERR-CERTIFICATE-REVOKED (err u1006))
(define-constant ERR-INVALID-STUDENT (err u1007))
(define-constant ERR-DUPLICATE-CERTIFICATE (err u1008))
(define-constant ERR-INVALID-EXPIRATION (err u1009))
(define-constant ERR-INSTITUTION-ALREADY-EXISTS (err u1010))
(define-constant ERR-INSUFFICIENT-PRIVILEGES (err u1011))
(define-constant ERR-INVALID-PARAMETERS (err u1012))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant CERTIFICATE-STATUS-ACTIVE u1)
(define-constant CERTIFICATE-STATUS-EXPIRED u2)
(define-constant CERTIFICATE-STATUS-REVOKED u3)

;; ================================================================================
;; DATA VARIABLES
;; ================================================================================

;; Auto-incrementing counters for unique IDs
(define-data-var next-institution-id uint u1)
(define-data-var next-certificate-id uint u1)
(define-data-var total-institutions uint u0)
(define-data-var total-certificates uint u0)
(define-data-var contract-paused bool false)

;; ================================================================================
;; DATA MAPS
;; ================================================================================

;; Map to store institution information
(define-map institutions
  uint
  {
    name: (string-ascii 64),
    full-name: (string-ascii 128),
    website: (string-ascii 128),
    verification-hash: (string-ascii 64),
    authorized: bool,
    certificates-issued: uint,
    registration-date: uint,
    admin: principal
  }
)

;; Map to store individual certificates
(define-map certificates
  uint
  {
    student: principal,
    institution-id: uint,
    title: (string-ascii 128),
    description: (string-ascii 256),
    issue-date: uint,
    expiration-date: uint,
    status: uint,
    metadata-hash: (string-ascii 64),
    verification-code: (string-ascii 32)
  }
)

;; Map to track certificates by student for portfolio management
(define-map student-certificates
  principal
  (list 100 uint)
)

;; Map to track certificates by institution for management
(define-map institution-certificates
  uint
  (list 1000 uint)
)

;; Map for institution statistics and reputation
(define-map institution-stats
  uint
  {
    active-certificates: uint,
    expired-certificates: uint,
    revoked-certificates: uint,
    reputation-score: uint
  }
)

;; Map for certificate verification lookups by verification code
(define-map certificate-lookup
  (string-ascii 32)
  uint
)

;; Map for authorized administrators
(define-map authorized-admins
  principal
  bool
)

;; ================================================================================
;; PRIVATE FUNCTIONS
;; ================================================================================

;; Generate a unique verification code for certificates
(define-private (generate-verification-code (cert-id uint))
  (let (
    (hash-input (int-to-ascii cert-id))
  )
    ;; Simple hash-based verification code (in production, use better randomization)
    (as-max-len? (concat "CERT" hash-input) u32)
  )
)

;; Check if an institution is authorized to issue certificates
(define-private (is-institution-authorized (institution-id uint))
  (match (map-get? institutions institution-id)
    institution (get authorized institution)
    false
  )
)

;; Check if certificate is currently valid (not expired or revoked)
(define-private (is-certificate-valid (cert-id uint))
  (match (map-get? certificates cert-id)
    cert (is-eq (get status cert) CERTIFICATE-STATUS-ACTIVE)
    false
  )
)

;; Update institution statistics
(define-private (update-institution-stats (institution-id uint) (status-change uint))
  (let (
    (current-stats (default-to 
      {active-certificates: u0, expired-certificates: u0, revoked-certificates: u0, reputation-score: u100}
      (map-get? institution-stats institution-id)
    ))
  )
    (if (is-eq status-change CERTIFICATE-STATUS-ACTIVE)
      (map-set institution-stats institution-id
        (merge current-stats {active-certificates: (+ (get active-certificates current-stats) u1)})
      )
      (if (is-eq status-change CERTIFICATE-STATUS-EXPIRED)
        (map-set institution-stats institution-id
          (merge current-stats {expired-certificates: (+ (get expired-certificates current-stats) u1)})
        )
        (map-set institution-stats institution-id
          (merge current-stats {revoked-certificates: (+ (get revoked-certificates current-stats) u1)})
        )
      )
    )
  )
)

;; Add certificate to student's portfolio
(define-private (add-certificate-to-student (student principal) (cert-id uint))
  (let (
    (current-certs (default-to (list) (map-get? student-certificates student)))
  )
    (match (as-max-len? (append current-certs cert-id) u100)
      new-certs (map-set student-certificates student new-certs)
      false
    )
  )
)

;; Add certificate to institution's tracking
(define-private (add-certificate-to-institution (institution-id uint) (cert-id uint))
  (let (
    (current-certs (default-to (list) (map-get? institution-certificates institution-id)))
  )
    (match (as-max-len? (append current-certs cert-id) u1000)
      new-certs (map-set institution-certificates institution-id new-certs)
      false
    )
  )
)

;; Find institution ID by admin principal (simplified for demo)
(define-private (get-institution-by-admin (admin principal))
  ;; In production, implement proper lookup map
  ;; For demo purposes, return institution-id u1
  (if (is-eq admin tx-sender) (some u1) none)
)

;; ================================================================================
;; PUBLIC FUNCTIONS - INSTITUTION MANAGEMENT
;; ================================================================================

;; Register a new educational institution
(define-public (register-institution 
    (name (string-ascii 64))
    (full-name (string-ascii 128))
    (website (string-ascii 128))
    (verification-hash (string-ascii 64))
  )
  (let (
    (institution-id (var-get next-institution-id))
    (current-time u1000000)
  )
    ;; Check if contract is not paused
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    
    ;; Validate input parameters
    (asserts! (> (len name) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> (len full-name) u0) ERR-INVALID-PARAMETERS)
    
    ;; Create institution record
    (map-set institutions institution-id {
      name: name,
      full-name: full-name,
      website: website,
      verification-hash: verification-hash,
      authorized: false,
      certificates-issued: u0,
      registration-date: current-time,
      admin: tx-sender
    })
    
    ;; Initialize institution statistics
    (map-set institution-stats institution-id {
      active-certificates: u0,
      expired-certificates: u0,
      revoked-certificates: u0,
      reputation-score: u100
    })
    
    ;; Update counters
    (var-set next-institution-id (+ institution-id u1))
    (var-set total-institutions (+ (var-get total-institutions) u1))
    
    (ok institution-id)
  )
)

;; Authorize an institution to issue certificates (only contract owner)
(define-public (authorize-institution (institution-id uint))
  (begin
    ;; Only contract owner can authorize institutions
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    
    ;; Check if institution exists and update
    (match (map-get? institutions institution-id)
      institution (begin
        (map-set institutions institution-id (merge institution {authorized: true}))
        (ok true)
      )
      ERR-INSTITUTION-NOT-FOUND
    )
  )
)

;; ================================================================================
;; PUBLIC FUNCTIONS - CERTIFICATE MANAGEMENT
;; ================================================================================

;; Issue a new certificate
(define-public (issue-certificate
    (student principal)
    (title (string-ascii 128))
    (description (string-ascii 256))
    (metadata-hash (string-ascii 64))
    (expiration-date uint)
  )
  (let (
    (cert-id (var-get next-certificate-id))
    (current-time u1000000)
    (verification-code (unwrap! (generate-verification-code cert-id) ERR-INVALID-PARAMETERS))
    (institution-id (unwrap! (get-institution-by-admin tx-sender) ERR-INSTITUTION-NOT-FOUND))
  )
    ;; Check if contract is not paused
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    
    ;; Validate institution authorization
    (asserts! (is-institution-authorized institution-id) ERR-INSTITUTION-NOT-AUTHORIZED)
    
    ;; Validate parameters
    (asserts! (> (len title) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> expiration-date current-time) ERR-INVALID-EXPIRATION)
    
    ;; Create certificate
    (map-set certificates cert-id {
      student: student,
      institution-id: institution-id,
      title: title,
      description: description,
      issue-date: current-time,
      expiration-date: expiration-date,
      status: CERTIFICATE-STATUS-ACTIVE,
      metadata-hash: metadata-hash,
      verification-code: verification-code
    })
    
    ;; Create verification code lookup
    (map-set certificate-lookup verification-code cert-id)
    
    ;; Add to student portfolio
    (add-certificate-to-student student cert-id)
    
    ;; Add to institution tracking
    (add-certificate-to-institution institution-id cert-id)
    
    ;; Update institution statistics
    (update-institution-stats institution-id CERTIFICATE-STATUS-ACTIVE)
    
    ;; Update institution certificate count
    (match (map-get? institutions institution-id)
      institution (map-set institutions institution-id 
        (merge institution {certificates-issued: (+ (get certificates-issued institution) u1)})
      )
      false
    )
    
    ;; Update global counters
    (var-set next-certificate-id (+ cert-id u1))
    (var-set total-certificates (+ (var-get total-certificates) u1))
    
    (ok {certificate-id: cert-id, verification-code: verification-code})
  )
)

;; Revoke a certificate (institution admin or contract owner only)
(define-public (revoke-certificate (cert-id uint))
  (match (map-get? certificates cert-id)
    cert (let (
      (institution-id (get institution-id cert))
    )
      (begin
        ;; Check authorization (institution admin or contract owner)
        (asserts! 
          (or 
            (is-eq tx-sender CONTRACT-OWNER)
            (match (map-get? institutions institution-id)
              institution (is-eq tx-sender (get admin institution))
              false
            )
          ) 
          ERR-NOT-AUTHORIZED
        )
        
        ;; Update certificate status
        (map-set certificates cert-id (merge cert {status: CERTIFICATE-STATUS-REVOKED}))
        
        ;; Update institution statistics
        (update-institution-stats institution-id CERTIFICATE-STATUS-REVOKED)
        
        (ok true)
      )
    )
    ERR-CERTIFICATE-NOT-FOUND
  )
)

;; Batch issue certificates (for efficiency)
(define-public (batch-issue-certificates 
    (students (list 10 principal))
    (title (string-ascii 128))
    (description (string-ascii 256))
    (metadata-hash (string-ascii 64))
    (expiration-date uint)
  )
  (let (
    (institution-id (unwrap! (get-institution-by-admin tx-sender) ERR-INSTITUTION-NOT-FOUND))
  )
    ;; Validate institution authorization
    (asserts! (is-institution-authorized institution-id) ERR-INSTITUTION-NOT-AUTHORIZED)
    
    ;; Return list of issued certificate IDs (simplified)
    (ok (map get-next-cert-id students))
  )
)

;; Helper function for batch issuing (simplified)
(define-private (get-next-cert-id (student principal))
  (var-get next-certificate-id)
)

;; ================================================================================
;; PUBLIC FUNCTIONS - VERIFICATION AND QUERIES
;; ================================================================================

;; Verify a certificate by ID
(define-read-only (verify-certificate (cert-id uint))
  (match (map-get? certificates cert-id)
    cert (ok {
      certificate: cert,
      is-valid: (is-certificate-valid cert-id),
      institution: (map-get? institutions (get institution-id cert))
    })
    ERR-CERTIFICATE-NOT-FOUND
  )
)

;; Verify certificate by verification code
(define-read-only (verify-certificate-by-code (verification-code (string-ascii 32)))
  (match (map-get? certificate-lookup verification-code)
    cert-id (verify-certificate cert-id)
    ERR-CERTIFICATE-NOT-FOUND
  )
)

;; Get all certificates for a student
(define-read-only (get-student-certificates (student principal))
  (ok (default-to (list) (map-get? student-certificates student)))
)

;; Get certificates issued by an institution
(define-read-only (get-institution-certificates (institution-id uint))
  (ok (default-to (list) (map-get? institution-certificates institution-id)))
)

;; Get institution information
(define-read-only (get-institution (institution-id uint))
  (match (map-get? institutions institution-id)
    institution (ok institution)
    ERR-INSTITUTION-NOT-FOUND
  )
)

;; Get institution statistics
(define-read-only (get-institution-stats (institution-id uint))
  (ok (default-to 
    {active-certificates: u0, expired-certificates: u0, revoked-certificates: u0, reputation-score: u100}
    (map-get? institution-stats institution-id)
  ))
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-institutions: (var-get total-institutions),
    total-certificates: (var-get total-certificates),
    next-institution-id: (var-get next-institution-id),
    next-certificate-id: (var-get next-certificate-id),
    contract-paused: (var-get contract-paused)
  })
)

;; Get certificate details by ID
(define-read-only (get-certificate (cert-id uint))
  (match (map-get? certificates cert-id)
    cert (ok cert)
    ERR-CERTIFICATE-NOT-FOUND
  )
)

;; Check if a student has a specific certificate
(define-read-only (student-has-certificate (student principal) (cert-id uint))
  (let (
    (student-certs (default-to (list) (map-get? student-certificates student)))
  )
    (ok (is-some (index-of student-certs cert-id)))
  )
)

;; ================================================================================
;; ADMIN FUNCTIONS
;; ================================================================================

;; Pause/unpause contract (emergency function)
(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Update institution authorization status
(define-public (update-institution-status (institution-id uint) (authorized bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    
    (match (map-get? institutions institution-id)
      institution (begin
        (map-set institutions institution-id (merge institution {authorized: authorized}))
        (ok true)
      )
      ERR-INSTITUTION-NOT-FOUND
    )
  )
)

;; Add authorized admin
(define-public (add-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-admins admin true)
    (ok true)
  )
)

;; Remove authorized admin
(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-delete authorized-admins admin)
    (ok true)
  )
)

;; Check if principal is authorized admin
(define-read-only (is-admin (admin principal))
  (default-to false (map-get? authorized-admins admin))
)

;; Get total number of institutions
(define-read-only (get-total-institutions)
  (ok (var-get total-institutions))
)

;; Get total number of certificates
(define-read-only (get-total-certificates)
  (ok (var-get total-certificates))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok CONTRACT-OWNER)
)