;; Confectionery Waste Reduction Network
;; Connect surplus confectionery with food banks and discount retailers

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-expired-item (err u102))
(define-constant err-insufficient-quantity (err u103))
(define-constant err-unauthorized (err u104))

(define-map surplus-listings
  { listing-id: uint }
  {
    donor: principal,
    product-name: (string-ascii 50),
    quantity: uint,
    expiry-block: uint,
    pickup-location: (string-ascii 50),
    listing-type: (string-ascii 20),
    is-available: bool,
    claimed-by: (optional principal)
  }
)

(define-map registered-recipients
  { recipient: principal }
  {
    organization-name: (string-ascii 50),
    recipient-type: (string-ascii 30),
    total-claimed: uint,
    is-verified: bool
  }
)

(define-map donor-impact
  { donor: principal }
  {
    total-donated: uint,
    items-donated: uint,
    waste-prevented: uint
  }
)

(define-data-var next-listing-id uint u1)

(define-public (register-recipient (organization-name (string-ascii 50)) (recipient-type (string-ascii 30)))
  (begin
    (map-set registered-recipients
      { recipient: tx-sender }
      {
        organization-name: organization-name,
        recipient-type: recipient-type,
        total-claimed: u0,
        is-verified: false
      }
    )
    (ok true)
  )
)

(define-public (verify-recipient (recipient principal))
  (let ((recipient-data (unwrap! (map-get? registered-recipients { recipient: recipient }) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set registered-recipients
      { recipient: recipient }
      (merge recipient-data { is-verified: true })
    )
    (ok true)
  )
)

(define-public (create-surplus-listing (product-name (string-ascii 50)) (quantity uint) (days-until-expiry uint) (pickup-location (string-ascii 50)) (listing-type (string-ascii 20)))
  (let ((listing-id (var-get next-listing-id))
        (expiry-block (+ stacks-block-height (* days-until-expiry u144)))) ;; ~144 blocks per day
    (map-set surplus-listings
      { listing-id: listing-id }
      {
        donor: tx-sender,
        product-name: product-name,
        quantity: quantity,
        expiry-block: expiry-block,
        pickup-location: pickup-location,
        listing-type: listing-type,
        is-available: true,
        claimed-by: none
      }
    )
    (var-set next-listing-id (+ listing-id u1))
    (ok listing-id)
  )
)

(define-public (claim-surplus (listing-id uint) (claim-quantity uint))
  (let ((listing (unwrap! (map-get? surplus-listings { listing-id: listing-id }) err-not-found))
        (recipient-data (unwrap! (map-get? registered-recipients { recipient: tx-sender }) err-not-found)))
    (asserts! (get is-verified recipient-data) err-unauthorized)
    (asserts! (get is-available listing) err-not-found)
    (asserts! (< stacks-block-height (get expiry-block listing)) err-expired-item)
    (asserts! (<= claim-quantity (get quantity listing)) err-insufficient-quantity)
    (if (is-eq claim-quantity (get quantity listing))
      (map-set surplus-listings
        { listing-id: listing-id }
        (merge listing { 
          is-available: false, 
          claimed-by: (some tx-sender),
          quantity: u0
        })
      )
      (map-set surplus-listings
        { listing-id: listing-id }
        (merge listing { quantity: (- (get quantity listing) claim-quantity) })
      )
    )
    (map-set registered-recipients
      { recipient: tx-sender }
      (merge recipient-data { total-claimed: (+ (get total-claimed recipient-data) claim-quantity) })
    )
    (let ((donor-data (default-to { total-donated: u0, items-donated: u0, waste-prevented: u0 } 
                                  (map-get? donor-impact { donor: (get donor listing) }))))
      (map-set donor-impact
        { donor: (get donor listing) }
        {
          total-donated: (+ (get total-donated donor-data) claim-quantity),
          items-donated: (+ (get items-donated donor-data) u1),
          waste-prevented: (+ (get waste-prevented donor-data) claim-quantity)
        }
      )
    )
    (ok true)
  )
)

(define-public (update-listing-status (listing-id uint) (new-status bool))
  (let ((listing (unwrap! (map-get? surplus-listings { listing-id: listing-id }) err-not-found)))
    (asserts! (is-eq tx-sender (get donor listing)) err-unauthorized)
    (map-set surplus-listings
      { listing-id: listing-id }
      (merge listing { is-available: new-status })
    )
    (ok true)
  )
)

(define-read-only (get-surplus-listing (listing-id uint))
  (map-get? surplus-listings { listing-id: listing-id })
)

(define-read-only (get-recipient-info (recipient principal))
  (map-get? registered-recipients { recipient: recipient })
)

(define-read-only (get-donor-impact (donor principal))
  (map-get? donor-impact { donor: donor })
)

(define-read-only (is-listing-expired (listing-id uint))
  (match (map-get? surplus-listings { listing-id: listing-id })
    listing (>= stacks-block-height (get expiry-block listing))
    false
  )
)