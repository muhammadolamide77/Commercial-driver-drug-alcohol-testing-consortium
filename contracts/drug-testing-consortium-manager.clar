;; Drug Testing Consortium Manager
;; A comprehensive platform for coordinating random drug and alcohol testing for commercial drivers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-in-pool (err u105))
(define-constant err-already-tested (err u106))
(define-constant err-invalid-result (err u107))

;; Data Variables
(define-data-var total-drivers uint u0)
(define-data-var total-employers uint u0)
(define-data-var total-tests uint u0)
(define-data-var total-selections uint u0)
(define-data-var annual-drug-test-rate uint u50) ;; 50% minimum
(define-data-var annual-alcohol-test-rate uint u10) ;; 10% minimum

;; Data Maps

;; Driver Registry
(define-map drivers
    { driver-id: principal }
    {
        driver-name: (string-utf8 100),
        cdl-number: (string-utf8 50),
        dot-number: (string-utf8 50),
        employer: principal,
        is-active: bool,
        in-testing-pool: bool,
        total-tests: uint,
        last-test-date: uint,
        registration-date: uint
    }
)

;; Employer Registry
(define-map employers
    { employer-id: principal }
    {
        company-name: (string-utf8 100),
        dot-number: (string-utf8 50),
        is-active: bool,
        total-drivers: uint,
        registration-date: uint
    }
)

;; Testing Pool
(define-map testing-pool
    { pool-id: uint }
    {
        driver: principal,
        added-date: uint,
        test-type: (string-utf8 20) ;; "drug" or "alcohol"
    }
)

;; Random Test Selections
(define-map test-selections
    { selection-id: uint }
    {
        driver: principal,
        selection-date: uint,
        test-type: (string-utf8 20),
        collection-scheduled: bool,
        collection-completed: bool,
        result-received: bool
    }
)

;; Collection Events
(define-map collection-events
    { collection-id: uint }
    {
        selection-id: uint,
        driver: principal,
        facility-name: (string-utf8 100),
        collection-date: uint,
        collector-name: (string-utf8 100),
        specimen-id: (string-utf8 50),
        is-completed: bool
    }
)

;; Test Results
(define-map test-results
    { result-id: uint }
    {
        collection-id: uint,
        driver: principal,
        test-type: (string-utf8 20),
        result: (string-utf8 20), ;; "negative", "positive", "dilute", "refused"
        lab-name: (string-utf8 100),
        mro-verified: bool,
        mro-name: (string-utf8 100),
        result-date: uint,
        employer-notified: bool
    }
)

;; Compliance Reports
(define-map compliance-reports
    { report-id: uint }
    {
        employer: principal,
        reporting-year: uint,
        total-pool-drivers: uint,
        drug-tests-conducted: uint,
        alcohol-tests-conducted: uint,
        drug-test-rate: uint,
        alcohol-test-rate: uint,
        compliant: bool
    }
)

;; Authorized Roles
(define-map administrators { admin: principal } { authorized: bool })
(define-map collection-facilities { facility: principal } { authorized: bool })
(define-map laboratories { lab: principal } { authorized: bool })
(define-map mro-officers { mro: principal } { authorized: bool })

;; Read-only functions

(define-read-only (get-driver (driver-id principal))
    (ok (map-get? drivers { driver-id: driver-id }))
)

(define-read-only (get-employer (employer-id principal))
    (ok (map-get? employers { employer-id: employer-id }))
)

(define-read-only (get-test-selection (selection-id uint))
    (ok (map-get? test-selections { selection-id: selection-id }))
)

(define-read-only (get-collection-event (collection-id uint))
    (ok (map-get? collection-events { collection-id: collection-id }))
)

(define-read-only (get-test-result (result-id uint))
    (ok (map-get? test-results { result-id: result-id }))
)

(define-read-only (get-compliance-report (report-id uint))
    (ok (map-get? compliance-reports { report-id: report-id }))
)

(define-read-only (is-administrator (admin principal))
    (default-to false (get authorized (map-get? administrators { admin: admin })))
)

(define-read-only (is-collection-facility (facility principal))
    (default-to false (get authorized (map-get? collection-facilities { facility: facility })))
)

(define-read-only (is-laboratory (lab principal))
    (default-to false (get authorized (map-get? laboratories { lab: lab })))
)

(define-read-only (is-mro-officer (mro principal))
    (default-to false (get authorized (map-get? mro-officers { mro: mro })))
)

(define-read-only (get-total-drivers)
    (ok (var-get total-drivers))
)

(define-read-only (get-total-employers)
    (ok (var-get total-employers))
)

(define-read-only (get-total-tests)
    (ok (var-get total-tests))
)

;; Public functions

;; Register Employer
(define-public (register-employer (company-name (string-utf8 100)) (dot-number (string-utf8 50)))
    (let
        (
            (employer-id tx-sender)
        )
        (asserts! (is-none (map-get? employers { employer-id: employer-id })) err-already-exists)
        (map-set employers
            { employer-id: employer-id }
            {
                company-name: company-name,
                dot-number: dot-number,
                is-active: true,
                total-drivers: u0,
                registration-date: stacks-block-height
            }
        )
        (var-set total-employers (+ (var-get total-employers) u1))
        (ok true)
    )
)

;; Register Driver
(define-public (register-driver 
    (driver-id principal)
    (driver-name (string-utf8 100))
    (cdl-number (string-utf8 50))
    (dot-number (string-utf8 50)))
    (let
        (
            (employer tx-sender)
            (employer-data (unwrap! (map-get? employers { employer-id: employer }) err-not-found))
        )
        (asserts! (is-none (map-get? drivers { driver-id: driver-id })) err-already-exists)
        (map-set drivers
            { driver-id: driver-id }
            {
                driver-name: driver-name,
                cdl-number: cdl-number,
                dot-number: dot-number,
                employer: employer,
                is-active: true,
                in-testing-pool: false,
                total-tests: u0,
                last-test-date: u0,
                registration-date: stacks-block-height
            }
        )
        (map-set employers
            { employer-id: employer }
            (merge employer-data { total-drivers: (+ (get total-drivers employer-data) u1) })
        )
        (var-set total-drivers (+ (var-get total-drivers) u1))
        (ok true)
    )
)

;; Add Driver to Testing Pool
(define-public (add-to-testing-pool (driver-id principal) (test-type (string-utf8 20)))
    (let
        (
            (driver-data (unwrap! (map-get? drivers { driver-id: driver-id }) err-not-found))
            (pool-id (var-get total-drivers))
        )
        (asserts! (is-eq (get employer driver-data) tx-sender) err-unauthorized)
        (asserts! (get is-active driver-data) err-invalid-status)
        (map-set drivers
            { driver-id: driver-id }
            (merge driver-data { in-testing-pool: true })
        )
        (map-set testing-pool
            { pool-id: pool-id }
            {
                driver: driver-id,
                added-date: stacks-block-height,
                test-type: test-type
            }
        )
        (ok true)
    )
)

;; Generate Random Selection
(define-public (generate-random-selection (driver-id principal) (test-type (string-utf8 20)))
    (let
        (
            (driver-data (unwrap! (map-get? drivers { driver-id: driver-id }) err-not-found))
            (selection-id (var-get total-selections))
        )
        (asserts! (or (is-administrator tx-sender) (is-eq contract-owner tx-sender)) err-unauthorized)
        (asserts! (get in-testing-pool driver-data) err-not-in-pool)
        (map-set test-selections
            { selection-id: selection-id }
            {
                driver: driver-id,
                selection-date: stacks-block-height,
                test-type: test-type,
                collection-scheduled: false,
                collection-completed: false,
                result-received: false
            }
        )
        (var-set total-selections (+ selection-id u1))
        (ok selection-id)
    )
)

;; Schedule Collection
(define-public (schedule-collection
    (selection-id uint)
    (facility-name (string-utf8 100))
    (collection-date uint)
    (collector-name (string-utf8 100))
    (specimen-id (string-utf8 50)))
    (let
        (
            (selection-data (unwrap! (map-get? test-selections { selection-id: selection-id }) err-not-found))
            (collection-id (var-get total-tests))
        )
        (asserts! (or (is-administrator tx-sender) (is-collection-facility tx-sender)) err-unauthorized)
        (map-set collection-events
            { collection-id: collection-id }
            {
                selection-id: selection-id,
                driver: (get driver selection-data),
                facility-name: facility-name,
                collection-date: collection-date,
                collector-name: collector-name,
                specimen-id: specimen-id,
                is-completed: false
            }
        )
        (map-set test-selections
            { selection-id: selection-id }
            (merge selection-data { collection-scheduled: true })
        )
        (ok collection-id)
    )
)

;; Record Collection Completion
(define-public (complete-collection (collection-id uint))
    (let
        (
            (collection-data (unwrap! (map-get? collection-events { collection-id: collection-id }) err-not-found))
            (selection-data (unwrap! (map-get? test-selections { selection-id: (get selection-id collection-data) }) err-not-found))
        )
        (asserts! (is-collection-facility tx-sender) err-unauthorized)
        (map-set collection-events
            { collection-id: collection-id }
            (merge collection-data { is-completed: true })
        )
        (map-set test-selections
            { selection-id: (get selection-id collection-data) }
            (merge selection-data { collection-completed: true })
        )
        (ok true)
    )
)

;; Submit Test Result
(define-public (submit-test-result
    (collection-id uint)
    (test-type (string-utf8 20))
    (result (string-utf8 20))
    (lab-name (string-utf8 100)))
    (let
        (
            (collection-data (unwrap! (map-get? collection-events { collection-id: collection-id }) err-not-found))
            (result-id (var-get total-tests))
        )
        (asserts! (is-laboratory tx-sender) err-unauthorized)
        (asserts! (get is-completed collection-data) err-invalid-status)
        (map-set test-results
            { result-id: result-id }
            {
                collection-id: collection-id,
                driver: (get driver collection-data),
                test-type: test-type,
                result: result,
                lab-name: lab-name,
                mro-verified: false,
                mro-name: u"",
                result-date: stacks-block-height,
                employer-notified: false
            }
        )
        (var-set total-tests (+ (var-get total-tests) u1))
        (ok result-id)
    )
)

;; MRO Verify Result
(define-public (mro-verify-result
    (result-id uint)
    (verified-result (string-utf8 20))
    (mro-name (string-utf8 100)))
    (let
        (
            (result-data (unwrap! (map-get? test-results { result-id: result-id }) err-not-found))
        )
        (asserts! (is-mro-officer tx-sender) err-unauthorized)
        (map-set test-results
            { result-id: result-id }
            (merge result-data {
                result: verified-result,
                mro-verified: true,
                mro-name: mro-name
            })
        )
        (ok true)
    )
)

;; Notify Employer
(define-public (notify-employer (result-id uint))
    (let
        (
            (result-data (unwrap! (map-get? test-results { result-id: result-id }) err-not-found))
            (driver-data (unwrap! (map-get? drivers { driver-id: (get driver result-data) }) err-not-found))
        )
        (asserts! (is-mro-officer tx-sender) err-unauthorized)
        (asserts! (get mro-verified result-data) err-invalid-status)
        (map-set test-results
            { result-id: result-id }
            (merge result-data { employer-notified: true })
        )
        (ok (get employer driver-data))
    )
)

;; Administrative functions

(define-public (add-administrator (admin principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set administrators { admin: admin } { authorized: true }))
    )
)

(define-public (add-collection-facility (facility principal))
    (begin
        (asserts! (or (is-eq tx-sender contract-owner) (is-administrator tx-sender)) err-unauthorized)
        (ok (map-set collection-facilities { facility: facility } { authorized: true }))
    )
)

(define-public (add-laboratory (lab principal))
    (begin
        (asserts! (or (is-eq tx-sender contract-owner) (is-administrator tx-sender)) err-unauthorized)
        (ok (map-set laboratories { lab: lab } { authorized: true }))
    )
)

(define-public (add-mro-officer (mro principal))
    (begin
        (asserts! (or (is-eq tx-sender contract-owner) (is-administrator tx-sender)) err-unauthorized)
        (ok (map-set mro-officers { mro: mro } { authorized: true }))
    )
)

(define-public (deactivate-driver (driver-id principal))
    (let
        (
            (driver-data (unwrap! (map-get? drivers { driver-id: driver-id }) err-not-found))
        )
        (asserts! (is-eq (get employer driver-data) tx-sender) err-unauthorized)
        (ok (map-set drivers
            { driver-id: driver-id }
            (merge driver-data { is-active: false, in-testing-pool: false })
        ))
    )
)

