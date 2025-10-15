;; title: artwork-registry
;; version: 1.0.0
;; summary: Central registry for artwork authentication and provenance tracking
;; description: Manages artwork registration, artist verification, authentication status, and basic provenance records

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ARTWORK-NOT-FOUND (err u101))
(define-constant ERR-ARTIST-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-REGISTERED (err u103))
(define-constant ERR-INVALID-AUTHENTICATION-LEVEL (err u104))
(define-constant ERR-EXPERT-NOT-VERIFIED (err u105))
(define-constant ERR-INVALID-DIMENSIONS (err u106))
(define-constant ERR-FORGERY-ALREADY-REPORTED (err u107))
(define-constant ERR-INVALID-CREATION-DATE (err u108))

;; Authentication levels
(define-constant AUTH-LEVEL-BASIC u1)
(define-constant AUTH-LEVEL-EXPERT u2)
(define-constant AUTH-LEVEL-SCIENTIFIC u3)
(define-constant AUTH-LEVEL-INSTITUTIONAL u4)
(define-constant AUTH-LEVEL-SCHOLARLY u5)

;; Artwork status constants
(define-constant STATUS-AUTHENTIC "authentic")
(define-constant STATUS-QUESTIONED "questioned")
(define-constant STATUS-FORGERY "forgery")
(define-constant STATUS-PENDING "pending")

;; data variables
(define-data-var next-artwork-id uint u1)
(define-data-var next-artist-id uint u1)
(define-data-var next-expert-id uint u1)
(define-data-var registry-admin principal CONTRACT-OWNER)
(define-data-var total-registered-artworks uint u0)
(define-data-var total-verified-artists uint u0)

;; data maps
;; Artwork registry with comprehensive metadata
(define-map artworks
  { artwork-id: uint }
  {
    title: (string-ascii 200),
    artist-id: uint,
    creation-date: uint,
    medium: (string-ascii 100), ;; "oil on canvas", "bronze sculpture", etc.
    dimensions: {
      height: uint, ;; in centimeters
      width: uint,
      depth: uint
    },
    weight: uint, ;; in grams
    description: (string-ascii 500),
    digital-fingerprint: (string-ascii 64), ;; SHA-256 hash of high-res image
    current-owner: principal,
    current-location: (string-ascii 200),
    registration-date: uint,
    registered-by: principal,
    authentication-level: uint,
    authentication-status: (string-ascii 20),
    estimated-value: uint, ;; in microSTX
    insurance-value: uint,
    condition-notes: (string-ascii 300),
    provenance-summary: (string-ascii 400),
    exhibition-count: uint,
    last-authentication-date: uint,
    forgery-reports: uint,
    expert-opinions: uint
  }
)

;; Artist profiles and verification
(define-map artists
  { artist-id: uint }
  {
    name: (string-ascii 100),
    birth-year: uint,
    death-year: (optional uint),
    nationality: (string-ascii 50),
    art-movement: (string-ascii 100), ;; "Impressionism", "Abstract Expressionism", etc.
    biography: (string-ascii 500),
    signature-characteristics: (string-ascii 300),
    verified-works-count: uint,
    verification-status: bool,
    verification-date: uint,
    verified-by: principal,
    total-market-value: uint,
    record-holder: principal, ;; Who maintains this artist's record
    last-updated: uint
  }
)

;; Expert network for authentication
(define-map art-experts
  { expert-id: uint }
  {
    name: (string-ascii 100),
    credentials: (string-ascii 300),
    specialization: (string-ascii 200), ;; "Renaissance Art", "Modern Sculpture", etc.
    institution: (string-ascii 150),
    verification-status: bool,
    successful-authentications: uint,
    disputed-authentications: uint,
    reputation-score: uint, ;; 0-100
    registration-date: uint,
    last-activity-date: uint,
    expert-wallet: principal
  }
)

;; Authentication records
(define-map authentication-records
  { artwork-id: uint, expert-id: uint }
  {
    authentication-level: uint,
    opinion: (string-ascii 20), ;; "authentic", "forgery", "inconclusive"
    confidence: uint, ;; 1-100
    methodology: (string-ascii 200), ;; "visual analysis", "x-ray", "pigment analysis"
    notes: (string-ascii 400),
    authentication-date: uint,
    fee-paid: uint
  }
)

;; Forgery reports
(define-map forgery-reports
  { artwork-id: uint, reporter: principal }
  {
    report-date: uint,
    reason: (string-ascii 300),
    evidence: (string-ascii 400),
    status: (string-ascii 20), ;; "pending", "confirmed", "dismissed"
    investigated-by: (optional principal),
    resolution-date: (optional uint)
  }
)

;; Ownership tracking
(define-map current-ownership
  { artwork-id: uint }
  {
    owner: principal,
    acquisition-date: uint,
    acquisition-price: uint,
    ownership-type: (string-ascii 30), ;; "private", "museum", "gallery", "auction"
    public-display: bool,
    insurance-coverage: uint,
    location-public: bool
  }
)

;; Access control
(define-map authorized-administrators { admin: principal } { authorized: bool })
(define-map verified-institutions { institution: principal } { verified: bool, name: (string-ascii 100) })

;; Statistics and counters
(define-map artist-statistics
  { artist-id: uint }
  {
    total-registered-works: uint,
    total-authenticated-works: uint,
    total-market-value: uint,
    forgery-incidents: uint,
    last-sale-date: uint,
    highest-sale-price: uint
  }
)

;; public functions

;; Administrative functions
(define-public (authorize-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-administrators { admin: new-admin } { authorized: true }))
  )
)

(define-public (verify-institution (institution principal) (name (string-ascii 100)))
  (begin
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (get authorized (map-get? authorized-administrators { admin: tx-sender })))) 
              ERR-NOT-AUTHORIZED)
    (ok (map-set verified-institutions { institution: institution } { verified: true, name: name }))
  )
)

;; Artist registration and management
(define-public (register-artist (name (string-ascii 100))
                                (birth-year uint)
                                (death-year (optional uint))
                                (nationality (string-ascii 50))
                                (art-movement (string-ascii 100))
                                (biography (string-ascii 500))
                                (signature-characteristics (string-ascii 300)))
  (let ((artist-id (var-get next-artist-id)))
    (asserts! (> birth-year u1400) ERR-INVALID-CREATION-DATE) ;; Reasonable birth year validation
    (asserts! (< birth-year u2010) ERR-INVALID-CREATION-DATE)
    
    (map-set artists
      { artist-id: artist-id }
      {
        name: name,
        birth-year: birth-year,
        death-year: death-year,
        nationality: nationality,
        art-movement: art-movement,
        biography: biography,
        signature-characteristics: signature-characteristics,
        verified-works-count: u0,
        verification-status: false,
        verification-date: u0,
        verified-by: tx-sender,
        total-market-value: u0,
        record-holder: tx-sender,
        last-updated: stacks-block-height
      }
    )
    
    ;; Initialize artist statistics
    (map-set artist-statistics
      { artist-id: artist-id }
      {
        total-registered-works: u0,
        total-authenticated-works: u0,
        total-market-value: u0,
        forgery-incidents: u0,
        last-sale-date: u0,
        highest-sale-price: u0
      }
    )
    
    (var-set next-artist-id (+ artist-id u1))
    (ok artist-id)
  )
)

(define-public (verify-artist (artist-id uint))
  (let ((artist-data (unwrap! (map-get? artists { artist-id: artist-id }) ERR-ARTIST-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (get authorized (map-get? authorized-administrators { admin: tx-sender })))
                  (default-to false (get verified (map-get? verified-institutions { institution: tx-sender })))) 
              ERR-NOT-AUTHORIZED)
    
    (ok (map-set artists
      { artist-id: artist-id }
      (merge artist-data {
        verification-status: true,
        verification-date: stacks-block-height,
        verified-by: tx-sender,
        last-updated: stacks-block-height
      })
    ))
  )
)

;; Artwork registration
(define-public (register-artwork (title (string-ascii 200))
                                 (artist-id uint)
                                 (creation-date uint)
                                 (medium (string-ascii 100))
                                 (height uint) (width uint) (depth uint)
                                 (weight uint)
                                 (description (string-ascii 500))
                                 (digital-fingerprint (string-ascii 64))
                                 (estimated-value uint)
                                 (condition-notes (string-ascii 300))
                                 (provenance-summary (string-ascii 400)))
  (let ((artwork-id (var-get next-artwork-id)))
    (asserts! (is-some (map-get? artists { artist-id: artist-id })) ERR-ARTIST-NOT-FOUND)
    (asserts! (> height u0) ERR-INVALID-DIMENSIONS)
    (asserts! (> width u0) ERR-INVALID-DIMENSIONS)
    (asserts! (> creation-date u1400) ERR-INVALID-CREATION-DATE)
    (asserts! (<= creation-date stacks-block-height) ERR-INVALID-CREATION-DATE)
    
    (map-set artworks
      { artwork-id: artwork-id }
      {
        title: title,
        artist-id: artist-id,
        creation-date: creation-date,
        medium: medium,
        dimensions: { height: height, width: width, depth: depth },
        weight: weight,
        description: description,
        digital-fingerprint: digital-fingerprint,
        current-owner: tx-sender,
        current-location: "Private Collection",
        registration-date: stacks-block-height,
        registered-by: tx-sender,
        authentication-level: AUTH-LEVEL-BASIC,
        authentication-status: STATUS-PENDING,
        estimated-value: estimated-value,
        insurance-value: u0,
        condition-notes: condition-notes,
        provenance-summary: provenance-summary,
        exhibition-count: u0,
        last-authentication-date: stacks-block-height,
        forgery-reports: u0,
        expert-opinions: u0
      }
    )
    
    ;; Record initial ownership
    (map-set current-ownership
      { artwork-id: artwork-id }
      {
        owner: tx-sender,
        acquisition-date: stacks-block-height,
        acquisition-price: u0,
        ownership-type: "private",
        public-display: false,
        insurance-coverage: u0,
        location-public: false
      }
    )
    
    ;; Update artist statistics
    (let ((artist-stats (default-to 
                          { total-registered-works: u0, total-authenticated-works: u0, total-market-value: u0, forgery-incidents: u0, last-sale-date: u0, highest-sale-price: u0 }
                          (map-get? artist-statistics { artist-id: artist-id }))))
      (map-set artist-statistics
        { artist-id: artist-id }
        (merge artist-stats {
          total-registered-works: (+ (get total-registered-works artist-stats) u1),
          total-market-value: (+ (get total-market-value artist-stats) estimated-value)
        })
      )
    )
    
    (var-set next-artwork-id (+ artwork-id u1))
    (var-set total-registered-artworks (+ (var-get total-registered-artworks) u1))
    (ok artwork-id)
  )
)

;; Expert registration
(define-public (register-expert (name (string-ascii 100))
                               (credentials (string-ascii 300))
                               (specialization (string-ascii 200))
                               (institution (string-ascii 150)))
  (let ((expert-id (var-get next-expert-id)))
    (map-set art-experts
      { expert-id: expert-id }
      {
        name: name,
        credentials: credentials,
        specialization: specialization,
        institution: institution,
        verification-status: false,
        successful-authentications: u0,
        disputed-authentications: u0,
        reputation-score: u50, ;; Start with neutral score
        registration-date: stacks-block-height,
        last-activity-date: stacks-block-height,
        expert-wallet: tx-sender
      }
    )
    
    (var-set next-expert-id (+ expert-id u1))
    (ok expert-id)
  )
)

(define-public (verify-expert (expert-id uint))
  (let ((expert-data (unwrap! (map-get? art-experts { expert-id: expert-id }) ERR-EXPERT-NOT-VERIFIED)))
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (default-to false (get authorized (map-get? authorized-administrators { admin: tx-sender })))
                  (default-to false (get verified (map-get? verified-institutions { institution: tx-sender })))) 
              ERR-NOT-AUTHORIZED)
    
    (ok (map-set art-experts
      { expert-id: expert-id }
      (merge expert-data {
        verification-status: true,
        reputation-score: u75, ;; Higher initial score for verified experts
        last-activity-date: stacks-block-height
      })
    ))
  )
)

;; Authentication functions
(define-public (add-expert-opinion (artwork-id uint) 
                                  (expert-id uint)
                                  (authentication-level uint)
                                  (opinion (string-ascii 20))
                                  (confidence uint)
                                  (methodology (string-ascii 200))
                                  (notes (string-ascii 400))
                                  (fee-paid uint))
  (let ((artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) ERR-ARTWORK-NOT-FOUND))
        (expert-data (unwrap! (map-get? art-experts { expert-id: expert-id }) ERR-EXPERT-NOT-VERIFIED)))
    (asserts! (is-eq tx-sender (get expert-wallet expert-data)) ERR-NOT-AUTHORIZED)
    (asserts! (get verification-status expert-data) ERR-EXPERT-NOT-VERIFIED)
    (asserts! (and (>= authentication-level u1) (<= authentication-level u5)) ERR-INVALID-AUTHENTICATION-LEVEL)
    (asserts! (and (>= confidence u1) (<= confidence u100)) ERR-INVALID-AUTHENTICATION-LEVEL)
    
    ;; Record the authentication
    (map-set authentication-records
      { artwork-id: artwork-id, expert-id: expert-id }
      {
        authentication-level: authentication-level,
        opinion: opinion,
        confidence: confidence,
        methodology: methodology,
        notes: notes,
        authentication-date: stacks-block-height,
        fee-paid: fee-paid
      }
    )
    
    ;; Update artwork with new authentication info
    (let ((new-auth-level (if (> authentication-level (get authentication-level artwork-data))
                             authentication-level
                             (get authentication-level artwork-data))))
      (map-set artworks
        { artwork-id: artwork-id }
        (merge artwork-data {
          authentication-level: new-auth-level,
          authentication-status: (if (is-eq opinion "authentic") STATUS-AUTHENTIC
                                     (if (is-eq opinion "forgery") STATUS-FORGERY STATUS-QUESTIONED)),
          last-authentication-date: stacks-block-height,
          expert-opinions: (+ (get expert-opinions artwork-data) u1)
        })
      )
    )
    
    ;; Update expert statistics
    (map-set art-experts
      { expert-id: expert-id }
      (merge expert-data {
        successful-authentications: (+ (get successful-authentications expert-data) u1),
        last-activity-date: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Transfer ownership
(define-public (transfer-ownership (artwork-id uint) 
                                  (new-owner principal)
                                  (sale-price uint)
                                  (ownership-type (string-ascii 30)))
  (let ((artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) ERR-ARTWORK-NOT-FOUND))
        (ownership-data (unwrap! (map-get? current-ownership { artwork-id: artwork-id }) ERR-ARTWORK-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get owner ownership-data)) ERR-NOT-AUTHORIZED)
    
    ;; Update artwork owner
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork-data { current-owner: new-owner })
    )
    
    ;; Update ownership record
    (map-set current-ownership
      { artwork-id: artwork-id }
      {
        owner: new-owner,
        acquisition-date: stacks-block-height,
        acquisition-price: sale-price,
        ownership-type: ownership-type,
        public-display: false,
        insurance-coverage: u0,
        location-public: false
      }
    )
    
    ;; Update artist statistics if this is a sale
    (if (> sale-price u0)
      (let ((artist-stats (default-to 
                            { total-registered-works: u0, total-authenticated-works: u0, total-market-value: u0, forgery-incidents: u0, last-sale-date: u0, highest-sale-price: u0 }
                            (map-get? artist-statistics { artist-id: (get artist-id artwork-data) }))))
        (map-set artist-statistics
          { artist-id: (get artist-id artwork-data) }
          (merge artist-stats {
            last-sale-date: stacks-block-height,
            highest-sale-price: (if (> sale-price (get highest-sale-price artist-stats)) sale-price (get highest-sale-price artist-stats))
          })
        )
      )
      true
    )
    
    (ok true)
  )
)

;; Report forgery
(define-public (report-forgery (artwork-id uint)
                              (reason (string-ascii 300))
                              (evidence (string-ascii 400)))
  (let ((artwork-data (unwrap! (map-get? artworks { artwork-id: artwork-id }) ERR-ARTWORK-NOT-FOUND)))
    (asserts! (is-none (map-get? forgery-reports { artwork-id: artwork-id, reporter: tx-sender })) ERR-FORGERY-ALREADY-REPORTED)
    
    (map-set forgery-reports
      { artwork-id: artwork-id, reporter: tx-sender }
      {
        report-date: stacks-block-height,
        reason: reason,
        evidence: evidence,
        status: "pending",
        investigated-by: none,
        resolution-date: none
      }
    )
    
    ;; Update artwork forgery report count
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork-data {
        forgery-reports: (+ (get forgery-reports artwork-data) u1),
        authentication-status: STATUS-QUESTIONED
      })
    )
    
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-artwork-info (artwork-id uint))
  (map-get? artworks { artwork-id: artwork-id })
)

(define-read-only (get-artist-profile (artist-id uint))
  (map-get? artists { artist-id: artist-id })
)

(define-read-only (get-expert-info (expert-id uint))
  (map-get? art-experts { expert-id: expert-id })
)

(define-read-only (get-authentication-record (artwork-id uint) (expert-id uint))
  (map-get? authentication-records { artwork-id: artwork-id, expert-id: expert-id })
)

(define-read-only (get-current-ownership (artwork-id uint))
  (map-get? current-ownership { artwork-id: artwork-id })
)

(define-read-only (get-forgery-report (artwork-id uint) (reporter principal))
  (map-get? forgery-reports { artwork-id: artwork-id, reporter: reporter })
)

(define-read-only (check-authenticity (artwork-id uint))
  (let ((artwork-data (map-get? artworks { artwork-id: artwork-id })))
    (match artwork-data
      artwork {
        artwork-id: artwork-id,
        authentication-level: (get authentication-level artwork),
        authentication-status: (get authentication-status artwork),
        expert-opinions: (get expert-opinions artwork),
        forgery-reports: (get forgery-reports artwork),
        last-authentication-date: (get last-authentication-date artwork)
      }
      {
        artwork-id: artwork-id,
        authentication-level: u0,
        authentication-status: "not-found",
        expert-opinions: u0,
        forgery-reports: u0,
        last-authentication-date: u0
      }
    )
  )
)

(define-read-only (get-artist-statistics (artist-id uint))
  (map-get? artist-statistics { artist-id: artist-id })
)

(define-read-only (search-by-artist (artist-id uint))
  (ok {
    artist-info: (map-get? artists { artist-id: artist-id }),
    statistics: (map-get? artist-statistics { artist-id: artist-id })
  })
)

(define-read-only (verify-expert-credentials (expert-id uint))
  (let ((expert-data (map-get? art-experts { expert-id: expert-id })))
    (match expert-data
      expert {
        expert-id: expert-id,
        verification-status: (get verification-status expert),
        reputation-score: (get reputation-score expert),
        successful-authentications: (get successful-authentications expert),
        disputed-authentications: (get disputed-authentications expert)
      }
      {
        expert-id: expert-id,
        verification-status: false,
        reputation-score: u0,
        successful-authentications: u0,
        disputed-authentications: u0
      }
    )
  )
)

(define-read-only (get-registry-statistics)
  {
    total-artworks: (- (var-get next-artwork-id) u1),
    total-artists: (- (var-get next-artist-id) u1),
    total-experts: (- (var-get next-expert-id) u1),
    total-registered-artworks: (var-get total-registered-artworks),
    total-verified-artists: (var-get total-verified-artists)
  }
)

;; Private helper functions

(define-private (is-authorized-admin (user principal))
  (or (is-eq user CONTRACT-OWNER)
      (default-to false (get authorized (map-get? authorized-administrators { admin: user })))
      (default-to false (get verified (map-get? verified-institutions { institution: user }))))
)

(define-private (calculate-authentication-confidence (artwork-id uint))
  ;; This would calculate overall confidence based on multiple expert opinions
  ;; For now, return a simple average (implementation would be more complex in production)
  u50
)
