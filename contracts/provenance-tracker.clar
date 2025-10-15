;; title: provenance-tracker
;; version: 1.0.0
;; summary: Comprehensive provenance tracking for artwork ownership history and authentication events
;; description: Records all ownership transfers, authentication events, exhibitions, and market transactions

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-ARTWORK-NOT-FOUND (err u201))
(define-constant ERR-TRANSACTION-NOT-FOUND (err u202))
(define-constant ERR-INVALID-PRICE (err u203))
(define-constant ERR-INVALID-DATE (err u204))
(define-constant ERR-DUPLICATE-TRANSACTION (err u205))
(define-constant ERR-INSUFFICIENT-AUTHENTICATION (err u206))
(define-constant ERR-EXHIBITION-NOT-FOUND (err u207))
(define-constant ERR-INVALID-VALUATION (err u208))

;; Transaction types
(define-constant TRANSACTION-SALE "sale")
(define-constant TRANSACTION-GIFT "gift")
(define-constant TRANSACTION-INHERITANCE "inheritance")
(define-constant TRANSACTION-LOAN "loan")
(define-constant TRANSACTION-RETURN "return")
(define-constant TRANSACTION-AUCTION "auction")

;; Authentication event types
(define-constant AUTH-VISUAL "visual-analysis")
(define-constant AUTH-SCIENTIFIC "scientific-analysis")
(define-constant AUTH-HISTORICAL "historical-research")
(define-constant AUTH-COMPARATIVE "comparative-analysis")
(define-constant AUTH-TECHNICAL "technical-examination")

;; data variables
(define-data-var next-transaction-id uint u1)
(define-data-var next-authentication-event-id uint u1)
(define-data-var next-exhibition-id uint u1)
(define-data-var next-valuation-id uint u1)
(define-data-var total-recorded-transactions uint u0)
(define-data-var total-authentication-events uint u0)

;; data maps
;; Complete transaction history
(define-map ownership-transactions
  { transaction-id: uint }
  {
    artwork-id: uint,
    transaction-type: (string-ascii 30),
    from-owner: (optional principal),
    to-owner: principal,
    transaction-date: uint,
    sale-price: uint, ;; in microSTX, 0 for gifts/inheritance
    currency: (string-ascii 10), ;; "STX", "USD", "EUR", etc.
    auction-house: (optional (string-ascii 100)),
    gallery: (optional (string-ascii 100)),
    transaction-hash: (string-ascii 64), ;; blockchain tx hash if applicable
    documentation: (string-ascii 300), ;; receipts, contracts, certificates
    witnesses: (list 5 principal), ;; transaction witnesses
    insurance-transfer: bool,
    condition-at-transfer: (string-ascii 200),
    location-change: bool,
    new-location: (string-ascii 200),
    verified: bool,
    verified-by: (optional principal)
  }
)

;; Authentication events from experts and institutions
(define-map authentication-events
  { event-id: uint }
  {
    artwork-id: uint,
    event-type: (string-ascii 30),
    authenticator: principal,
    authenticator-name: (string-ascii 100),
    institution: (string-ascii 150),
    authentication-date: uint,
    methodology: (string-ascii 200),
    equipment-used: (optional (string-ascii 200)), ;; X-ray, infrared, etc.
    conclusion: (string-ascii 30), ;; "authentic", "forgery", "attribution-questioned", "inconclusive"
    confidence-level: uint, ;; 1-100
    detailed-analysis: (string-ascii 500),
    supporting-evidence: (string-ascii 300),
    cost: uint,
    report-hash: (string-ascii 64), ;; hash of full report document
    peer-reviewed: bool,
    challenges: uint ;; number of challenges to this authentication
  }
)

;; Exhibition and display history
(define-map exhibition-history
  { exhibition-id: uint }
  {
    artwork-id: uint,
    exhibition-name: (string-ascii 200),
    venue: (string-ascii 150),
    venue-location: (string-ascii 100), ;; city, country
    start-date: uint,
    end-date: uint,
    exhibition-type: (string-ascii 50), ;; "museum", "gallery", "art-fair", "private"
    curator: (optional (string-ascii 100)),
    catalog-number: (optional (string-ascii 50)),
    insurance-value: uint,
    security-level: (string-ascii 30), ;; "standard", "high", "maximum"
    condition-report: (string-ascii 300),
    visitor-count: (optional uint),
    media-coverage: bool,
    catalog-published: bool
  }
)

;; Market valuations and appraisals
(define-map market-valuations
  { valuation-id: uint }
  {
    artwork-id: uint,
    appraiser: principal,
    appraiser-name: (string-ascii 100),
    appraisal-firm: (string-ascii 100),
    valuation-date: uint,
    valuation-purpose: (string-ascii 50), ;; "insurance", "sale", "donation", "estate"
    appraised-value: uint,
    currency: (string-ascii 10),
    methodology: (string-ascii 200), ;; comparable sales, cost approach, etc.
    market-conditions: (string-ascii 300),
    comparable-works: (list 5 uint), ;; IDs of comparable artworks
    confidence-range: { low: uint, high: uint }, ;; value range
    valid-until: uint,
    report-hash: (string-ascii 64)
  }
)

;; Location tracking
(define-map location-history
  { artwork-id: uint, sequence: uint }
  {
    location: (string-ascii 200),
    location-type: (string-ascii 30), ;; "private", "museum", "gallery", "storage", "transit"
    start-date: uint,
    end-date: (optional uint),
    custodian: principal,
    security-level: (string-ascii 30),
    environmental-conditions: (string-ascii 200), ;; temperature, humidity, light exposure
    public-access: bool,
    insurance-coverage: uint,
    condition-monitoring: bool
  }
)

;; Insurance records
(define-map insurance-records
  { artwork-id: uint, policy-start: uint }
  {
    insurer: (string-ascii 100),
    policy-number: (string-ascii 50),
    coverage-amount: uint,
    premium: uint,
    policy-end: uint,
    coverage-type: (string-ascii 50), ;; "all-risk", "named-perils", "transit"
    deductible: uint,
    appraisal-required: bool,
    conservation-requirements: (string-ascii 200),
    claims-history: uint
  }
)

;; Suspicious activity tracking
(define-map suspicious-activity
  { artwork-id: uint, incident-id: uint }
  {
    reported-by: principal,
    incident-type: (string-ascii 50), ;; "forgery-suspected", "stolen", "disputed-ownership"
    incident-date: uint,
    description: (string-ascii 400),
    evidence: (string-ascii 300),
    authorities-notified: bool,
    case-number: (optional (string-ascii 50)),
    resolution-status: (string-ascii 30), ;; "pending", "resolved", "dismissed"
    resolution-date: (optional uint),
    impact-on-authenticity: bool
  }
)

;; Access control and authorization
(define-map authorized-verifiers { verifier: principal } { authorized: bool, expertise: (string-ascii 100) })
(define-map trusted-institutions { institution: principal } { verified: bool, name: (string-ascii 100) })

;; Statistics and analytics
(define-map artwork-statistics
  { artwork-id: uint }
  {
    total-transactions: uint,
    total-authentications: uint,
    total-exhibitions: uint,
    total-valuations: uint,
    highest-valuation: uint,
    latest-valuation: uint,
    authentication-consensus: uint, ;; percentage of experts who agree it's authentic
    market-activity-score: uint, ;; 0-100 based on transaction frequency
    provenance-completeness: uint ;; 0-100 based on documentation completeness
  }
)

;; public functions

;; Administrative functions
(define-public (authorize-verifier (verifier principal) (expertise (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-verifiers { verifier: verifier } { authorized: true, expertise: expertise }))
  )
)

(define-public (verify-institution (institution principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set trusted-institutions { institution: institution } { verified: true, name: name }))
  )
)

;; Transaction recording
(define-public (record-transaction (artwork-id uint)
                                  (transaction-type (string-ascii 30))
                                  (from-owner (optional principal))
                                  (to-owner principal)
                                  (sale-price uint)
                                  (currency (string-ascii 10))
                                  (auction-house (optional (string-ascii 100)))
                                  (gallery (optional (string-ascii 100)))
                                  (documentation (string-ascii 300))
                                  (witnesses (list 5 principal))
                                  (condition-at-transfer (string-ascii 200))
                                  (new-location (string-ascii 200)))
  (let ((transaction-id (var-get next-transaction-id)))
    (asserts! (> artwork-id u0) ERR-ARTWORK-NOT-FOUND)
    (asserts! (>= sale-price u0) ERR-INVALID-PRICE)
    
    ;; Check authorization - either current owner or authorized verifier
    (asserts! (or (and (is-some from-owner) (is-eq tx-sender (unwrap-panic from-owner)))
                  (is-eq tx-sender to-owner)
                  (default-to false (get authorized (map-get? authorized-verifiers { verifier: tx-sender })))) 
              ERR-NOT-AUTHORIZED)
    
    (map-set ownership-transactions
      { transaction-id: transaction-id }
      {
        artwork-id: artwork-id,
        transaction-type: transaction-type,
        from-owner: from-owner,
        to-owner: to-owner,
        transaction-date: stacks-block-height,
        sale-price: sale-price,
        currency: currency,
        auction-house: auction-house,
        gallery: gallery,
        transaction-hash: "", ;; Could be filled with actual blockchain hash
        documentation: documentation,
        witnesses: witnesses,
        insurance-transfer: false, ;; Default, can be updated separately
        condition-at-transfer: condition-at-transfer,
        location-change: true,
        new-location: new-location,
        verified: false, ;; Requires separate verification
        verified-by: none
      }
    )
    
    ;; Update location history
    (let ((location-sequence (+ (get-location-sequence artwork-id) u1)))
      (map-set location-history
        { artwork-id: artwork-id, sequence: location-sequence }
        {
          location: new-location,
          location-type: "private", ;; Default, can be updated
          start-date: stacks-block-height,
          end-date: none,
          custodian: to-owner,
          security-level: "standard",
          environmental-conditions: "standard",
          public-access: false,
          insurance-coverage: u0,
          condition-monitoring: false
        }
      )
    )
    
    ;; Update statistics
    (update-artwork-statistics artwork-id transaction-id "transaction")
    
    (var-set next-transaction-id (+ transaction-id u1))
    (var-set total-recorded-transactions (+ (var-get total-recorded-transactions) u1))
    (ok transaction-id)
  )
)

;; Authentication event recording
(define-public (add-authentication-event (artwork-id uint)
                                         (event-type (string-ascii 30))
                                         (authenticator-name (string-ascii 100))
                                         (institution (string-ascii 150))
                                         (methodology (string-ascii 200))
                                         (equipment-used (optional (string-ascii 200)))
                                         (conclusion (string-ascii 30))
                                         (confidence-level uint)
                                         (detailed-analysis (string-ascii 500))
                                         (supporting-evidence (string-ascii 300))
                                         (cost uint)
                                         (report-hash (string-ascii 64)))
  (let ((event-id (var-get next-authentication-event-id)))
    (asserts! (> artwork-id u0) ERR-ARTWORK-NOT-FOUND)
    (asserts! (and (>= confidence-level u1) (<= confidence-level u100)) ERR-INSUFFICIENT-AUTHENTICATION)
    (asserts! (or (default-to false (get authorized (map-get? authorized-verifiers { verifier: tx-sender })))
                  (default-to false (get verified (map-get? trusted-institutions { institution: tx-sender })))) 
              ERR-NOT-AUTHORIZED)
    
    (map-set authentication-events
      { event-id: event-id }
      {
        artwork-id: artwork-id,
        event-type: event-type,
        authenticator: tx-sender,
        authenticator-name: authenticator-name,
        institution: institution,
        authentication-date: stacks-block-height,
        methodology: methodology,
        equipment-used: equipment-used,
        conclusion: conclusion,
        confidence-level: confidence-level,
        detailed-analysis: detailed-analysis,
        supporting-evidence: supporting-evidence,
        cost: cost,
        report-hash: report-hash,
        peer-reviewed: false, ;; Default, can be updated
        challenges: u0
      }
    )
    
    ;; Update statistics
    (update-artwork-statistics artwork-id event-id "authentication")
    
    (var-set next-authentication-event-id (+ event-id u1))
    (var-set total-authentication-events (+ (var-get total-authentication-events) u1))
    (ok event-id)
  )
)

;; Exhibition recording
(define-public (record-exhibition (artwork-id uint)
                                  (exhibition-name (string-ascii 200))
                                  (venue (string-ascii 150))
                                  (venue-location (string-ascii 100))
                                  (start-date uint)
                                  (end-date uint)
                                  (exhibition-type (string-ascii 50))
                                  (curator (optional (string-ascii 100)))
                                  (catalog-number (optional (string-ascii 50)))
                                  (insurance-value uint))
  (let ((exhibition-id (var-get next-exhibition-id)))
    (asserts! (> artwork-id u0) ERR-ARTWORK-NOT-FOUND)
    (asserts! (< start-date end-date) ERR-INVALID-DATE)
    (asserts! (<= start-date stacks-block-height) ERR-INVALID-DATE)
    
    (map-set exhibition-history
      { exhibition-id: exhibition-id }
      {
        artwork-id: artwork-id,
        exhibition-name: exhibition-name,
        venue: venue,
        venue-location: venue-location,
        start-date: start-date,
        end-date: end-date,
        exhibition-type: exhibition-type,
        curator: curator,
        catalog-number: catalog-number,
        insurance-value: insurance-value,
        security-level: "standard",
        condition-report: "",
        visitor-count: none,
        media-coverage: false,
        catalog-published: false
      }
    )
    
    ;; Update statistics
    (update-artwork-statistics artwork-id exhibition-id "exhibition")
    
    (var-set next-exhibition-id (+ exhibition-id u1))
    (ok exhibition-id)
  )
)

;; Market valuation recording
(define-public (update-insurance-valuation (artwork-id uint)
                                           (appraiser-name (string-ascii 100))
                                           (appraisal-firm (string-ascii 100))
                                           (appraised-value uint)
                                           (currency (string-ascii 10))
                                           (valuation-purpose (string-ascii 50))
                                           (methodology (string-ascii 200))
                                           (market-conditions (string-ascii 300))
                                           (comparable-works (list 5 uint))
                                           (low-range uint)
                                           (high-range uint)
                                           (valid-until uint)
                                           (report-hash (string-ascii 64)))
  (let ((valuation-id (var-get next-valuation-id)))
    (asserts! (> artwork-id u0) ERR-ARTWORK-NOT-FOUND)
    (asserts! (> appraised-value u0) ERR-INVALID-VALUATION)
    (asserts! (< stacks-block-height valid-until) ERR-INVALID-DATE)
    (asserts! (or (default-to false (get authorized (map-get? authorized-verifiers { verifier: tx-sender })))
                  (default-to false (get verified (map-get? trusted-institutions { institution: tx-sender })))) 
              ERR-NOT-AUTHORIZED)
    
    (map-set market-valuations
      { valuation-id: valuation-id }
      {
        artwork-id: artwork-id,
        appraiser: tx-sender,
        appraiser-name: appraiser-name,
        appraisal-firm: appraisal-firm,
        valuation-date: stacks-block-height,
        valuation-purpose: valuation-purpose,
        appraised-value: appraised-value,
        currency: currency,
        methodology: methodology,
        market-conditions: market-conditions,
        comparable-works: comparable-works,
        confidence-range: { low: low-range, high: high-range },
        valid-until: valid-until,
        report-hash: report-hash
      }
    )
    
    ;; Update statistics
    (update-artwork-statistics artwork-id valuation-id "valuation")
    
    (var-set next-valuation-id (+ valuation-id u1))
    (ok valuation-id)
  )
)

;; Update location
(define-public (update-location (artwork-id uint)
                               (new-location (string-ascii 200))
                               (location-type (string-ascii 30))
                               (custodian principal)
                               (security-level (string-ascii 30))
                               (environmental-conditions (string-ascii 200))
                               (public-access bool)
                               (insurance-coverage uint))
  (let ((location-sequence (+ (get-location-sequence artwork-id) u1)))
    (asserts! (> artwork-id u0) ERR-ARTWORK-NOT-FOUND)
    
    (map-set location-history
      { artwork-id: artwork-id, sequence: location-sequence }
      {
        location: new-location,
        location-type: location-type,
        start-date: stacks-block-height,
        end-date: none,
        custodian: custodian,
        security-level: security-level,
        environmental-conditions: environmental-conditions,
        public-access: public-access,
        insurance-coverage: insurance-coverage,
        condition-monitoring: true
      }
    )
    
    (ok location-sequence)
  )
)

;; Flag suspicious activity
(define-public (flag-suspicious-activity (artwork-id uint)
                                         (incident-type (string-ascii 50))
                                         (description (string-ascii 400))
                                         (evidence (string-ascii 300))
                                         (authorities-notified bool)
                                         (case-number (optional (string-ascii 50))))
  (let ((incident-id (+ (get-incident-count artwork-id) u1)))
    (asserts! (> artwork-id u0) ERR-ARTWORK-NOT-FOUND)
    
    (map-set suspicious-activity
      { artwork-id: artwork-id, incident-id: incident-id }
      {
        reported-by: tx-sender,
        incident-type: incident-type,
        incident-date: stacks-block-height,
        description: description,
        evidence: evidence,
        authorities-notified: authorities-notified,
        case-number: case-number,
        resolution-status: "pending",
        resolution-date: none,
        impact-on-authenticity: (is-eq incident-type "forgery-suspected")
      }
    )
    
    (ok incident-id)
  )
)

;; Read-only functions

(define-read-only (get-provenance-chain (artwork-id uint))
  ;; This would return a structured view of all ownership transfers
  ;; For now, returning basic info structure
  (ok {
    artwork-id: artwork-id,
    total-transactions: (default-to u0 (get total-transactions (map-get? artwork-statistics { artwork-id: artwork-id })))
  })
)

(define-read-only (get-transaction-details (transaction-id uint))
  (map-get? ownership-transactions { transaction-id: transaction-id })
)

(define-read-only (get-authentication-event (event-id uint))
  (map-get? authentication-events { event-id: event-id })
)

(define-read-only (check-authentication-events (artwork-id uint))
  (ok {
    artwork-id: artwork-id,
    total-authentications: (default-to u0 (get total-authentications (map-get? artwork-statistics { artwork-id: artwork-id }))),
    authentication-consensus: (default-to u0 (get authentication-consensus (map-get? artwork-statistics { artwork-id: artwork-id })))
  })
)

(define-read-only (get-current-status (artwork-id uint))
  (let ((stats (map-get? artwork-statistics { artwork-id: artwork-id })))
    (match stats
      statistics {
        artwork-id: artwork-id,
        latest-valuation: (get latest-valuation statistics),
        authentication-consensus: (get authentication-consensus statistics),
        provenance-completeness: (get provenance-completeness statistics),
        market-activity-score: (get market-activity-score statistics)
      }
      {
        artwork-id: artwork-id,
        latest-valuation: u0,
        authentication-consensus: u0,
        provenance-completeness: u0,
        market-activity-score: u0
      }
    )
  )
)

(define-read-only (calculate-market-value (artwork-id uint))
  (let ((stats (map-get? artwork-statistics { artwork-id: artwork-id })))
    (match stats
      statistics (ok {
        current-estimate: (get latest-valuation statistics),
        highest-valuation: (get highest-valuation statistics),
        market-activity: (get market-activity-score statistics)
      })
      (ok { current-estimate: u0, highest-valuation: u0, market-activity: u0 })
    )
  )
)

(define-read-only (get-exhibition-history (artwork-id uint))
  (ok {
    artwork-id: artwork-id,
    total-exhibitions: (default-to u0 (get total-exhibitions (map-get? artwork-statistics { artwork-id: artwork-id })))
  })
)

(define-read-only (get-location-sequence (artwork-id uint))
  ;; This would calculate the highest sequence number for an artwork's location history
  ;; For now, returning a simple default
  u0
)

(define-read-only (get-incident-count (artwork-id uint))
  ;; This would count suspicious activity incidents for an artwork
  ;; For now, returning a simple default
  u0
)

(define-read-only (get-provenance-statistics)
  {
    total-transactions: (var-get total-recorded-transactions),
    total-authentications: (var-get total-authentication-events),
    total-exhibitions: (- (var-get next-exhibition-id) u1),
    total-valuations: (- (var-get next-valuation-id) u1)
  }
)

;; Private helper functions

(define-private (update-artwork-statistics (artwork-id uint) (event-id uint) (event-type (string-ascii 20)))
  (let ((current-stats (default-to 
                        { total-transactions: u0, total-authentications: u0, total-exhibitions: u0, total-valuations: u0, highest-valuation: u0, latest-valuation: u0, authentication-consensus: u0, market-activity-score: u0, provenance-completeness: u0 }
                        (map-get? artwork-statistics { artwork-id: artwork-id }))))
    (map-set artwork-statistics
      { artwork-id: artwork-id }
      (merge current-stats 
        (if (is-eq event-type "transaction")
            { total-transactions: (+ (get total-transactions current-stats) u1),
              total-authentications: (get total-authentications current-stats),
              total-exhibitions: (get total-exhibitions current-stats),
              total-valuations: (get total-valuations current-stats),
              highest-valuation: (get highest-valuation current-stats),
              latest-valuation: (get latest-valuation current-stats),
              authentication-consensus: (get authentication-consensus current-stats),
              market-activity-score: (get market-activity-score current-stats),
              provenance-completeness: (get provenance-completeness current-stats) }
            (if (is-eq event-type "authentication")
                { total-transactions: (get total-transactions current-stats),
                  total-authentications: (+ (get total-authentications current-stats) u1),
                  total-exhibitions: (get total-exhibitions current-stats),
                  total-valuations: (get total-valuations current-stats),
                  highest-valuation: (get highest-valuation current-stats),
                  latest-valuation: (get latest-valuation current-stats),
                  authentication-consensus: (get authentication-consensus current-stats),
                  market-activity-score: (get market-activity-score current-stats),
                  provenance-completeness: (get provenance-completeness current-stats) }
                (if (is-eq event-type "exhibition")
                    { total-transactions: (get total-transactions current-stats),
                      total-authentications: (get total-authentications current-stats),
                      total-exhibitions: (+ (get total-exhibitions current-stats) u1),
                      total-valuations: (get total-valuations current-stats),
                      highest-valuation: (get highest-valuation current-stats),
                      latest-valuation: (get latest-valuation current-stats),
                      authentication-consensus: (get authentication-consensus current-stats),
                      market-activity-score: (get market-activity-score current-stats),
                      provenance-completeness: (get provenance-completeness current-stats) }
                    { total-transactions: (get total-transactions current-stats),
                      total-authentications: (get total-authentications current-stats),
                      total-exhibitions: (get total-exhibitions current-stats),
                      total-valuations: (+ (get total-valuations current-stats) u1),
                      highest-valuation: (get highest-valuation current-stats),
                      latest-valuation: (get latest-valuation current-stats),
                      authentication-consensus: (get authentication-consensus current-stats),
                      market-activity-score: (get market-activity-score current-stats),
                      provenance-completeness: (get provenance-completeness current-stats) }
                )
            )
        )
      )
    )
    true
  )
)

(define-private (is-authorized-user (user principal))
  (or (is-eq user CONTRACT-OWNER)
      (default-to false (get authorized (map-get? authorized-verifiers { verifier: user })))
      (default-to false (get verified (map-get? trusted-institutions { institution: user }))))
)
