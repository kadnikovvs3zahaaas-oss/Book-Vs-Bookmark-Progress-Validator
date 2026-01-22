;; Nightstand Stack Archaeological Layers Contract
;; Dates unread book sediment by dust accumulation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-book-not-found (err u101))
(define-constant err-book-already-exists (err u102))
(define-constant err-invalid-book-id (err u103))
(define-constant err-invalid-page-count (err u104))
(define-constant err-invalid-dust-level (err u105))
(define-constant err-book-already-read (err u106))
(define-constant err-invalid-position (err u107))

;; Data Variables
(define-data-var next-book-id uint u1)
(define-data-var total-books uint u0)
(define-data-var total-unread-books uint u0)
(define-data-var oldest-unread-days uint u0)

;; Data Maps
(define-map books
  { book-id: uint }
  {
    owner: principal,
    title: (string-ascii 100),
    pages: uint,
    current-page: uint,
    days-unread: uint,
    dust-level: uint,
    added-at-block: uint,
    last-updated-block: uint,
    is-completed: bool,
    nightstand-position: uint
  }
)

(define-map user-book-count
  { user: principal }
  { count: uint }
)

(define-map user-unread-count
  { user: principal }
  { unread: uint }
)

(define-map archaeological-layers
  { layer-id: uint }
  {
    book-id: uint,
    dust-thickness: uint,
    days-buried: uint,
    sediment-type: (string-ascii 50)
  }
)

;; Private Functions
(define-private (calculate-dust-accumulation (days uint))
  (if (<= days u7)
    u1
    (if (<= days u30)
      u2
      (if (<= days u90)
        u3
        (if (<= days u180)
          u4
          u5
        )
      )
    )
  )
)

(define-private (get-sediment-classification (dust uint))
  (if (is-eq dust u1)
    "Fresh Addition"
    (if (is-eq dust u2)
      "Light Neglect"
      (if (is-eq dust u3)
        "Medium Abandonment"
        (if (is-eq dust u4)
          "Heavy Fossilization"
          "Ancient Artifact"
        )
      )
    )
  )
)

(define-private (increment-user-books (user principal))
  (let
    (
      (current-count (default-to { count: u0 } (map-get? user-book-count { user: user })))
    )
    (map-set user-book-count
      { user: user }
      { count: (+ (get count current-count) u1) }
    )
  )
)

(define-private (increment-user-unread (user principal))
  (let
    (
      (current-unread (default-to { unread: u0 } (map-get? user-unread-count { user: user })))
    )
    (map-set user-unread-count
      { user: user }
      { unread: (+ (get unread current-unread) u1) }
    )
  )
)

(define-private (decrement-user-unread (user principal))
  (let
    (
      (current-unread (default-to { unread: u0 } (map-get? user-unread-count { user: user })))
    )
    (if (> (get unread current-unread) u0)
      (map-set user-unread-count
        { user: user }
        { unread: (- (get unread current-unread) u1) }
      )
      true
    )
  )
)

;; Public Functions
(define-public (add-book-to-nightstand (title (string-ascii 100)) (pages uint) (nightstand-position uint))
  (let
    (
      (book-id (var-get next-book-id))
    )
    (asserts! (> pages u0) err-invalid-page-count)
    (asserts! (> nightstand-position u0) err-invalid-position)
    (map-set books
      { book-id: book-id }
      {
        owner: tx-sender,
        title: title,
        pages: pages,
        current-page: u0,
        days-unread: u0,
        dust-level: u1,
        added-at-block: stacks-block-height,
        last-updated-block: stacks-block-height,
        is-completed: false,
        nightstand-position: nightstand-position
      }
    )
    (var-set next-book-id (+ book-id u1))
    (var-set total-books (+ (var-get total-books) u1))
    (var-set total-unread-books (+ (var-get total-unread-books) u1))
    (increment-user-books tx-sender)
    (increment-user-unread tx-sender)
    (ok book-id)
  )
)

(define-public (update-reading-progress (book-id uint) (new-page uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
    )
    (asserts! (is-eq (get owner book) tx-sender) err-owner-only)
    (asserts! (not (get is-completed book)) err-book-already-read)
    (asserts! (<= new-page (get pages book)) err-invalid-page-count)
    (map-set books
      { book-id: book-id }
      (merge book {
        current-page: new-page,
        last-updated-block: stacks-block-height,
        is-completed: (is-eq new-page (get pages book))
      })
    )
    (if (is-eq new-page (get pages book))
      (begin
        (var-set total-unread-books (- (var-get total-unread-books) u1))
        (decrement-user-unread tx-sender)
      )
      true
    )
    (ok true)
  )
)

(define-public (update-dust-accumulation (book-id uint) (days-passed uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
      (new-dust-level (calculate-dust-accumulation days-passed))
      (sediment-type (get-sediment-classification new-dust-level))
    )
    (asserts! (is-eq (get owner book) tx-sender) err-owner-only)
    (asserts! (not (get is-completed book)) err-book-already-read)
    (map-set books
      { book-id: book-id }
      (merge book {
        days-unread: days-passed,
        dust-level: new-dust-level,
        last-updated-block: stacks-block-height
      })
    )
    (map-set archaeological-layers
      { layer-id: book-id }
      {
        book-id: book-id,
        dust-thickness: new-dust-level,
        days-buried: days-passed,
        sediment-type: sediment-type
      }
    )
    (if (> days-passed (var-get oldest-unread-days))
      (var-set oldest-unread-days days-passed)
      true
    )
    (ok new-dust-level)
  )
)

(define-public (excavate-book (book-id uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
    )
    (asserts! (is-eq (get owner book) tx-sender) err-owner-only)
    (map-set books
      { book-id: book-id }
      (merge book {
        days-unread: u0,
        dust-level: u1,
        last-updated-block: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-book-details (book-id uint))
  (ok (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
)

(define-read-only (get-archaeological-layer (layer-id uint))
  (ok (map-get? archaeological-layers { layer-id: layer-id }))
)

(define-read-only (get-dust-level (book-id uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
    )
    (ok (get dust-level book))
  )
)

(define-read-only (get-reading-progress (book-id uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
    )
    (ok {
      current-page: (get current-page book),
      total-pages: (get pages book),
      progress-percentage: (/ (* (get current-page book) u100) (get pages book))
    })
  )
)

(define-read-only (get-user-statistics (user principal))
  (ok {
    total-books: (default-to { count: u0 } (map-get? user-book-count { user: user })),
    unread-books: (default-to { unread: u0 } (map-get? user-unread-count { user: user }))
  })
)

(define-read-only (get-global-statistics)
  (ok {
    total-books: (var-get total-books),
    total-unread: (var-get total-unread-books),
    oldest-unread-days: (var-get oldest-unread-days)
  })
)

(define-read-only (calculate-neglect-score (book-id uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
      (dust (get dust-level book))
      (days (get days-unread book))
      (progress (get current-page book))
    )
    (ok (+ (* dust u20) (/ days u10) (if (is-eq progress u0) u50 u0)))
  )
)

(define-read-only (is-ancient-artifact (book-id uint))
  (let
    (
      (book (unwrap! (map-get? books { book-id: book-id }) err-book-not-found))
    )
    (ok (is-eq (get dust-level book) u5))
  )
)

;; title: nightstand-stack-archaeological-layers
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

