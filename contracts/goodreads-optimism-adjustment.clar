;; Goodreads Optimism Adjustment Contract
;; Calculates 'Want to Read' list vs. actual completion percentage

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-list-not-found (err u201))
(define-constant err-book-not-found (err u202))
(define-constant err-invalid-goal (err u203))
(define-constant err-already-exists (err u204))
(define-constant err-invalid-rating (err u205))
(define-constant err-invalid-percentage (err u206))
(define-constant err-empty-title (err u207))

;; Data Variables
(define-data-var next-list-id uint u1)
(define-data-var next-entry-id uint u1)
(define-data-var global-optimism-gap uint u0)
(define-data-var total-reading-lists uint u0)
(define-data-var total-completed-books uint u0)
(define-data-var total-wishlist-books uint u0)

;; Data Maps
(define-map reading-lists
  { list-id: uint }
  {
    owner: principal,
    list-name: (string-ascii 100),
    yearly-goal: uint,
    books-completed: uint,
    books-wanted: uint,
    created-at-block: uint,
    last-updated-block: uint
  }
)

(define-map reading-list-entries
  { entry-id: uint }
  {
    list-id: uint,
    owner: principal,
    book-title: (string-ascii 100),
    status: (string-ascii 20),
    date-added: uint,
    date-completed: uint,
    rating: uint,
    is-completed: bool
  }
)

(define-map user-statistics
  { user: principal }
  {
    total-lists: uint,
    total-want-to-read: uint,
    total-completed: uint,
    optimism-score: uint,
    reality-score: uint
  }
)

(define-map optimism-adjustments
  { adjustment-id: uint }
  {
    list-id: uint,
    optimism-percentage: uint,
    reality-percentage: uint,
    gap-percentage: uint,
    adjustment-factor: uint,
    calculated-at-block: uint
  }
)

;; Private Functions
(define-private (calculate-completion-percentage (completed uint) (total uint))
  (if (is-eq total u0)
    u0
    (/ (* completed u100) total)
  )
)

(define-private (calculate-optimism-gap (wanted uint) (completed uint))
  (if (is-eq wanted u0)
    u0
    (if (>= completed wanted)
      u0
      (/ (* (- wanted completed) u100) wanted)
    )
  )
)

(define-private (get-reality-check-message (gap uint))
  (if (<= gap u10)
    "Realistic Reader"
    (if (<= gap u30)
      "Mild Optimist"
      (if (<= gap u50)
        "Hopeful Collector"
        (if (<= gap u75)
          "Ambitious Dreamer"
          "Book Hoarder"
        )
      )
    )
  )
)

(define-private (calculate-adjustment-factor (gap uint))
  (if (<= gap u10)
    u100
    (if (<= gap u30)
      u80
      (if (<= gap u50)
        u60
        (if (<= gap u75)
          u40
          u20
        )
      )
    )
  )
)

(define-private (increment-user-stats-wanted (user principal))
  (let
    (
      (current-stats (default-to 
        { total-lists: u0, total-want-to-read: u0, total-completed: u0, optimism-score: u0, reality-score: u0 }
        (map-get? user-statistics { user: user })
      ))
    )
    (map-set user-statistics
      { user: user }
      (merge current-stats { total-want-to-read: (+ (get total-want-to-read current-stats) u1) })
    )
  )
)

(define-private (increment-user-stats-completed (user principal))
  (let
    (
      (current-stats (default-to 
        { total-lists: u0, total-want-to-read: u0, total-completed: u0, optimism-score: u0, reality-score: u0 }
        (map-get? user-statistics { user: user })
      ))
    )
    (map-set user-statistics
      { user: user }
      (merge current-stats { total-completed: (+ (get total-completed current-stats) u1) })
    )
  )
)

;; Public Functions
(define-public (create-reading-list (list-name (string-ascii 100)) (yearly-goal uint))
  (let
    (
      (list-id (var-get next-list-id))
    )
    (asserts! (> yearly-goal u0) err-invalid-goal)
    (map-set reading-lists
      { list-id: list-id }
      {
        owner: tx-sender,
        list-name: list-name,
        yearly-goal: yearly-goal,
        books-completed: u0,
        books-wanted: u0,
        created-at-block: stacks-block-height,
        last-updated-block: stacks-block-height
      }
    )
    (var-set next-list-id (+ list-id u1))
    (var-set total-reading-lists (+ (var-get total-reading-lists) u1))
    (ok list-id)
  )
)

(define-public (add-book-to-wishlist (list-id uint) (book-title (string-ascii 100)))
  (let
    (
      (reading-list (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
      (entry-id (var-get next-entry-id))
    )
    (asserts! (is-eq (get owner reading-list) tx-sender) err-owner-only)
    (map-set reading-list-entries
      { entry-id: entry-id }
      {
        list-id: list-id,
        owner: tx-sender,
        book-title: book-title,
        status: "Want to Read",
        date-added: stacks-block-height,
        date-completed: u0,
        rating: u0,
        is-completed: false
      }
    )
    (map-set reading-lists
      { list-id: list-id }
      (merge reading-list {
        books-wanted: (+ (get books-wanted reading-list) u1),
        last-updated-block: stacks-block-height
      })
    )
    (var-set next-entry-id (+ entry-id u1))
    (var-set total-wishlist-books (+ (var-get total-wishlist-books) u1))
    (increment-user-stats-wanted tx-sender)
    (ok entry-id)
  )
)

(define-public (mark-book-completed (entry-id uint) (rating uint))
  (let
    (
      (entry (unwrap! (map-get? reading-list-entries { entry-id: entry-id }) err-book-not-found))
      (list-id (get list-id entry))
      (reading-list (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
    )
    (asserts! (is-eq (get owner entry) tx-sender) err-owner-only)
    (asserts! (<= rating u5) err-invalid-rating)
    (map-set reading-list-entries
      { entry-id: entry-id }
      (merge entry {
        status: "Completed",
        date-completed: stacks-block-height,
        rating: rating,
        is-completed: true
      })
    )
    (map-set reading-lists
      { list-id: list-id }
      (merge reading-list {
        books-completed: (+ (get books-completed reading-list) u1),
        last-updated-block: stacks-block-height
      })
    )
    (var-set total-completed-books (+ (var-get total-completed-books) u1))
    (increment-user-stats-completed tx-sender)
    (ok true)
  )
)

(define-public (calculate-optimism-adjustment (list-id uint))
  (let
    (
      (reading-list (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
      (wanted (get books-wanted reading-list))
      (completed (get books-completed reading-list))
      (goal (get yearly-goal reading-list))
      (completion-pct (calculate-completion-percentage completed wanted))
      (gap (calculate-optimism-gap wanted completed))
      (adjustment (calculate-adjustment-factor gap))
    )
    (asserts! (is-eq (get owner reading-list) tx-sender) err-owner-only)
    (map-set optimism-adjustments
      { adjustment-id: list-id }
      {
        list-id: list-id,
        optimism-percentage: (calculate-completion-percentage wanted goal),
        reality-percentage: completion-pct,
        gap-percentage: gap,
        adjustment-factor: adjustment,
        calculated-at-block: stacks-block-height
      }
    )
    (var-set global-optimism-gap gap)
    (ok {
      completion-percentage: completion-pct,
      optimism-gap: gap,
      reality-check: (get-reality-check-message gap),
      adjustment-factor: adjustment
    })
  )
)

(define-public (update-yearly-goal (list-id uint) (new-goal uint))
  (let
    (
      (reading-list (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
    )
    (asserts! (is-eq (get owner reading-list) tx-sender) err-owner-only)
    (asserts! (> new-goal u0) err-invalid-goal)
    (map-set reading-lists
      { list-id: list-id }
      (merge reading-list {
        yearly-goal: new-goal,
        last-updated-block: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-reading-list (list-id uint))
  (ok (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
)

(define-read-only (get-book-entry (entry-id uint))
  (ok (unwrap! (map-get? reading-list-entries { entry-id: entry-id }) err-book-not-found))
)

(define-read-only (get-completion-stats (list-id uint))
  (let
    (
      (reading-list (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
      (wanted (get books-wanted reading-list))
      (completed (get books-completed reading-list))
    )
    (ok {
      books-wanted: wanted,
      books-completed: completed,
      completion-percentage: (calculate-completion-percentage completed wanted),
      books-remaining: (if (> wanted completed) (- wanted completed) u0)
    })
  )
)

(define-read-only (get-optimism-analysis (list-id uint))
  (let
    (
      (adjustment (map-get? optimism-adjustments { adjustment-id: list-id }))
    )
    (ok adjustment)
  )
)

(define-read-only (get-user-stats (user principal))
  (ok (default-to
    { total-lists: u0, total-want-to-read: u0, total-completed: u0, optimism-score: u0, reality-score: u0 }
    (map-get? user-statistics { user: user })
  ))
)

(define-read-only (get-global-stats)
  (ok {
    total-lists: (var-get total-reading-lists),
    total-wishlist: (var-get total-wishlist-books),
    total-completed: (var-get total-completed-books),
    global-optimism-gap: (var-get global-optimism-gap)
  })
)

(define-read-only (get-reality-check (list-id uint))
  (let
    (
      (reading-list (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
      (gap (calculate-optimism-gap (get books-wanted reading-list) (get books-completed reading-list)))
    )
    (ok {
      gap-percentage: gap,
      message: (get-reality-check-message gap),
      recommended-goal: (/ (* (get books-completed reading-list) (calculate-adjustment-factor gap)) u100)
    })
  )
)

(define-read-only (is-on-track (list-id uint))
  (let
    (
      (reading-list (unwrap! (map-get? reading-lists { list-id: list-id }) err-list-not-found))
      (completion-pct (calculate-completion-percentage 
        (get books-completed reading-list) 
        (get yearly-goal reading-list)
      ))
    )
    (ok (>= completion-pct u80))
  )
)

;; title: goodreads-optimism-adjustment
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

