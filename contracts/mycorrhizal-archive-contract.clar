;; Mycorrhizal Archive Chain System
;; Decentralized specimen authentication platform for scientific research institutions
;; Implements cryptographic verification of botanical collections with distributed access management
;; Supports collaborative research frameworks through granular permission controls and immutable provenance tracking

;; Global system configuration constants
(define-constant SYSTEM_ADMIN tx-sender)
(define-constant ERROR_INVALID_SPECIMEN_DATA (err u800))
(define-constant ERROR_SPECIMEN_NOT_FOUND (err u801))
(define-constant ERROR_ACCESS_DENIED (err u802))
(define-constant ERROR_DUPLICATE_RECORD (err u803))
(define-constant ERROR_INVALID_NOMENCLATURE (err u804))
(define-constant ERROR_MORPHOLOGICAL_BOUNDS (err u805))
(define-constant ERROR_COLLABORATION_DENIED (err u806))

;; Sequential identifier tracking mechanism
(define-data-var specimen-counter uint u0)

;; Primary specimen repository data structure
(define-map mycorrhizal-archive-registry
  { specimen-id: uint }
  {
    scientific-designation: (string-ascii 80),
    repository-guardian: principal,
    dimensional-metric: uint,
    registration-epoch: uint,
    research-notation: (string-ascii 256),
    genetic-identifiers: (list 8 (string-ascii 40))
  }
)

;; Research collaboration access control matrix
(define-map archive-access-permissions
  { specimen-id: uint, researcher: principal }
  { query-privilege: bool }
)

;; Verification function for genetic marker validity
(define-private (validate-genetic-marker (marker (string-ascii 40)))
  (and 
    (> (len marker) u0)
    (< (len marker) u41)
  )
)

;; Comprehensive genetic marker array validation
(define-private (verify-genetic-markers-array (markers (list 8 (string-ascii 40))))
  (and
    (> (len markers) u0)
    (<= (len markers) u8)
    (is-eq (len (filter validate-genetic-marker markers)) (len markers))
  )
)

;; Repository existence verification utility
(define-private (specimen-exists-in-archive (specimen-id uint))
  (is-some (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }))
)

;; Guardian authentication verification
(define-private (verify-repository-guardian (specimen-id uint) (guardian principal))
  (match (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id })
    archive-record (is-eq (get repository-guardian archive-record) guardian)
    false
  )
)

;; Dimensional metric extraction utility
(define-private (retrieve-dimensional-measurement (specimen-id uint))
  (default-to u0 
    (get dimensional-metric 
      (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id })
    )
  )
)

;; Core specimen registration function with comprehensive validation
(define-public (register-botanical-specimen (designation (string-ascii 80)) (dimensions uint) (notation (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (new-specimen-id (+ (var-get specimen-counter) u1))
    )
    ;; Scientific designation parameter validation
    (asserts! (> (len designation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len designation) u81) ERROR_INVALID_NOMENCLATURE)

    ;; Dimensional measurement boundary verification
    (asserts! (> dimensions u0) ERROR_MORPHOLOGICAL_BOUNDS)
    (asserts! (< dimensions u2000000000) ERROR_MORPHOLOGICAL_BOUNDS)

    ;; Research notation content validation
    (asserts! (> (len notation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len notation) u257) ERROR_INVALID_NOMENCLATURE)

    ;; Genetic marker array comprehensive validation
    (asserts! (verify-genetic-markers-array markers) ERROR_INVALID_NOMENCLATURE)

    ;; Archive registry permanent insertion
    (map-insert mycorrhizal-archive-registry
      { specimen-id: new-specimen-id }
      {
        scientific-designation: designation,
        repository-guardian: tx-sender,
        dimensional-metric: dimensions,
        registration-epoch: block-height,
        research-notation: notation,
        genetic-identifiers: markers
      }
    )

    ;; Initial access permission establishment
    (map-insert archive-access-permissions
      { specimen-id: new-specimen-id, researcher: tx-sender }
      { query-privilege: true }
    )

    ;; Counter increment for sequential tracking
    (var-set specimen-counter new-specimen-id)
    (ok new-specimen-id)
  )
)

;; Alternative specimen cataloging implementation with equivalent functionality
(define-public (catalog-research-specimen (designation (string-ascii 80)) (dimensions uint) (notation (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (catalog-identifier (+ (var-get specimen-counter) u1))
    )
    ;; Nomenclatural standards validation
    (asserts! (> (len designation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len designation) u81) ERROR_INVALID_NOMENCLATURE)

    ;; Morphological dimension constraints
    (asserts! (> dimensions u0) ERROR_MORPHOLOGICAL_BOUNDS)
    (asserts! (< dimensions u2000000000) ERROR_MORPHOLOGICAL_BOUNDS)

    ;; Annotation content verification
    (asserts! (> (len notation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len notation) u257) ERROR_INVALID_NOMENCLATURE)

    ;; Molecular marker validation protocol
    (asserts! (verify-genetic-markers-array markers) ERROR_INVALID_NOMENCLATURE)

    ;; Permanent catalog entry creation
    (map-insert mycorrhizal-archive-registry
      { specimen-id: catalog-identifier }
      {
        scientific-designation: designation,
        repository-guardian: tx-sender,
        dimensional-metric: dimensions,
        registration-epoch: block-height,
        research-notation: notation,
        genetic-identifiers: markers
      }
    )

    ;; Guardian privilege initialization
    (map-insert archive-access-permissions
      { specimen-id: catalog-identifier, researcher: tx-sender }
      { query-privilege: true }
    )

    ;; Sequential identifier advancement
    (var-set specimen-counter catalog-identifier)
    (ok catalog-identifier)
  )
)

;; Specimen record modification with guardian authorization
(define-public (modify-archive-record (specimen-id uint) (updated-designation (string-ascii 80)) (updated-dimensions uint) (updated-notation (string-ascii 256)) (updated-markers (list 8 (string-ascii 40))))
  (let
    (
      (current-record (unwrap! (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Archive existence and guardian authorization verification
    (asserts! (specimen-exists-in-archive specimen-id) ERROR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get repository-guardian current-record) tx-sender) ERROR_COLLABORATION_DENIED)

    ;; Updated parameter validation sequence
    (asserts! (> (len updated-designation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len updated-designation) u81) ERROR_INVALID_NOMENCLATURE)
    (asserts! (> updated-dimensions u0) ERROR_MORPHOLOGICAL_BOUNDS)
    (asserts! (< updated-dimensions u2000000000) ERROR_MORPHOLOGICAL_BOUNDS)
    (asserts! (> (len updated-notation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len updated-notation) u257) ERROR_INVALID_NOMENCLATURE)
    (asserts! (verify-genetic-markers-array updated-markers) ERROR_INVALID_NOMENCLATURE)

    ;; Archive record update operation
    (map-set mycorrhizal-archive-registry
      { specimen-id: specimen-id }
      (merge current-record { 
        scientific-designation: updated-designation, 
        dimensional-metric: updated-dimensions, 
        research-notation: updated-notation, 
        genetic-identifiers: updated-markers 
      })
    )
    (ok true)
  )
)

;; Archive record permanent removal function
(define-public (remove-specimen-record (specimen-id uint))
  (let
    (
      (archive-record (unwrap! (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Existence verification and guardian authorization
    (asserts! (specimen-exists-in-archive specimen-id) ERROR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get repository-guardian archive-record) tx-sender) ERROR_COLLABORATION_DENIED)

    ;; Permanent archive record deletion
    (map-delete mycorrhizal-archive-registry { specimen-id: specimen-id })
    (ok true)
  )
)

;; Comprehensive specimen visualization data assembly
(define-public (generate-specimen-visualization (specimen-id uint))
  (let
    (
      (archive-record (unwrap! (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Complete visualization data package construction
    (ok {
      interface-section: "Mycorrhizal Archive Visualization",
      scientific-designation: (get scientific-designation archive-record),
      repository-guardian: (get repository-guardian archive-record),
      research-notation: (get research-notation archive-record),
      genetic-identifiers: (get genetic-identifiers archive-record)
    })
  )
)

;; Optimized basic specimen data retrieval
(define-public (fetch-specimen-essentials (specimen-id uint))
  (let
    (
      (archive-record (unwrap! (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Essential data extraction with minimal computational overhead
    (ok {
      scientific-designation: (get scientific-designation archive-record),
      repository-guardian: (get repository-guardian archive-record),
      dimensional-metric: (get dimensional-metric archive-record)
    })
  )
)

;; High-efficiency minimal specimen query
(define-public (retrieve-specimen-minimal (specimen-id uint))
  (let
    (
      (archive-record (unwrap! (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Citation-ready minimal information extraction
    (ok {
      scientific-designation: (get scientific-designation archive-record),
      repository-guardian: (get repository-guardian archive-record)
    })
  )
)

;; Complete specimen data visualization generator
(define-public (assemble-complete-visualization (specimen-id uint))
  (let
    (
      (archive-record (unwrap! (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    ;; Comprehensive visualization dataset assembly
    (ok {
      designation: (get scientific-designation archive-record),
      guardian: (get repository-guardian archive-record),
      dimensions: (get dimensional-metric archive-record),
      notation: (get research-notation archive-record),
      markers: (get genetic-identifiers archive-record)
    })
  )
)

;; Research notation isolated extraction
(define-public (isolate-research-notation (specimen-id uint))
  (let
    (
      (archive-record (unwrap! (map-get? mycorrhizal-archive-registry { specimen-id: specimen-id }) ERROR_SPECIMEN_NOT_FOUND))
    )
    (ok (get research-notation archive-record))
  )
)

;; Pre-registration parameter validation utility
(define-public (verify-registration-parameters (designation (string-ascii 80)) (dimensions uint) (notation (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (begin
    ;; Systematic nomenclatural validation
    (asserts! (> (len designation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len designation) u81) ERROR_INVALID_NOMENCLATURE)

    ;; Dimensional measurement range verification
    (asserts! (> dimensions u0) ERROR_MORPHOLOGICAL_BOUNDS)
    (asserts! (< dimensions u2000000000) ERROR_MORPHOLOGICAL_BOUNDS)

    ;; Research annotation standards compliance
    (asserts! (> (len notation) u0) ERROR_INVALID_NOMENCLATURE)
    (asserts! (< (len notation) u257) ERROR_INVALID_NOMENCLATURE)

    ;; Molecular marker array validation
    (asserts! (verify-genetic-markers-array markers) ERROR_INVALID_NOMENCLATURE)
    (ok true)
  )
)

