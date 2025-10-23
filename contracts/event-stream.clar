;; Live Event Streaming Platform
;; Manages broadcast coordination and distribution analytics

(define-constant contract-owner tx-sender)
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-active (err u103))
(define-constant err-not-active (err u104))

(define-map events
    { event-id: uint }
    {
        broadcaster: principal,
        title: (string-utf8 128),
        encoding-format: (string-ascii 32),
        distribution-url: (string-utf8 256),
        created-at: uint,
        is-active: bool,
        viewer-count: uint
    }
)

(define-map camera-feeds
    { event-id: uint, camera-id: uint }
    {
        feed-url: (string-utf8 256),
        active: bool
    }
)

(define-data-var event-nonce uint u0)

(define-read-only (get-event (event-id uint))
    (map-get? events { event-id: event-id })
)

(define-read-only (get-camera-feed (event-id uint) (camera-id uint))
    (map-get? camera-feeds { event-id: event-id, camera-id: camera-id })
)

(define-public (create-event (title (string-utf8 128)) (encoding-format (string-ascii 32)) (distribution-url (string-utf8 256)))
    (let
        (
            (new-id (+ (var-get event-nonce) u1))
        )
        (map-set events
            { event-id: new-id }
            {
                broadcaster: tx-sender,
                title: title,
                encoding-format: encoding-format,
                distribution-url: distribution-url,
                created-at: stacks-block-height,
                is-active: false,
                viewer-count: u0
            }
        )
        (var-set event-nonce new-id)
        (ok new-id)
    )
)

(define-public (add-camera-feed (event-id uint) (camera-id uint) (feed-url (string-utf8 256)))
    (let
        (
            (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get broadcaster event)) err-unauthorized)
        (ok (map-set camera-feeds
            { event-id: event-id, camera-id: camera-id }
            { feed-url: feed-url, active: true }
        ))
    )
)

(define-public (start-broadcast (event-id uint))
    (let
        (
            (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get broadcaster event)) err-unauthorized)
        (asserts! (not (get is-active event)) err-already-active)
        (ok (map-set events
            { event-id: event-id }
            (merge event { is-active: true })
        ))
    )
)

(define-public (stop-broadcast (event-id uint))
    (let
        (
            (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get broadcaster event)) err-unauthorized)
        (asserts! (get is-active event) err-not-active)
        (ok (map-set events
            { event-id: event-id }
            (merge event { is-active: false })
        ))
    )
)

(define-public (update-viewer-count (event-id uint) (new-count uint))
    (let
        (
            (event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get broadcaster event)) err-unauthorized)
        (ok (map-set events
            { event-id: event-id }
            (merge event { viewer-count: new-count })
        ))
    )
)


;; title: event-stream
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

