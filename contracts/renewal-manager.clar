;; Insurance Renewal Optimization Contract
;; Manages policy reviews, pricing analysis, and coverage recommendations

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))

(define-data-var policy-nonce uint u0)

(define-map policies
  { policy-id: uint }
  {
    holder: principal,
    policy-type: (string-ascii 30),
    current-premium: uint,
    expiration-date: uint,
    status: (string-ascii 20)
  }
)

(define-map renewal-recommendations
  { policy-id: uint }
  {
    suggested-premium: uint,
    coverage-adjustments: (string-ascii 100),
    risk-score: uint,
    analyst: principal,
    created-at: uint
  }
)

(define-map renewal-decisions
  { policy-id: uint }
  {
    accepted: bool,
    final-premium: uint,
    decided-at: uint,
    decided-by: principal
  }
)

(define-read-only (get-policy (policy-id uint))
  (map-get? policies { policy-id: policy-id })
)

(define-read-only (get-recommendation (policy-id uint))
  (map-get? renewal-recommendations { policy-id: policy-id })
)

(define-read-only (get-decision (policy-id uint))
  (map-get? renewal-decisions { policy-id: policy-id })
)

(define-public (register-policy (holder principal) (policy-type (string-ascii 30)) (premium uint) (expiration uint))
  (let
    (
      (new-id (+ (var-get policy-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set policies
      { policy-id: new-id }
      {
        holder: holder,
        policy-type: policy-type,
        current-premium: premium,
        expiration-date: expiration,
        status: "active"
      }
    )
    (var-set policy-nonce new-id)
    (ok new-id)
  )
)

(define-public (submit-renewal-recommendation (policy-id uint) (suggested-premium uint) (coverage-adjustments (string-ascii 100)) (risk-score uint))
  (let
    (
      (policy (unwrap! (map-get? policies { policy-id: policy-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set renewal-recommendations
      { policy-id: policy-id }
      {
        suggested-premium: suggested-premium,
        coverage-adjustments: coverage-adjustments,
        risk-score: risk-score,
        analyst: tx-sender,
        created-at: stacks-block-height
      }
    )
    (map-set policies
      { policy-id: policy-id }
      (merge policy { status: "under-review" })
    )
    (ok true)
  )
)

(define-public (finalize-renewal (policy-id uint) (accepted bool) (final-premium uint))
  (let
    (
      (policy (unwrap! (map-get? policies { policy-id: policy-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get holder policy)) err-unauthorized)
    (map-set renewal-decisions
      { policy-id: policy-id }
      {
        accepted: accepted,
        final-premium: final-premium,
        decided-at: stacks-block-height,
        decided-by: tx-sender
      }
    )
    (map-set policies
      { policy-id: policy-id }
      (merge policy {
        status: (if accepted "renewed" "expired"),
        current-premium: (if accepted final-premium (get current-premium policy))
      })
    )
    (ok true)
  )
)

