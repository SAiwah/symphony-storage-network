;; symphony-storage-network
;; Primary system architect identity
(define-constant NETWORK-ARCHITECT tx-sender)

;; Core operational state trackers
(define-data-var total-frequency-assets uint u0)
(define-data-var master-collection-index uint u0)

;; System response indicators for enhanced troubleshooting
(define-constant RESPONSE-DUPLICATE-FREQUENCY (err u302))
(define-constant RESPONSE-FREQUENCY-MISSING (err u301))
(define-constant RESPONSE-INVALID-FREQUENCY-TITLE (err u303))
(define-constant RESPONSE-DURATION-OUT-OF-BOUNDS (err u304))
(define-constant RESPONSE-ACCESS-LEVEL-INSUFFICIENT (err u305))
(define-constant RESPONSE-AUTHORIZATION-DENIED (err u306))
(define-constant RESPONSE-RESTRICTED-TO-ARCHITECT (err u307))
(define-constant RESPONSE-FORBIDDEN-ACTION (err u308))

;; Extended storage architecture for comprehensive sonic asset management
(define-map quantum-frequency-vault
    {frequency-identifier: uint}
    {
        sonic-title: (string-ascii 64),
        original-composer: (string-ascii 32),
        current-guardian: principal,
        duration-in-seconds: uint,
        timestamp-registered: uint,
        genre-classification: (string-ascii 32),
        metadata-tags: (list 8 (string-ascii 24))
    }
)

;; Permission matrix for frequency asset interactions
(define-map guardian-permissions
    {frequency-identifier: uint, authorized-user: principal}
    {access-granted: bool}
)

;; User-specific collection management system
(define-map user-collection-metadata
    {collection-owner: principal}
    {most-recent-collection: uint}
)

;; Comprehensive collection storage with enhanced metadata
(define-map sonic-collections
    {owner: principal, collection-sequence: uint}
    {
        collection-name: (string-ascii 64),
        detailed-summary: (string-ascii 128),
        genesis-block: uint,
        last-modified-block: uint,
        total-frequencies: uint,
        open-to-public: bool
    }
)

;; Collection membership tracking with temporal data
(define-map collection-frequency-mapping
    {collection-owner: principal, collection-sequence: uint, frequency-identifier: uint}
    {
        inclusion-timestamp: uint,
        ordering-position: uint
    }
)

;; Historical access management records
(define-map permission-audit-trail
    {frequency-identifier: uint, permission-granter: principal, permission-receiver: principal}
    {
        permission-granted-at: uint,
        permission-revoked-at: uint,
        status-active: bool
    }
)

;; User evaluation system for frequency assets
(define-map frequency-evaluations
    {frequency-identifier: uint, evaluating-user: principal}
    {
        evaluation-score: uint,
        written-review: (optional (string-ascii 256)),
        last-evaluation-timestamp: uint,
        first-evaluation-timestamp: uint
    }
)

;; Aggregated evaluation statistics per frequency
(define-map frequency-evaluation-summary
    {frequency-identifier: uint}
    {
        total-evaluations: uint,
        most-recent-evaluation: uint
    }
)

;; Curated compilation system for thematic frequency groupings
(define-map thematic-compilations
    {compilation-id: uint}
    {
        compilation-title: (string-ascii 64),
        compilation-narrative: (string-ascii 256),
        primary-curator: principal,
        thematic-focus: (string-ascii 32),
        compilation-genesis: uint,
        compilation-last-update: uint,
        frequency-count: uint,
        accepts-community-additions: bool
    }
)

;; Compilation collaboration tracking
(define-map compilation-collaborators
    {compilation-id: uint, collaborator: principal}
    {
        is-active-collaborator: bool,
        collaboration-started: uint,
        has-curator-privileges: bool
    }
)

;; Compilation content organization
(define-map compilation-frequency-roster
    {compilation-id: uint, frequency-identifier: uint}
    {
        contributor: principal,
        contribution-timestamp: uint
    }
)

;; Internal validation functions for system integrity
(define-private (frequency-exists-in-vault (frequency-identifier uint))
    (is-some (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}))
)

(define-private (verify-frequency-guardian (frequency-identifier uint) (potential-guardian principal))
    (match (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier})
        frequency-data (is-eq (get current-guardian frequency-data) potential-guardian)
        false
    )
)

(define-private (extract-frequency-duration (frequency-identifier uint))
    (default-to u0 
        (get duration-in-seconds 
            (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier})
        )
    )
)

(define-private (validate-metadata-tag (tag (string-ascii 24)))
    (and 
        (> (len tag) u0)
        (< (len tag) u25)
    )
)

(define-private (validate-complete-metadata (metadata-collection (list 8 (string-ascii 24))))
    (and
        (> (len metadata-collection) u0)
        (<= (len metadata-collection) u8)
        (is-eq (len (filter validate-metadata-tag metadata-collection)) (len metadata-collection))
    )
)

(define-private (retrieve-user-latest-collection (user principal))
    (get most-recent-collection (default-to {most-recent-collection: u0} 
        (map-get? user-collection-metadata {collection-owner: user})))
)

(define-private (package-frequency-for-processing (frequency-identifier uint))
    {frequency-identifier: frequency-identifier}
)

(define-private (process-compilation-addition (frequency-data {frequency-identifier: uint}))
    (let
        ((frequency-identifier (get frequency-identifier frequency-data)))
        (and 
            (frequency-exists-in-vault frequency-identifier)
            (map-insert compilation-frequency-roster
                {compilation-id: (var-get master-collection-index), frequency-identifier: frequency-identifier}
                {
                    contributor: tx-sender,
                    contribution-timestamp: block-height
                }
            )
        )
    )
)

;; Core frequency registration functionality with comprehensive validation
(define-public (register-sonic-frequency 
        (sonic-title (string-ascii 64))
        (original-composer (string-ascii 32))
        (duration-in-seconds uint)
        (genre-classification (string-ascii 32))
        (metadata-tags (list 8 (string-ascii 24)))
    )
    (let
        ((new-frequency-id (+ (var-get total-frequency-assets) u1)))

        (asserts! (and (> (len sonic-title) u0) (< (len sonic-title) u65)) RESPONSE-INVALID-FREQUENCY-TITLE)
        (asserts! (and (> (len original-composer) u0) (< (len original-composer) u33)) RESPONSE-INVALID-FREQUENCY-TITLE)
        (asserts! (and (> duration-in-seconds u0) (< duration-in-seconds u10000)) RESPONSE-DURATION-OUT-OF-BOUNDS)
        (asserts! (and (> (len genre-classification) u0) (< (len genre-classification) u33)) RESPONSE-INVALID-FREQUENCY-TITLE)
        (asserts! (validate-complete-metadata metadata-tags) RESPONSE-INVALID-FREQUENCY-TITLE)

        (map-insert quantum-frequency-vault
            {frequency-identifier: new-frequency-id}
            {
                sonic-title: sonic-title,
                original-composer: original-composer,
                current-guardian: tx-sender,
                duration-in-seconds: duration-in-seconds,
                timestamp-registered: block-height,
                genre-classification: genre-classification,
                metadata-tags: metadata-tags
            }
        )

        (map-insert guardian-permissions
            {frequency-identifier: new-frequency-id, authorized-user: tx-sender}
            {access-granted: true}
        )

        (var-set total-frequency-assets new-frequency-id)
        (ok new-frequency-id)
    )
)

;; Guardian-controlled frequency removal from quantum vault
(define-public (remove-sonic-frequency (frequency-identifier uint))
    (let
        ((frequency-data (unwrap! (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}) RESPONSE-FREQUENCY-MISSING)))

        (asserts! (frequency-exists-in-vault frequency-identifier) RESPONSE-FREQUENCY-MISSING)
        (asserts! (is-eq (get current-guardian frequency-data) tx-sender) RESPONSE-ACCESS-LEVEL-INSUFFICIENT)

        (map-delete quantum-frequency-vault {frequency-identifier: frequency-identifier})
        (map-delete guardian-permissions {frequency-identifier: frequency-identifier, authorized-user: tx-sender})
        (ok true)
    )
)

;; Guardianship transfer mechanism with validation protocols
(define-public (transfer-frequency-guardianship (frequency-identifier uint) (new-guardian principal))
    (let
        ((frequency-data (unwrap! (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}) RESPONSE-FREQUENCY-MISSING)))

        (asserts! (frequency-exists-in-vault frequency-identifier) RESPONSE-FREQUENCY-MISSING)
        (asserts! (is-eq (get current-guardian frequency-data) tx-sender) RESPONSE-ACCESS-LEVEL-INSUFFICIENT)

        (map-set quantum-frequency-vault
            {frequency-identifier: frequency-identifier}
            (merge frequency-data {current-guardian: new-guardian})
        )
        (ok true)
    )
)

;; Comprehensive metadata modification system for frequency assets
(define-public (modify-frequency-metadata 
        (frequency-identifier uint) 
        (revised-title (string-ascii 64)) 
        (revised-duration uint) 
        (revised-genre (string-ascii 32)) 
        (revised-metadata (list 8 (string-ascii 24)))
    )
    (let
        ((frequency-data (unwrap! (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}) RESPONSE-FREQUENCY-MISSING)))

        (asserts! (frequency-exists-in-vault frequency-identifier) RESPONSE-FREQUENCY-MISSING)
        (asserts! (is-eq (get current-guardian frequency-data) tx-sender) RESPONSE-ACCESS-LEVEL-INSUFFICIENT)
        (asserts! (and (> (len revised-title) u0) (< (len revised-title) u65)) RESPONSE-INVALID-FREQUENCY-TITLE)
        (asserts! (and (> revised-duration u0) (< revised-duration u10000)) RESPONSE-DURATION-OUT-OF-BOUNDS)
        (asserts! (and (> (len revised-genre) u0) (< (len revised-genre) u33)) RESPONSE-INVALID-FREQUENCY-TITLE)
        (asserts! (validate-complete-metadata revised-metadata) RESPONSE-INVALID-FREQUENCY-TITLE)

        (map-set quantum-frequency-vault
            {frequency-identifier: frequency-identifier}
            (merge frequency-data {
                sonic-title: revised-title,
                duration-in-seconds: revised-duration,
                genre-classification: revised-genre,
                metadata-tags: revised-metadata
            })
        )
        (ok true)
    )
)

;; Collection integration system with access verification
(define-public (integrate-frequency-into-collection 
        (collection-sequence uint)
        (frequency-identifier uint)
    )
    (let
        ((collection-data (unwrap! (map-get? sonic-collections {owner: tx-sender, collection-sequence: collection-sequence}) RESPONSE-FREQUENCY-MISSING))
         (frequency-data (unwrap! (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}) RESPONSE-FREQUENCY-MISSING))
         (user-permissions (default-to {access-granted: false} (map-get? guardian-permissions {frequency-identifier: frequency-identifier, authorized-user: tx-sender}))))

        (asserts! (frequency-exists-in-vault frequency-identifier) RESPONSE-FREQUENCY-MISSING)
        (asserts! (or 
                    (is-eq (get current-guardian frequency-data) tx-sender)
                    (get access-granted user-permissions)
                  ) 
                RESPONSE-AUTHORIZATION-DENIED)

        (asserts! (is-none (map-get? collection-frequency-mapping {collection-owner: tx-sender, collection-sequence: collection-sequence, frequency-identifier: frequency-identifier})) 
                 RESPONSE-DUPLICATE-FREQUENCY)

        (ok true)
    )
)

;; Permission granting system with comprehensive audit trail
(define-public (authorize-frequency-access 
        (frequency-identifier uint)
        (target-user principal)
    )
    (let
        ((frequency-data (unwrap! (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}) RESPONSE-FREQUENCY-MISSING)))

        (asserts! (frequency-exists-in-vault frequency-identifier) RESPONSE-FREQUENCY-MISSING)
        (asserts! (is-eq (get current-guardian frequency-data) tx-sender) RESPONSE-ACCESS-LEVEL-INSUFFICIENT)
        (asserts! (not (is-eq tx-sender target-user)) RESPONSE-INVALID-FREQUENCY-TITLE)

        (asserts! (is-none (map-get? guardian-permissions {frequency-identifier: frequency-identifier, authorized-user: target-user})) 
                 RESPONSE-DUPLICATE-FREQUENCY)

        (map-insert guardian-permissions
            {frequency-identifier: frequency-identifier, authorized-user: target-user}
            {access-granted: true}
        )

        (map-insert permission-audit-trail
            {frequency-identifier: frequency-identifier, permission-granter: tx-sender, permission-receiver: target-user}
            {
                permission-granted-at: block-height,
                permission-revoked-at: u0,
                status-active: true
            }
        )

        (ok true)
    )
)

;; Permission revocation with audit trail maintenance
(define-public (revoke-frequency-authorization 
        (frequency-identifier uint)
        (target-user principal)
    )
    (let
        ((frequency-data (unwrap! (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}) RESPONSE-FREQUENCY-MISSING))
         (audit-data (unwrap! (map-get? permission-audit-trail {frequency-identifier: frequency-identifier, permission-granter: tx-sender, permission-receiver: target-user}) RESPONSE-FREQUENCY-MISSING)))

        (asserts! (frequency-exists-in-vault frequency-identifier) RESPONSE-FREQUENCY-MISSING)
        (asserts! (is-eq (get current-guardian frequency-data) tx-sender) RESPONSE-ACCESS-LEVEL-INSUFFICIENT)
        (asserts! (get status-active audit-data) RESPONSE-AUTHORIZATION-DENIED)

        (ok true)
    )
)

;; Community evaluation system with validation and aggregation
(define-public (submit-frequency-evaluation 
        (frequency-identifier uint)
        (evaluation-score uint)
        (written-review (optional (string-ascii 256)))
    )
    (let
        ((frequency-data (unwrap! (map-get? quantum-frequency-vault {frequency-identifier: frequency-identifier}) RESPONSE-FREQUENCY-MISSING))
         (user-permissions (default-to {access-granted: false} (map-get? guardian-permissions {frequency-identifier: frequency-identifier, authorized-user: tx-sender})))
         (existing-evaluation (map-get? frequency-evaluations {frequency-identifier: frequency-identifier, evaluating-user: tx-sender})))

        (asserts! (frequency-exists-in-vault frequency-identifier) RESPONSE-FREQUENCY-MISSING)
        (asserts! (or 
                    (is-eq (get current-guardian frequency-data) tx-sender)
                    (get access-granted user-permissions)
                  ) 
                RESPONSE-AUTHORIZATION-DENIED)
        (asserts! (and (>= evaluation-score u1) (<= evaluation-score u5)) RESPONSE-INVALID-FREQUENCY-TITLE)

        (if (is-some written-review)
            (asserts! (and 
                        (> (len (default-to "" written-review)) u0) 
                        (< (len (default-to "" written-review)) u257)
                      ) 
                    RESPONSE-INVALID-FREQUENCY-TITLE)
            true
        )

        (if (is-some existing-evaluation)
            (map-set frequency-evaluations
                {frequency-identifier: frequency-identifier, evaluating-user: tx-sender}
                {
                    evaluation-score: evaluation-score,
                    written-review: written-review,
                    last-evaluation-timestamp: block-height,
                    first-evaluation-timestamp: (get first-evaluation-timestamp (unwrap! existing-evaluation RESPONSE-FREQUENCY-MISSING))
                }
            )
            (map-insert frequency-evaluations
                {frequency-identifier: frequency-identifier, evaluating-user: tx-sender}
                {
                    evaluation-score: evaluation-score,
                    written-review: written-review,
                    last-evaluation-timestamp: block-height,
                    first-evaluation-timestamp: block-height
                }
            )
        )

        (match (map-get? frequency-evaluation-summary {frequency-identifier: frequency-identifier})
            existing-summary (map-set frequency-evaluation-summary
                {frequency-identifier: frequency-identifier}
                (merge existing-summary {
                    total-evaluations: (if (is-some existing-evaluation) 
                                      (get total-evaluations existing-summary) 
                                      (+ (get total-evaluations existing-summary) u1)),
                    most-recent-evaluation: block-height
                })
            )
            (map-insert frequency-evaluation-summary
                {frequency-identifier: frequency-identifier}
                {
                    total-evaluations: u1,
                    most-recent-evaluation: block-height
                }
            )
        )

        (ok true)
    )
)

;; Thematic compilation creation with collaborative features
(define-public (create-thematic-compilation
        (compilation-title (string-ascii 64))
        (compilation-narrative (string-ascii 256))
        (thematic-focus (string-ascii 32))
        (initial-frequency-list (list 20 uint))
        (accepts-community-additions bool)
    )
    (let
        ((new-compilation-id (+ (var-get master-collection-index) u1))
         (validated-frequencies (filter frequency-exists-in-vault initial-frequency-list)))

        (asserts! (and (> (len compilation-title) u0) (< (len compilation-title) u65)) RESPONSE-INVALID-FREQUENCY-TITLE)
        (asserts! (and (> (len compilation-narrative) u0) (< (len compilation-narrative) u257)) RESPONSE-INVALID-FREQUENCY-TITLE)
        (asserts! (and (> (len thematic-focus) u0) (< (len thematic-focus) u33)) RESPONSE-INVALID-FREQUENCY-TITLE)

        (map-insert compilation-collaborators
            {compilation-id: new-compilation-id, collaborator: tx-sender}
            {
                is-active-collaborator: true,
                collaboration-started: block-height,
                has-curator-privileges: true
            }
        )

        (map process-compilation-addition (map package-frequency-for-processing validated-frequencies))

        (var-set master-collection-index new-compilation-id)

        (ok new-compilation-id)
    )
)

