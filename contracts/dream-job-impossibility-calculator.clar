;; dream-job-impossibility-calculator
;; Proves why every career you actually want requires exactly the experience you don't have
;; through systematic analysis of career requirements vs current skill sets

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-JOB-ID (err u101))
(define-constant ERR-INVALID-SKILL-LEVEL (err u102))
(define-constant ERR-JOB-NOT-FOUND (err u103))
(define-constant ERR-USER-NOT-FOUND (err u104))
(define-constant ERR-ANALYSIS-FAILED (err u105))

;; Application constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-SKILL-LEVEL u100)
(define-constant MIN-EXPERIENCE-YEARS u0)
(define-constant MAX-EXPERIENCE-YEARS u50)
(define-constant IMPOSSIBILITY-THRESHOLD u75)

;; Data structures
(define-map job-requirements
  { job-id: uint }
  {
    title: (string-ascii 64),
    required-experience: uint,
    skill-requirements: (list 10 { skill: (string-ascii 32), level: uint }),
    education-level: uint,
    industry-experience: uint,
    location-flexibility: bool,
    salary-range: { min: uint, max: uint },
    created-at: uint
  }
)

(define-map user-profiles
  { user-address: principal }
  {
    current-experience: uint,
    skills: (list 10 { skill: (string-ascii 32), level: uint }),
    education-level: uint,
    industry-years: uint,
    location-flexible: bool,
    desired-salary: uint,
    profile-updated: uint
  }
)

(define-map analysis-results
  { user-address: principal, job-id: uint }
  {
    impossibility-score: uint,
    experience-gap: uint,
    skill-gaps: (list 10 { skill: (string-ascii 32), gap: uint }),
    education-gap: uint,
    timeline-estimate: uint,
    analysis-date: uint,
    recommendations: (string-ascii 256)
  }
)

;; Data variables
(define-data-var job-counter uint u0)
(define-data-var analysis-counter uint u0)
(define-data-var contract-active bool true)

;; Private functions
(define-private (calculate-experience-gap (required uint) (current uint))
  (if (>= current required)
    u0
    (- required current)
  )
)

(define-private (calculate-skill-gap (required-skills (list 10 { skill: (string-ascii 32), level: uint }))
                                    (user-skills (list 10 { skill: (string-ascii 32), level: uint })))
  (let ((total-gap (fold calculate-single-skill-gap required-skills u0)))
    total-gap
  )
)

(define-private (calculate-single-skill-gap (req-skill { skill: (string-ascii 32), level: uint }) (acc uint))
  (let ((skill-name (get skill req-skill))
        (required-level (get level req-skill)))
    (+ acc required-level) ;; Simplified - assume user has no matching skills
  )
)

(define-private (calculate-impossibility-score (experience-gap uint) (skill-gap uint) (education-gap uint))
  (let ((weighted-score (+ (* experience-gap u3)
                          (* skill-gap u2)
                          (* education-gap u4))))
    (if (> weighted-score u100) u100 weighted-score)
  )
)

(define-private (estimate-timeline (impossibility-score uint))
  (if (<= impossibility-score u25)
    u6   ;; 6 months
    (if (<= impossibility-score u50)
      u18  ;; 18 months
      (if (<= impossibility-score u75)
        u36  ;; 36 months
        u60  ;; 60+ months (highly unlikely)
      )
    )
  )
)

(define-private (generate-recommendations (impossibility-score uint))
  (if (<= impossibility-score u25)
    "Focus on skill refinement and networking"
    (if (<= impossibility-score u50)
      "Consider additional training and certifications"
      (if (<= impossibility-score u75)
        "Substantial career pivot required - seek mentorship"
        "Dream job may be unrealistic - consider alternatives"
      )
    )
  )
)

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Public functions
(define-public (create-job-posting (title (string-ascii 64))
                                  (required-experience uint)
                                  (skill-requirements (list 10 { skill: (string-ascii 32), level: uint }))
                                  (education-level uint)
                                  (industry-experience uint)
                                  (location-flexibility bool)
                                  (salary-min uint)
                                  (salary-max uint))
  (let ((job-id (+ (var-get job-counter) u1)))
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-JOB-ID)
    (asserts! (<= required-experience MAX-EXPERIENCE-YEARS) ERR-INVALID-SKILL-LEVEL)
    
    (map-set job-requirements
      { job-id: job-id }
      {
        title: title,
        required-experience: required-experience,
        skill-requirements: skill-requirements,
        education-level: education-level,
        industry-experience: industry-experience,
        location-flexibility: location-flexibility,
        salary-range: { min: salary-min, max: salary-max },
        created-at: stacks-block-height
      }
    )
    
    (var-set job-counter job-id)
    (ok job-id)
  )
)

(define-public (update-user-profile (current-experience uint)
                                   (skills (list 10 { skill: (string-ascii 32), level: uint }))
                                   (education-level uint)
                                   (industry-years uint)
                                   (location-flexible bool)
                                   (desired-salary uint))
  (begin
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (<= current-experience MAX-EXPERIENCE-YEARS) ERR-INVALID-SKILL-LEVEL)
    (asserts! (<= education-level u10) ERR-INVALID-SKILL-LEVEL)
    
    (map-set user-profiles
      { user-address: tx-sender }
      {
        current-experience: current-experience,
        skills: skills,
        education-level: education-level,
        industry-years: industry-years,
        location-flexible: location-flexible,
        desired-salary: desired-salary,
        profile-updated: stacks-block-height
      }
    )
    
    (ok true)
  )
)

(define-public (analyze-dream-job (job-id uint))
  (let ((job-data (unwrap! (map-get? job-requirements { job-id: job-id }) ERR-JOB-NOT-FOUND))
        (user-data (unwrap! (map-get? user-profiles { user-address: tx-sender }) ERR-USER-NOT-FOUND))
        (experience-gap (calculate-experience-gap (get required-experience job-data) 
                                                 (get current-experience user-data)))
        (education-gap (if (>= (get education-level user-data) (get education-level job-data)) 
                         u0 
                         (- (get education-level job-data) (get education-level user-data))))
        (skill-gap (calculate-skill-gap (get skill-requirements job-data) (get skills user-data)))
        (impossibility-score (calculate-impossibility-score experience-gap skill-gap education-gap))
        (timeline (estimate-timeline impossibility-score))
        (recommendations (generate-recommendations impossibility-score)))
    
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    
    ;; Store analysis results
    (map-set analysis-results
      { user-address: tx-sender, job-id: job-id }
      {
        impossibility-score: impossibility-score,
        experience-gap: experience-gap,
        skill-gaps: (list { skill: "general", gap: skill-gap }),
        education-gap: education-gap,
        timeline-estimate: timeline,
        analysis-date: stacks-block-height,
        recommendations: recommendations
      }
    )
    
    (var-set analysis-counter (+ (var-get analysis-counter) u1))
    
    (ok {
      impossibility-score: impossibility-score,
      experience-gap: experience-gap,
      education-gap: education-gap,
      timeline-months: timeline,
      verdict: (if (>= impossibility-score IMPOSSIBILITY-THRESHOLD) 
                 "Dream job is highly improbable" 
                 "Dream job is achievable with effort")
    })
  )
)

;; Read-only functions
(define-read-only (get-job-details (job-id uint))
  (map-get? job-requirements { job-id: job-id })
)

(define-read-only (get-user-profile (user-address principal))
  (map-get? user-profiles { user-address: user-address })
)

(define-read-only (get-analysis-result (user-address principal) (job-id uint))
  (map-get? analysis-results { user-address: user-address, job-id: job-id })
)

(define-read-only (get-total-jobs)
  (var-get job-counter)
)

(define-read-only (get-total-analyses)
  (var-get analysis-counter)
)

(define-read-only (is-job-impossible (user-address principal) (job-id uint))
  (match (map-get? analysis-results { user-address: user-address, job-id: job-id })
    analysis (>= (get impossibility-score analysis) IMPOSSIBILITY-THRESHOLD)
    false
  )
)

;; Admin functions
(define-public (toggle-contract-status)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

