;; Retail Digital Signage Services Platform
;; Display platform with content creation, hardware installation, schedule management, and performance analytics

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))

;; Data Variables
(define-data-var platform-operational bool true)
(define-data-var total-displays uint u0)

;; Data Maps
(define-map display-locations
    { location-id: uint }
    {
        store-name: (string-ascii 100),
        address: (string-ascii 150),
        screen-count: uint,
        status: (string-ascii 20),
        installed-date: uint
    }
)

(define-map content-library
    { content-id: uint }
    {
        title: (string-ascii 100),
        content-type: (string-ascii 30),
        duration-seconds: uint,
        created-by: principal,
        creation-date: uint,
        active: bool
    }
)

(define-map hardware-installations
    { installation-id: uint }
    {
        location-id: uint,
        hardware-type: (string-ascii 50),
        model: (string-ascii 50),
        serial-number: (string-ascii 50),
        installation-date: uint,
        technician: principal,
        operational: bool
    }
)

(define-map content-schedules
    { schedule-id: uint }
    {
        location-id: uint,
        content-ids: (list 10 uint),
        start-time: uint,
        end-time: uint,
        repeat-pattern: (string-ascii 20),
        active: bool
    }
)

(define-map performance-analytics
    { analytics-id: uint }
    {
        location-id: uint,
        period: uint,
        content-plays: uint,
        uptime-percentage: uint,
        viewer-engagement: uint,
        recorded-by: principal,
        recorded-at: uint
    }
)

;; Read-only functions
(define-read-only (get-location (location-id uint))
    (ok (map-get? display-locations { location-id: location-id }))
)

(define-read-only (get-content (content-id uint))
    (ok (map-get? content-library { content-id: content-id }))
)

(define-read-only (get-installation (installation-id uint))
    (ok (map-get? hardware-installations { installation-id: installation-id }))
)

(define-read-only (get-schedule (schedule-id uint))
    (ok (map-get? content-schedules { schedule-id: schedule-id }))
)

(define-read-only (get-analytics (analytics-id uint))
    (ok (map-get? performance-analytics { analytics-id: analytics-id }))
)

(define-read-only (get-total-displays)
    (ok (var-get total-displays))
)

(define-read-only (is-platform-operational)
    (ok (var-get platform-operational))
)

;; Public functions
(define-public (register-location (location-id uint) (store-name (string-ascii 100)) (address (string-ascii 150)) (screen-count uint))
    (let ((existing (map-get? display-locations { location-id: location-id })))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none existing) err-already-exists)
        (var-set total-displays (+ (var-get total-displays) screen-count))
        (ok (map-set display-locations
            { location-id: location-id }
            {
                store-name: store-name,
                address: address,
                screen-count: screen-count,
                status: "pending",
                installed-date: stacks-block-height
            }
        ))
    )
)

(define-public (create-content (content-id uint) (title (string-ascii 100)) (content-type (string-ascii 30)) (duration-seconds uint))
    (let ((existing (map-get? content-library { content-id: content-id })))
        (asserts! (is-none existing) err-already-exists)
        (ok (map-set content-library
            { content-id: content-id }
            {
                title: title,
                content-type: content-type,
                duration-seconds: duration-seconds,
                created-by: tx-sender,
                creation-date: stacks-block-height,
                active: true
            }
        ))
    )
)

(define-public (install-hardware (installation-id uint) (location-id uint) (hardware-type (string-ascii 50)) (model (string-ascii 50)) (serial-number (string-ascii 50)))
    (begin
        (asserts! (is-some (map-get? display-locations { location-id: location-id })) err-not-found)
        (ok (map-set hardware-installations
            { installation-id: installation-id }
            {
                location-id: location-id,
                hardware-type: hardware-type,
                model: model,
                serial-number: serial-number,
                installation-date: stacks-block-height,
                technician: tx-sender,
                operational: true
            }
        ))
    )
)

(define-public (create-schedule (schedule-id uint) (location-id uint) (content-ids (list 10 uint)) (start-time uint) (end-time uint) (repeat-pattern (string-ascii 20)))
    (begin
        (asserts! (is-some (map-get? display-locations { location-id: location-id })) err-not-found)
        (ok (map-set content-schedules
            { schedule-id: schedule-id }
            {
                location-id: location-id,
                content-ids: content-ids,
                start-time: start-time,
                end-time: end-time,
                repeat-pattern: repeat-pattern,
                active: true
            }
        ))
    )
)

(define-public (record-analytics (analytics-id uint) (location-id uint) (period uint) (content-plays uint) (uptime-percentage uint) (viewer-engagement uint))
    (begin
        (asserts! (is-some (map-get? display-locations { location-id: location-id })) err-not-found)
        (ok (map-set performance-analytics
            { analytics-id: analytics-id }
            {
                location-id: location-id,
                period: period,
                content-plays: content-plays,
                uptime-percentage: uptime-percentage,
                viewer-engagement: viewer-engagement,
                recorded-by: tx-sender,
                recorded-at: stacks-block-height
            }
        ))
    )
)

(define-public (update-location-status (location-id uint) (new-status (string-ascii 20)))
    (let ((location (unwrap! (map-get? display-locations { location-id: location-id }) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set display-locations
            { location-id: location-id }
            (merge location { status: new-status })
        ))
    )
)

(define-public (toggle-content-status (content-id uint))
    (let ((content (unwrap! (map-get? content-library { content-id: content-id }) err-not-found)))
        (asserts! (is-eq tx-sender (get created-by content)) err-unauthorized)
        (ok (map-set content-library
            { content-id: content-id }
            (merge content { active: (not (get active content)) })
        ))
    )
)

(define-public (toggle-platform)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set platform-operational (not (var-get platform-operational))))
    )
)

