;; Sustainability Reporter
;; Manages ESG data collection, impact metrics, sustainability reporting,
;; goal tracking, and compliance disclosure for corporate sustainability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-not-reporter (err u105))
(define-constant err-invalid-period (err u106))
(define-constant err-goal-exists (err u107))

;; Data Variables
(define-data-var environmental-nonce uint u0)
(define-data-var social-nonce uint u0)
(define-data-var governance-nonce uint u0)
(define-data-var goal-nonce uint u0)
(define-data-var report-nonce uint u0)

;; Data Maps

;; Environmental Data
(define-map environmental-metrics
  { metric-id: uint }
  {
    organization: principal,
    reporting-period: (string-ascii 20),
    ghg-emissions-scope1: uint,
    ghg-emissions-scope2: uint,
    ghg-emissions-scope3: uint,
    energy-consumption: uint,
    renewable-energy-pct: uint,
    water-consumption: uint,
    waste-generated: uint,
    waste-diverted: uint,
    reporter: principal,
    reported-at: uint
  }
)

;; Social Impact Metrics
(define-map social-metrics
  { metric-id: uint }
  {
    organization: principal,
    reporting-period: (string-ascii 20),
    employee-count: uint,
    employee-turnover-rate: uint,
    gender-diversity-pct: uint,
    ethnic-diversity-pct: uint,
    safety-incident-rate: uint,
    training-hours: uint,
    community-investment: uint,
    reporter: principal,
    reported-at: uint
  }
)

;; Governance Data
(define-map governance-metrics
  { metric-id: uint }
  {
    organization: principal,
    reporting-period: (string-ascii 20),
    board-size: uint,
    board-independence-pct: uint,
    board-diversity-pct: uint,
    ethics-violations: uint,
    compliance-training-pct: uint,
    stakeholder-engagements: uint,
    policy-reviews: uint,
    reporter: principal,
    reported-at: uint
  }
)

;; Sustainability Goals
(define-map sustainability-goals
  { goal-id: uint }
  {
    organization: principal,
    goal-category: (string-ascii 50),
    goal-description: (string-ascii 200),
    target-value: uint,
    current-value: uint,
    target-date: uint,
    status: (string-ascii 20),
    created-by: principal,
    created-at: uint,
    updated-at: uint
  }
)

;; Disclosure Reports
(define-map disclosure-reports
  { report-id: uint }
  {
    organization: principal,
    reporting-period: (string-ascii 20),
    environmental-id: (optional uint),
    social-id: (optional uint),
    governance-id: (optional uint),
    report-framework: (string-ascii 50),
    verification-status: bool,
    published: bool,
    reporter: principal,
    reported-at: uint
  }
)

;; Reporter Authorization
(define-map authorized-reporters
  { reporter: principal, organization: principal }
  { authorized: bool, role: (string-ascii 50), authorized-at: uint }
)

;; Organization Registry
(define-map organizations
  { organization: principal }
  {
    name: (string-ascii 100),
    industry: (string-ascii 50),
    is-active: bool,
    registered-at: uint
  }
)

;; Public Functions

;; Register an organization
(define-public (register-organization
  (name (string-ascii 100))
  (industry (string-ascii 50)))
  (begin
    (asserts! (is-none (map-get? organizations { organization: tx-sender })) err-already-exists)
    (map-set organizations
      { organization: tx-sender }
      {
        name: name,
        industry: industry,
        is-active: true,
        registered-at: block-height
      }
    )
    (ok true)
  )
)

;; Authorize a reporter for an organization
(define-public (authorize-reporter
  (reporter principal)
  (role (string-ascii 50)))
  (let
    ((org (unwrap! (map-get? organizations { organization: tx-sender }) err-not-found)))
    (map-set authorized-reporters
      { reporter: reporter, organization: tx-sender }
      { authorized: true, role: role, authorized-at: block-height }
    )
    (ok true)
  )
)

;; Submit environmental data
(define-public (submit-environmental-data
  (organization principal)
  (reporting-period (string-ascii 20))
  (ghg-scope1 uint)
  (ghg-scope2 uint)
  (ghg-scope3 uint)
  (energy-consumption uint)
  (renewable-pct uint)
  (water-consumption uint)
  (waste-generated uint)
  (waste-diverted uint))
  (let
    ((metric-id (+ (var-get environmental-nonce) u1)))
    (asserts! (is-authorized-reporter tx-sender organization) err-not-reporter)
    (asserts! (<= renewable-pct u100) err-invalid-data)
    (map-set environmental-metrics
      { metric-id: metric-id }
      {
        organization: organization,
        reporting-period: reporting-period,
        ghg-emissions-scope1: ghg-scope1,
        ghg-emissions-scope2: ghg-scope2,
        ghg-emissions-scope3: ghg-scope3,
        energy-consumption: energy-consumption,
        renewable-energy-pct: renewable-pct,
        water-consumption: water-consumption,
        waste-generated: waste-generated,
        waste-diverted: waste-diverted,
        reporter: tx-sender,
        reported-at: block-height
      }
    )
    (var-set environmental-nonce metric-id)
    (ok metric-id)
  )
)

;; Submit social impact data
(define-public (submit-social-data
  (organization principal)
  (reporting-period (string-ascii 20))
  (employee-count uint)
  (turnover-rate uint)
  (gender-diversity uint)
  (ethnic-diversity uint)
  (safety-incidents uint)
  (training-hours uint)
  (community-investment uint))
  (let
    ((metric-id (+ (var-get social-nonce) u1)))
    (asserts! (is-authorized-reporter tx-sender organization) err-not-reporter)
    (asserts! (and (<= gender-diversity u100) (<= ethnic-diversity u100)) err-invalid-data)
    (map-set social-metrics
      { metric-id: metric-id }
      {
        organization: organization,
        reporting-period: reporting-period,
        employee-count: employee-count,
        employee-turnover-rate: turnover-rate,
        gender-diversity-pct: gender-diversity,
        ethnic-diversity-pct: ethnic-diversity,
        safety-incident-rate: safety-incidents,
        training-hours: training-hours,
        community-investment: community-investment,
        reporter: tx-sender,
        reported-at: block-height
      }
    )
    (var-set social-nonce metric-id)
    (ok metric-id)
  )
)

;; Submit governance data
(define-public (submit-governance-data
  (organization principal)
  (reporting-period (string-ascii 20))
  (board-size uint)
  (independence-pct uint)
  (diversity-pct uint)
  (ethics-violations uint)
  (compliance-training uint)
  (stakeholder-engagements uint)
  (policy-reviews uint))
  (let
    ((metric-id (+ (var-get governance-nonce) u1)))
    (asserts! (is-authorized-reporter tx-sender organization) err-not-reporter)
    (asserts! (and (<= independence-pct u100) (<= diversity-pct u100) (<= compliance-training u100)) err-invalid-data)
    (map-set governance-metrics
      { metric-id: metric-id }
      {
        organization: organization,
        reporting-period: reporting-period,
        board-size: board-size,
        board-independence-pct: independence-pct,
        board-diversity-pct: diversity-pct,
        ethics-violations: ethics-violations,
        compliance-training-pct: compliance-training,
        stakeholder-engagements: stakeholder-engagements,
        policy-reviews: policy-reviews,
        reporter: tx-sender,
        reported-at: block-height
      }
    )
    (var-set governance-nonce metric-id)
    (ok metric-id)
  )
)

;; Create a sustainability goal
(define-public (create-goal
  (organization principal)
  (category (string-ascii 50))
  (description (string-ascii 200))
  (target-value uint)
  (target-date uint))
  (let
    ((goal-id (+ (var-get goal-nonce) u1)))
    (asserts! (is-authorized-reporter tx-sender organization) err-not-reporter)
    (asserts! (> target-date block-height) err-invalid-data)
    (map-set sustainability-goals
      { goal-id: goal-id }
      {
        organization: organization,
        goal-category: category,
        goal-description: description,
        target-value: target-value,
        current-value: u0,
        target-date: target-date,
        status: "active",
        created-by: tx-sender,
        created-at: block-height,
        updated-at: block-height
      }
    )
    (var-set goal-nonce goal-id)
    (ok goal-id)
  )
)

;; Update goal progress
(define-public (update-goal-progress
  (goal-id uint)
  (current-value uint)
  (status (string-ascii 20)))
  (let
    ((goal (unwrap! (map-get? sustainability-goals { goal-id: goal-id }) err-not-found)))
    (asserts! (is-authorized-reporter tx-sender (get organization goal)) err-not-reporter)
    (map-set sustainability-goals
      { goal-id: goal-id }
      (merge goal {
        current-value: current-value,
        status: status,
        updated-at: block-height
      })
    )
    (ok true)
  )
)

;; Generate disclosure report
(define-public (generate-report
  (organization principal)
  (reporting-period (string-ascii 20))
  (env-id (optional uint))
  (social-id (optional uint))
  (gov-id (optional uint))
  (framework (string-ascii 50)))
  (let
    ((report-id (+ (var-get report-nonce) u1)))
    (asserts! (is-authorized-reporter tx-sender organization) err-not-reporter)
    (map-set disclosure-reports
      { report-id: report-id }
      {
        organization: organization,
        reporting-period: reporting-period,
        environmental-id: env-id,
        social-id: social-id,
        governance-id: gov-id,
        report-framework: framework,
        verification-status: false,
        published: false,
        reporter: tx-sender,
        reported-at: block-height
      }
    )
    (var-set report-nonce report-id)
    (ok report-id)
  )
)

;; Publish disclosure report
(define-public (publish-report (report-id uint))
  (let
    ((report (unwrap! (map-get? disclosure-reports { report-id: report-id }) err-not-found)))
    (asserts! (is-authorized-reporter tx-sender (get organization report)) err-not-reporter)
    (map-set disclosure-reports
      { report-id: report-id }
      (merge report { published: true })
    )
    (ok true)
  )
)

;; Verify report (contract owner only)
(define-public (verify-report (report-id uint))
  (let
    ((report (unwrap! (map-get? disclosure-reports { report-id: report-id }) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set disclosure-reports
      { report-id: report-id }
      (merge report { verification-status: true })
    )
    (ok true)
  )
)

;; Update organization status
(define-public (update-organization-status (is-active bool))
  (let
    ((org (unwrap! (map-get? organizations { organization: tx-sender }) err-not-found)))
    (map-set organizations
      { organization: tx-sender }
      (merge org { is-active: is-active })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Check if user is authorized reporter for organization
(define-read-only (is-authorized-reporter (reporter principal) (organization principal))
  (default-to false (get authorized (map-get? authorized-reporters { reporter: reporter, organization: organization })))
)

;; Get organization details
(define-read-only (get-organization (organization principal))
  (map-get? organizations { organization: organization })
)

;; Get environmental metrics
(define-read-only (get-environmental-data (metric-id uint))
  (map-get? environmental-metrics { metric-id: metric-id })
)

;; Get social metrics
(define-read-only (get-social-data (metric-id uint))
  (map-get? social-metrics { metric-id: metric-id })
)

;; Get governance metrics
(define-read-only (get-governance-data (metric-id uint))
  (map-get? governance-metrics { metric-id: metric-id })
)

;; Get sustainability goal
(define-read-only (get-goal (goal-id uint))
  (map-get? sustainability-goals { goal-id: goal-id })
)

;; Get disclosure report
(define-read-only (get-report (report-id uint))
  (map-get? disclosure-reports { report-id: report-id })
)

;; Calculate total emissions
(define-read-only (calculate-total-emissions (metric-id uint))
  (match (map-get? environmental-metrics { metric-id: metric-id })
    metrics (ok (+ (+ (get ghg-emissions-scope1 metrics) (get ghg-emissions-scope2 metrics)) (get ghg-emissions-scope3 metrics)))
    err-not-found
  )
)

;; Calculate waste diversion rate
(define-read-only (calculate-waste-diversion-rate (metric-id uint))
  (match (map-get? environmental-metrics { metric-id: metric-id })
    metrics
      (if (> (get waste-generated metrics) u0)
        (ok (/ (* (get waste-diverted metrics) u100) (get waste-generated metrics)))
        (ok u0)
      )
    err-not-found
  )
)

;; Get goal progress percentage
(define-read-only (get-goal-progress-pct (goal-id uint))
  (match (map-get? sustainability-goals { goal-id: goal-id })
    goal
      (if (> (get target-value goal) u0)
        (ok (/ (* (get current-value goal) u100) (get target-value goal)))
        (ok u0)
      )
    err-not-found
  )
)

;; Get current nonces
(define-read-only (get-nonces)
  (ok {
    environmental-nonce: (var-get environmental-nonce),
    social-nonce: (var-get social-nonce),
    governance-nonce: (var-get governance-nonce),
    goal-nonce: (var-get goal-nonce),
    report-nonce: (var-get report-nonce)
  })
)

