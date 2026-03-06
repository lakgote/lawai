;; AI-Driven Legal Document Validator (LawAI)
;; A comprehensive smart contract system for validating legal documents,
;; ensuring compliance, managing document lifecycle, and tracking validation history.
;; This contract provides secure document validation with AI-driven compliance checking.

;; Contract deployer
(define-constant contract-owner tx-sender)

;; Error constants
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-document (err u102))
(define-constant err-already-validated (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-insufficient-fee (err u106))
(define-constant err-validator-not-certified (err u107))
(define-constant err-document-expired (err u108))
(define-constant err-invalid-hash (err u109))
(define-constant err-validation-failed (err u110))

;; Data structures for document validation
(define-map documents
  { document-id: uint }
  {
    owner: principal,
    document-hash: (string-ascii 64),
    document-type: (string-ascii 50),
    status: (string-ascii 20),
    created-at: uint,
    validated-at: (optional uint),
    validator: (optional principal),
    compliance-score: (optional uint),
    expiry-date: (optional uint),
    jurisdiction: (string-ascii 30),
    version: uint
  }
)

;; Certified validators registry
(define-map certified-validators
  { validator: principal }
  {
    certification-level: uint,
    specializations: (list 10 (string-ascii 30)),
    certified-at: uint,
    total-validations: uint,
    success-rate: uint,
    active: bool
  }
)

;; Validation results storage
(define-map validation-results
  { document-id: uint, validation-id: uint }
  {
    validator: principal,
    compliance-checks: (list 20 (string-ascii 100)),
    issues-found: (list 10 (string-ascii 200)),
    recommendations: (list 10 (string-ascii 200)),
    risk-level: (string-ascii 20),
    validation-timestamp: uint,
    ai-confidence: uint
  }
)

;; Document templates for compliance checking
(define-map document-templates
  { template-type: (string-ascii 50) }
  {
    required-fields: (list 20 (string-ascii 50)),
    compliance-rules: (list 15 (string-ascii 100)),
    jurisdiction-specific: bool,
    template-version: uint,
    last-updated: uint
  }
)

;; Fee structure for validations
(define-map validation-fees
  { document-type: (string-ascii 50) }
  {
    base-fee: uint,
    complexity-multiplier: uint,
    rush-fee: uint
  }
)

;; Counter for document IDs
(define-data-var document-counter uint u0)

;; Counter for validation IDs
(define-data-var validation-counter uint u0)

;; Contract settings
(define-data-var min-compliance-score uint u70)
(define-data-var validation-fee uint u1000000)
(define-data-var contract-paused bool false)

;; Read-only functions
(define-read-only (get-document (document-id uint))
  (map-get? documents { document-id: document-id })
)

(define-read-only (get-validator-info (validator principal))
  (map-get? certified-validators { validator: validator })
)

(define-read-only (get-validation-result (document-id uint) (validation-id uint))
  (map-get? validation-results { document-id: document-id, validation-id: validation-id })
)

(define-read-only (get-document-template (template-type (string-ascii 50)))
  (map-get? document-templates { template-type: template-type })
)

(define-read-only (get-validation-fee (document-type (string-ascii 50)))
  (map-get? validation-fees { document-type: document-type })
)

(define-read-only (get-document-count)
  (var-get document-counter)
)

(define-read-only (get-validation-count)
  (var-get validation-counter)
)

(define-read-only (get-min-compliance-score)
  (var-get min-compliance-score)
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

(define-read-only (calculate-validation-fee (document-type (string-ascii 50)) (rush bool))
  (let (
    (fee-info (default-to 
      { base-fee: u1000000, complexity-multiplier: u1, rush-fee: u500000 }
      (map-get? validation-fees { document-type: document-type })
    ))
    (base-cost (* (get base-fee fee-info) (get complexity-multiplier fee-info)))
  )
    (if rush
      (+ base-cost (get rush-fee fee-info))
      base-cost
    )
  )
)

;; Private helper functions
(define-private (is-valid-hash (hash (string-ascii 64)))
  (and 
    (> (len hash) u0)
    (<= (len hash) u64)
  )
)

(define-private (is-document-expired (expiry-date (optional uint)))
  (match expiry-date
    expiry (< expiry burn-block-height)
    false
  )
)

(define-private (calculate-compliance-score (checks (list 20 (string-ascii 100))) (issues (list 10 (string-ascii 200))))
  (let (
    (total-checks (len checks))
    (total-issues (len issues))
  )
    (if (is-eq total-checks u0)
      u0
      (- u100 (* (/ (* total-issues u100) total-checks) u1))
    )
  )
)

;; Public functions
(define-public (register-document 
  (document-hash (string-ascii 64))
  (document-type (string-ascii 50))
  (jurisdiction (string-ascii 30))
  (expiry-date (optional uint))
)
  (let (
    (document-id (+ (var-get document-counter) u1))
  )
    (asserts! (not (var-get contract-paused)) (err u999))
    (asserts! (is-valid-hash document-hash) err-invalid-hash)
    (asserts! (> (len document-type) u0) err-invalid-document)
    
    (map-set documents
      { document-id: document-id }
      {
        owner: tx-sender,
        document-hash: document-hash,
        document-type: document-type,
        status: "pending",
        created-at: burn-block-height,
        validated-at: none,
        validator: none,
        compliance-score: none,
        expiry-date: expiry-date,
        jurisdiction: jurisdiction,
        version: u1
      }
    )
    
    (var-set document-counter document-id)
    (ok document-id)
  )
)

(define-public (certify-validator
  (validator principal)
  (certification-level uint)
  (specializations (list 10 (string-ascii 30)))
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= certification-level u1) (<= certification-level u5)) err-invalid-status)
    
    (map-set certified-validators
      { validator: validator }
      {
        certification-level: certification-level,
        specializations: specializations,
        certified-at: burn-block-height,
        total-validations: u0,
        success-rate: u100,
        active: true
      }
    )
    
    (ok true)
  )
)

(define-public (validate-document
  (document-id uint)
  (compliance-checks (list 20 (string-ascii 100)))
  (issues-found (list 10 (string-ascii 200)))
  (recommendations (list 10 (string-ascii 200)))
  (risk-level (string-ascii 20))
  (ai-confidence uint)
)
  (let (
    (document (unwrap! (map-get? documents { document-id: document-id }) err-not-found))
    (validator-info (unwrap! (map-get? certified-validators { validator: tx-sender }) err-validator-not-certified))
    (validation-id (+ (var-get validation-counter) u1))
    (compliance-score (calculate-compliance-score compliance-checks issues-found))
  )
    (asserts! (not (var-get contract-paused)) (err u999))
    (asserts! (get active validator-info) err-validator-not-certified)
    (asserts! (not (is-document-expired (get expiry-date document))) err-document-expired)
    (asserts! (is-eq (get status document) "pending") err-already-validated)
    (asserts! (>= ai-confidence u60) err-validation-failed)
    
    ;; Store validation results
    (map-set validation-results
      { document-id: document-id, validation-id: validation-id }
      {
        validator: tx-sender,
        compliance-checks: compliance-checks,
        issues-found: issues-found,
        recommendations: recommendations,
        risk-level: risk-level,
        validation-timestamp: burn-block-height,
        ai-confidence: ai-confidence
      }
    )
    
    ;; Update document status
    (map-set documents
      { document-id: document-id }
      (merge document {
        status: (if (>= compliance-score (var-get min-compliance-score)) "validated" "rejected"),
        validated-at: (some burn-block-height),
        validator: (some tx-sender),
        compliance-score: (some compliance-score)
      })
    )
    
    ;; Update validator stats
    (map-set certified-validators
      { validator: tx-sender }
      (merge validator-info {
        total-validations: (+ (get total-validations validator-info) u1)
      })
    )
    
    (var-set validation-counter validation-id)
    (ok { validation-id: validation-id, compliance-score: compliance-score })
  )
)

(define-public (add-document-template
  (template-type (string-ascii 50))
  (required-fields (list 20 (string-ascii 50)))
  (compliance-rules (list 15 (string-ascii 100)))
  (jurisdiction-specific bool)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set document-templates
      { template-type: template-type }
      {
        required-fields: required-fields,
        compliance-rules: compliance-rules,
        jurisdiction-specific: jurisdiction-specific,
        template-version: u1,
        last-updated: burn-block-height
      }
    )
    
    (ok true)
  )
)

(define-public (set-validation-fee
  (document-type (string-ascii 50))
  (base-fee uint)
  (complexity-multiplier uint)
  (rush-fee uint)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set validation-fees
      { document-type: document-type }
      {
        base-fee: base-fee,
        complexity-multiplier: complexity-multiplier,
        rush-fee: rush-fee
      }
    )
    
    (ok true)
  )
)

(define-public (update-document-status
  (document-id uint)
  (new-status (string-ascii 20))
)
  (let (
    (document (unwrap! (map-get? documents { document-id: document-id }) err-not-found))
  )
    (asserts! (or 
      (is-eq tx-sender (get owner document))
      (is-eq tx-sender contract-owner)
    ) err-unauthorized)
    
    (map-set documents
      { document-id: document-id }
      (merge document { status: new-status })
    )
    
    (ok true)
  )
)

(define-public (deactivate-validator (validator principal))
  (let (
    (validator-info (unwrap! (map-get? certified-validators { validator: validator }) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set certified-validators
      { validator: validator }
      (merge validator-info { active: false })
    )
    
    (ok true)
  )
)

;; Admin functions
(define-public (set-min-compliance-score (new-score uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= new-score u0) (<= new-score u100)) err-invalid-status)
    
    (var-set min-compliance-score new-score)
    (ok true)
  )
)

(define-public (pause-contract (pause bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (var-set contract-paused pause)
    (ok true)
  )
)
