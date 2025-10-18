;; industry-disruption-obsolescence-predictor
;; Forecasts how AI will eliminate your profession within the next 18 months
;; through comprehensive industry analysis and disruption pattern recognition

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INDUSTRY-ID (err u201))
(define-constant ERR-INVALID-PARAMETERS (err u202))
(define-constant ERR-INDUSTRY-NOT-FOUND (err u203))
(define-constant ERR-PROFESSION-NOT-FOUND (err u204))
(define-constant ERR-PREDICTION-FAILED (err u205))

;; Application constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-AUTOMATION-SCORE u100)
(define-constant MIN-TIMELINE-MONTHS u3)
(define-constant MAX-TIMELINE-MONTHS u240)
(define-constant HIGH-RISK-THRESHOLD u80)
(define-constant CRITICAL-TIMELINE u18)

;; Industry vulnerability mapping
(define-map industry-data
  { industry-id: uint }
  {
    name: (string-ascii 64),
    automation-potential: uint,
    ai-adoption-rate: uint,
    job-displacement-rate: uint,
    market-stability: uint,
    innovation-pressure: uint,
    regulatory-protection: uint,
    created-at: uint
  }
)

;; Profession-specific analysis
(define-map profession-profiles
  { profession-id: uint, industry-id: uint }
  {
    title: (string-ascii 64),
    automation-risk: uint,
    skill-transferability: uint,
    human-interaction-level: uint,
    creative-requirement: uint,
    decision-complexity: uint,
    physical-presence-needed: bool,
    regulatory-barriers: uint
  }
)

;; User profession tracking
(define-map user-professions
  { user-address: principal }
  {
    current-profession-id: uint,
    current-industry-id: uint,
    years-experience: uint,
    skill-adaptability: uint,
    technology-comfort: uint,
    continuous-learning: bool,
    profile-created: uint
  }
)

;; Disruption predictions
(define-map disruption-forecasts
  { user-address: principal, forecast-id: uint }
  {
    obsolescence-probability: uint,
    timeline-months: uint,
    primary-threat: (string-ascii 128),
    survival-strategies: (list 5 (string-ascii 64)),
    alternative-careers: (list 3 uint),
    forecast-confidence: uint,
    prediction-date: uint
  }
)

;; Data variables
(define-data-var industry-counter uint u0)
(define-data-var profession-counter uint u0)
(define-data-var forecast-counter uint u0)
(define-data-var contract-active bool true)
(define-data-var global-ai-acceleration uint u15) ;; percentage increase per quarter

;; Private functions
(define-private (calculate-automation-risk (profession-data { automation-risk: uint, skill-transferability: uint, 
                                                            human-interaction-level: uint, creative-requirement: uint, 
                                                            decision-complexity: uint, regulatory-barriers: uint }))
  (let ((base-risk (get automation-risk profession-data))
        (transferability-penalty (- u100 (get skill-transferability profession-data)))
        (human-protection (/ (get human-interaction-level profession-data) u4))
        (creativity-protection (/ (get creative-requirement profession-data) u3))
        (complexity-protection (/ (get decision-complexity profession-data) u5))
        (regulatory-protection (/ (get regulatory-barriers profession-data) u2)))
    
    (let ((adjusted-risk (+ base-risk (/ transferability-penalty u5))))
      (let ((final-risk (- adjusted-risk (+ human-protection creativity-protection 
                                           complexity-protection regulatory-protection))))
        (if (> final-risk u100) u100 (if (< final-risk u0) u0 final-risk))
      )
    )
  )
)

(define-private (calculate-industry-vulnerability (industry-info { automation-potential: uint, ai-adoption-rate: uint,
                                                                 job-displacement-rate: uint, market-stability: uint,
                                                                 innovation-pressure: uint, regulatory-protection: uint }))
  (let ((automation-weight (* (get automation-potential industry-info) u3))
        (adoption-weight (* (get ai-adoption-rate industry-info) u4))
        (displacement-weight (* (get job-displacement-rate industry-info) u3))
        (instability-weight (* (- u100 (get market-stability industry-info)) u2))
        (pressure-weight (* (get innovation-pressure industry-info) u2))
        (protection-penalty (* (get regulatory-protection industry-info) u2)))
    
    (let ((total-vulnerability (+ automation-weight adoption-weight displacement-weight 
                                 instability-weight pressure-weight)))
      (let ((adjusted-vulnerability (- (/ total-vulnerability u14) protection-penalty)))
        (if (> adjusted-vulnerability u100) u100 (if (< adjusted-vulnerability u0) u0 adjusted-vulnerability))
      )
    )
  )
)

(define-private (predict-timeline (obsolescence-probability uint) (user-adaptability uint))
  (let ((base-timeline (if (>= obsolescence-probability u90)
                         u6   ;; 6 months for highest risk
                         (if (>= obsolescence-probability u75)
                           u12  ;; 12 months
                           (if (>= obsolescence-probability u60)
                             u24  ;; 24 months
                             (if (>= obsolescence-probability u40)
                               u48  ;; 48 months
                               u96  ;; 96+ months for low risk
                             )
                           )
                         )
                       ))
        (adaptability-factor (/ user-adaptability u10)))
    
    ;; Adjust timeline based on user adaptability
    (let ((adjusted-timeline (+ base-timeline adaptability-factor)))
      (if (> adjusted-timeline MAX-TIMELINE-MONTHS) MAX-TIMELINE-MONTHS adjusted-timeline)
    )
  )
)

(define-private (generate-primary-threat (automation-risk uint) (industry-vulnerability uint))
  (if (and (>= automation-risk u80) (>= industry-vulnerability u70))
    "Full job automation with AI replacement systems"
    (if (>= automation-risk u60)
      "Partial automation reducing workforce demand significantly"
      (if (>= industry-vulnerability u60)
        "Industry-wide disruption affecting all roles"
        "Gradual skill obsolescence due to technological advancement"
      )
    )
  )
)

(define-private (generate-survival-strategies (obsolescence-probability uint))
  (if (>= obsolescence-probability u80)
    (list "Immediate career pivot to AI-resistant field" 
          "Develop human-centric skills" 
          "Start entrepreneurial ventures" 
          "Invest in lifelong learning programs" 
          "Build strong professional networks")
    (if (>= obsolescence-probability u60)
      (list "Upskill in complementary technologies" 
            "Focus on creative problem-solving" 
            "Develop leadership capabilities" 
            "Specialize in human oversight roles" 
            "Consider hybrid career paths")
      (list "Stay current with industry trends" 
            "Enhance technological literacy" 
            "Build cross-functional expertise" 
            "Develop mentoring skills" 
            "Cultivate innovation mindset")
    )
  )
)

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Public functions
(define-public (register-industry (name (string-ascii 64))
                                 (automation-potential uint)
                                 (ai-adoption-rate uint)
                                 (job-displacement-rate uint)
                                 (market-stability uint)
                                 (innovation-pressure uint)
                                 (regulatory-protection uint))
  (let ((industry-id (+ (var-get industry-counter) u1)))
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-PARAMETERS)
    (asserts! (<= automation-potential u100) ERR-INVALID-PARAMETERS)
    (asserts! (<= ai-adoption-rate u100) ERR-INVALID-PARAMETERS)
    
    (map-set industry-data
      { industry-id: industry-id }
      {
        name: name,
        automation-potential: automation-potential,
        ai-adoption-rate: ai-adoption-rate,
        job-displacement-rate: job-displacement-rate,
        market-stability: market-stability,
        innovation-pressure: innovation-pressure,
        regulatory-protection: regulatory-protection,
        created-at: stacks-block-height
      }
    )
    
    (var-set industry-counter industry-id)
    (ok industry-id)
  )
)

(define-public (register-profession (title (string-ascii 64))
                                   (industry-id uint)
                                   (automation-risk uint)
                                   (skill-transferability uint)
                                   (human-interaction-level uint)
                                   (creative-requirement uint)
                                   (decision-complexity uint)
                                   (physical-presence-needed bool)
                                   (regulatory-barriers uint))
  (let ((profession-id (+ (var-get profession-counter) u1)))
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-PARAMETERS)
    (asserts! (is-some (map-get? industry-data { industry-id: industry-id })) ERR-INDUSTRY-NOT-FOUND)
    (asserts! (<= automation-risk u100) ERR-INVALID-PARAMETERS)
    
    (map-set profession-profiles
      { profession-id: profession-id, industry-id: industry-id }
      {
        title: title,
        automation-risk: automation-risk,
        skill-transferability: skill-transferability,
        human-interaction-level: human-interaction-level,
        creative-requirement: creative-requirement,
        decision-complexity: decision-complexity,
        physical-presence-needed: physical-presence-needed,
        regulatory-barriers: regulatory-barriers
      }
    )
    
    (var-set profession-counter profession-id)
    (ok profession-id)
  )
)

(define-public (update-user-profession (profession-id uint)
                                      (industry-id uint)
                                      (years-experience uint)
                                      (skill-adaptability uint)
                                      (technology-comfort uint)
                                      (continuous-learning bool))
  (begin
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? profession-profiles { profession-id: profession-id, industry-id: industry-id })) ERR-PROFESSION-NOT-FOUND)
    (asserts! (<= skill-adaptability u100) ERR-INVALID-PARAMETERS)
    (asserts! (<= technology-comfort u100) ERR-INVALID-PARAMETERS)
    
    (map-set user-professions
      { user-address: tx-sender }
      {
        current-profession-id: profession-id,
        current-industry-id: industry-id,
        years-experience: years-experience,
        skill-adaptability: skill-adaptability,
        technology-comfort: technology-comfort,
        continuous-learning: continuous-learning,
        profile-created: stacks-block-height
      }
    )
    
    (ok true)
  )
)

(define-public (generate-disruption-forecast)
  (let ((user-data (unwrap! (map-get? user-professions { user-address: tx-sender }) ERR-PROFESSION-NOT-FOUND))
        (profession-data (unwrap! (map-get? profession-profiles 
                                    { profession-id: (get current-profession-id user-data), 
                                      industry-id: (get current-industry-id user-data) }) ERR-PROFESSION-NOT-FOUND))
        (industry-info (unwrap! (map-get? industry-data { industry-id: (get current-industry-id user-data) }) ERR-INDUSTRY-NOT-FOUND))
        (automation-risk (calculate-automation-risk {
          automation-risk: (get automation-risk profession-data),
          skill-transferability: (get skill-transferability profession-data),
          human-interaction-level: (get human-interaction-level profession-data),
          creative-requirement: (get creative-requirement profession-data),
          decision-complexity: (get decision-complexity profession-data),
          regulatory-barriers: (get regulatory-barriers profession-data)
        }))
        (industry-vulnerability (calculate-industry-vulnerability {
          automation-potential: (get automation-potential industry-info),
          ai-adoption-rate: (get ai-adoption-rate industry-info),
          job-displacement-rate: (get job-displacement-rate industry-info),
          market-stability: (get market-stability industry-info),
          innovation-pressure: (get innovation-pressure industry-info),
          regulatory-protection: (get regulatory-protection industry-info)
        }))
        (user-adaptability (/ (+ (get skill-adaptability user-data) (get technology-comfort user-data)) u2))
        (obsolescence-probability (/ (+ automation-risk industry-vulnerability) u2))
        (timeline (predict-timeline obsolescence-probability user-adaptability))
        (primary-threat (generate-primary-threat automation-risk industry-vulnerability))
        (survival-strategies (generate-survival-strategies obsolescence-probability))
        (forecast-id (+ (var-get forecast-counter) u1)))
    
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    
    ;; Store forecast results
    (map-set disruption-forecasts
      { user-address: tx-sender, forecast-id: forecast-id }
      {
        obsolescence-probability: obsolescence-probability,
        timeline-months: timeline,
        primary-threat: primary-threat,
        survival-strategies: survival-strategies,
        alternative-careers: (list u1 u2 u3), ;; Simplified alternatives
        forecast-confidence: (if (>= obsolescence-probability u75) u90 u75),
        prediction-date: stacks-block-height
      }
    )
    
    (var-set forecast-counter forecast-id)
    
    (ok {
      obsolescence-probability: obsolescence-probability,
      timeline-months: timeline,
      risk-level: (if (>= obsolescence-probability HIGH-RISK-THRESHOLD) "CRITICAL" "MODERATE"),
      urgent-action-needed: (<= timeline CRITICAL-TIMELINE),
      primary-threat: primary-threat
    })
  )
)

;; Read-only functions
(define-read-only (get-industry-data (industry-id uint))
  (map-get? industry-data { industry-id: industry-id })
)

(define-read-only (get-profession-profile (profession-id uint) (industry-id uint))
  (map-get? profession-profiles { profession-id: profession-id, industry-id: industry-id })
)

(define-read-only (get-user-profession (user-address principal))
  (map-get? user-professions { user-address: user-address })
)

(define-read-only (get-disruption-forecast (user-address principal) (forecast-id uint))
  (map-get? disruption-forecasts { user-address: user-address, forecast-id: forecast-id })
)

(define-read-only (get-total-industries)
  (var-get industry-counter)
)

(define-read-only (get-total-professions)
  (var-get profession-counter)
)

(define-read-only (get-total-forecasts)
  (var-get forecast-counter)
)

(define-read-only (is-profession-at-risk (user-address principal))
  (match (map-get? user-professions { user-address: user-address })
    user-data (
      match (map-get? profession-profiles 
               { profession-id: (get current-profession-id user-data), 
                 industry-id: (get current-industry-id user-data) })
        prof-data (>= (get automation-risk prof-data) HIGH-RISK-THRESHOLD)
        false
    )
    false
  )
)

;; Admin functions
(define-public (update-ai-acceleration (new-rate uint))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-rate u50) ERR-INVALID-PARAMETERS)
    (var-set global-ai-acceleration new-rate)
    (ok new-rate)
  )
)

(define-public (toggle-contract-status)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

