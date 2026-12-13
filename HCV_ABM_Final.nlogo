globals[
  population-size
  day
  week
  year
  daily-sharing-events
  sharing-events
  share-30-day-rate
  days-in-sharing-window
  annual-new-infections
  annual-prevalence
  annual-incidence-rate
  annual-prevalence-rate
  transmission-data
  annual-sharing-acts
  annual-new-infections-outer
  annual-new-infections-inner
  annual-new-infections-core
  annual-new-infections-outer-rate-list
  annual-new-infections-inner-rate-list
  annual-new-infections-core-rate-list
  annual-infected-source-exposures
  annual-susceptible-sharing-acts
  annual-new-infections-list
  annual-prevalence-count-list
  annual-sharing-acts-list
  annual-susceptible-sharing-acts-list
  annual-infected-source-exposures-list
  annual-infected-source-exposures-outer-rate-list
  annual-infected-source-exposures-inner-rate-list
  annual-infected-source-exposures-core-rate-list
  annual-infected-source-exposures-outer
  annual-infected-source-exposures-inner
  annual-infected-source-exposures-core
  partnerships-formed
  initial-partnership-count
  partnerships-dissolved
  mean-secondary-infections-list
  mean-secondary-infections-excluding-recent-list
  infection-episodes
  next-infection-episode-id
  duration-lambda
  duration-min-years
  duration-max-years
  assigned-duration-years-total
  assigned-duration-count
  cumulative-daily-injections
  cumulative-daily-sterile-syringes
  cumulative-agent-days
  annual-partnerships-formed-list
  annual-partnerships-dissolved-list
  annual-susceptible-person-years-list
  annual-susceptible-days
  annual-seeded-source-infections-list
  annual-nonseeded-source-infections-list
  annual-seeded-source-infections
  annual-nonseeded-source-infections
  annual-component-count-list
  annual-largest-component-size-list
  annual-pair-component-count-list


  annual-susceptible-days-outer
  annual-susceptible-days-inner
  annual-susceptible-days-core

  annual-susceptible-person-years-outer-list
  annual-susceptible-person-years-inner-list
  annual-susceptible-person-years-core-list

  annual-new-infections-outer-count-list
  annual-new-infections-inner-count-list
  annual-new-infections-core-count-list

  annual-infected-source-exposures-outer-count-list
  annual-infected-source-exposures-inner-count-list
  annual-infected-source-exposures-core-count-list

  annual-prevalence-outer-list
  annual-prevalence-inner-list
  annual-prevalence-core-list

  annual-group-size-outer-list
  annual-group-size-inner-list
  annual-group-size-core-list
  replicate-id
  run-seed
  ;; Additional non-invasive epidemiological observation counters
  annual-never-infected-days
  annual-primary-infections
  annual-never-infected-person-years-list
  annual-primary-infections-list
  annual-primary-incidence-rate-list
  annual-infectious-days
  annual-infectious-days-list
  annual-source-transmissions
  annual-source-transmissions-list
  annual-transmission-rate-list
  annual-infectious-days-outer
  annual-infectious-days-inner
  annual-infectious-days-core
  annual-source-transmissions-outer
  annual-source-transmissions-inner
  annual-source-transmissions-core
  annual-infectious-person-years-outer-list
  annual-infectious-person-years-inner-list
  annual-infectious-person-years-core-list
  annual-source-transmissions-outer-list
  annual-source-transmissions-inner-list
  annual-source-transmissions-core-list
  annual-transmission-rate-outer-list
  annual-transmission-rate-inner-list
  annual-transmission-rate-core-list
  completed-incident-episode-duration-days-list
  completed-seeded-observation-duration-days-list
  episode-end-reasons
  ;; DIAGNOSTIC: measured after partnership replacement, before sharing.
  diagnostic-monthly-mean-degree-list
  diagnostic-monthly-target-degree-list
  diagnostic-monthly-below-target-list
  diagnostic-monthly-total-degree-deficit-list
  diagnostic-monthly-isolated-list
  diagnostic-monthly-link-count-list
  diagnostic-annual-mean-degree-list
  diagnostic-annual-below-target-list
  diagnostic-annual-sharing-events-list
  diagnostic-annual-receptions-from-infected-list
  diagnostic-annual-receptions-nonsusceptible-recipient-list
  diagnostic-annual-receptions-susceptible-recipient-list
  diagnostic-monthly-degree-sum
  diagnostic-monthly-deficit-sum
  diagnostic-monthly-below-target-sum
  diagnostic-annual-link-accounting-error-list
  diagnostic-annual-initial-link-count-list
  diagnostic-annual-link-count-list
  diagnostic-annual-group-receptions-susceptible-list
  diagnostic-annual-group-receptions-nonsusceptible-list
  diagnostic-annual-group-susceptible-person-years-list
  diagnostic-group-receptions-susceptible
  diagnostic-group-receptions-nonsusceptible
  diagnostic-monthly-samples
  diagnostic-annual-all-infected-receptions
  diagnostic-annual-nonsusceptible-recipient-receptions
  diagnostic-annual-susceptible-recipient-receptions
  diagnostic-annual-group-size-baseline-list
  diagnostic-annual-group-prevalence-baseline-list
  diagnostic-annual-group-prevalence-outer-list
  diagnostic-annual-group-prevalence-inner-list
  diagnostic-annual-group-prevalence-core-list
  diagnostic-cumulative-group-infected-receptions-outer-list
  diagnostic-cumulative-group-infected-receptions-inner-list
  diagnostic-cumulative-group-infected-receptions-core-list
  diagnostic-cumulative-group-infected-receptions-baseline-list

]







breed [sharers sharer]




;; agent variables
sharers-own [
  target-degree
  injection-partners
  injection-per-day
  sterile-syringes-per-day
  syringe-deficit
  shared-last-30-days?
  seeded-infection?
  susceptible?
  acute?
  chronic?
  on-treatment?
  cured?
  infection-age
  treatment-days
  was-infected-this-year?
  ever-infected?
  infection-start-tick
  incident-infection?
  risk-group
  individual-p-share
  current-infection-episode-id
  diagnostic-all-infected-receptions
  diagnostic-nonsusceptible-recipient-receptions
  diagnostic-susceptible-recipient-receptions
  mechanism-receptions-while-infected
]


links-own [
  partner-duration
]







to setup-treatment-sensitivity
  if treatment-scenario = "low" [
    set baseline-treatment 0.025
    set new-treatment-level 0.05
  ]
  if treatment-scenario = "main" [
    set baseline-treatment 0.05
    set new-treatment-level 0.10
  ]
  if treatment-scenario = "high" [
    set baseline-treatment 0.10
    set new-treatment-level 0.15
  ]
  setup
end

to setup
  let selected-replicate replicate-id
  let chosen-lambda duration-lambda
  let chosen-min duration-min-years
  let chosen-max duration-max-years

  clear-all
  set replicate-id selected-replicate
  set run-seed (1000000 + selected-replicate)
  random-seed run-seed
  set duration-lambda chosen-lambda
  set duration-min-years chosen-min
  set duration-max-years chosen-max


  if duration-lambda <= 0 [ set duration-lambda 3 ]
  if duration-min-years <= 0 [ set duration-min-years 2 ]
  if duration-max-years <= 0 [ set duration-max-years 6 ]

  set population-size pop-size
  initialise-global-variables

  reset-ticks
  setup-sharers
  seed-infection
end





;; initialisation
to initialise-global-variables
  set annual-never-infected-days 0
  set annual-primary-infections 0
  set annual-never-infected-person-years-list []
  set annual-primary-infections-list []
  set annual-primary-incidence-rate-list []
  set annual-infectious-days 0
  set annual-infectious-days-list []
  set annual-source-transmissions 0
  set annual-source-transmissions-list []
  set annual-transmission-rate-list []
  set annual-infectious-days-outer 0
  set annual-infectious-days-inner 0
  set annual-infectious-days-core 0
  set annual-source-transmissions-outer 0
  set annual-source-transmissions-inner 0
  set annual-source-transmissions-core 0
  set annual-infectious-person-years-outer-list []
  set annual-infectious-person-years-inner-list []
  set annual-infectious-person-years-core-list []
  set annual-source-transmissions-outer-list []
  set annual-source-transmissions-inner-list []
  set annual-source-transmissions-core-list []
  set annual-transmission-rate-outer-list []
  set annual-transmission-rate-inner-list []
  set annual-transmission-rate-core-list []
  set completed-incident-episode-duration-days-list []
  set completed-seeded-observation-duration-days-list []
  set episode-end-reasons []
  set diagnostic-monthly-mean-degree-list []
  set diagnostic-monthly-target-degree-list []
  set diagnostic-monthly-below-target-list []
  set diagnostic-monthly-total-degree-deficit-list []
  set diagnostic-monthly-isolated-list []
  set diagnostic-monthly-link-count-list []
  set diagnostic-annual-mean-degree-list []
  set diagnostic-annual-below-target-list []
  set diagnostic-annual-sharing-events-list []
  set diagnostic-annual-receptions-from-infected-list []
  set diagnostic-annual-receptions-nonsusceptible-recipient-list []
  set diagnostic-annual-receptions-susceptible-recipient-list []
  set diagnostic-monthly-degree-sum 0
  set diagnostic-monthly-deficit-sum 0
  set diagnostic-monthly-below-target-sum 0
  set diagnostic-annual-link-accounting-error-list []
  set diagnostic-annual-initial-link-count-list []
  set diagnostic-annual-link-count-list []
  set diagnostic-annual-group-receptions-susceptible-list []
  set diagnostic-annual-group-receptions-nonsusceptible-list []
  set diagnostic-annual-group-susceptible-person-years-list []
  set diagnostic-group-receptions-susceptible n-values 4 [0]
  set diagnostic-group-receptions-nonsusceptible n-values 4 [0]
  set diagnostic-monthly-samples 0
  set diagnostic-annual-all-infected-receptions 0
  set diagnostic-annual-nonsusceptible-recipient-receptions 0
  set diagnostic-annual-susceptible-recipient-receptions 0
  set diagnostic-annual-group-size-baseline-list []
  set diagnostic-annual-group-prevalence-baseline-list []
  set diagnostic-annual-group-prevalence-outer-list []
  set diagnostic-annual-group-prevalence-inner-list []
  set diagnostic-annual-group-prevalence-core-list []
  set diagnostic-cumulative-group-infected-receptions-outer-list []
  set diagnostic-cumulative-group-infected-receptions-inner-list []
  set diagnostic-cumulative-group-infected-receptions-core-list []
  set diagnostic-cumulative-group-infected-receptions-baseline-list []

  set annual-susceptible-days 0
  set annual-susceptible-person-years-list []
  set annual-seeded-source-infections-list []
  set annual-nonseeded-source-infections-list []
  set annual-seeded-source-infections 0
  set annual-nonseeded-source-infections 0
  set annual-component-count-list []
  set annual-largest-component-size-list []
  set annual-pair-component-count-list []
  set day 1
  set week 1
  set year 1
  set partnerships-formed 0
  set initial-partnership-count 0
  set partnerships-dissolved 0
  set assigned-duration-years-total 0
  set assigned-duration-count 0
  set cumulative-daily-injections 0
  set cumulative-daily-sterile-syringes 0
  set cumulative-agent-days 0
  set annual-partnerships-formed-list []
  set annual-partnerships-dissolved-list []
  set daily-sharing-events 0
  set sharing-events []
  set share-30-day-rate 0
  set days-in-sharing-window 0
  set annual-new-infections 0
  set annual-incidence-rate []
  set annual-prevalence-rate []
  set transmission-data []
  set annual-new-infections-list []
  set annual-prevalence-count-list []
  set annual-sharing-acts-list []
  set annual-susceptible-sharing-acts-list []
  set annual-infected-source-exposures-list []
  set annual-infected-source-exposures-outer-rate-list []
  set annual-infected-source-exposures-inner-rate-list []
  set annual-infected-source-exposures-core-rate-list []
  set mean-secondary-infections-list []
  set mean-secondary-infections-excluding-recent-list []
  set infection-episodes []
  set next-infection-episode-id 0
  set annual-sharing-acts 0
  set annual-infected-source-exposures 0
  set annual-susceptible-sharing-acts 0
  set annual-prevalence 0
  set annual-new-infections-outer 0
  set annual-new-infections-inner 0
  set annual-new-infections-core 0
  set annual-new-infections-outer-rate-list []
  set annual-new-infections-inner-rate-list []
  set annual-new-infections-core-rate-list []
  set annual-infected-source-exposures-outer 0
  set annual-infected-source-exposures-inner 0
  set annual-infected-source-exposures-core 0
  set annual-susceptible-days-outer 0
  set annual-susceptible-days-inner 0
  set annual-susceptible-days-core 0

  set annual-susceptible-person-years-outer-list []
  set annual-susceptible-person-years-inner-list []
  set annual-susceptible-person-years-core-list []

  set annual-new-infections-outer-count-list []
  set annual-new-infections-inner-count-list []
  set annual-new-infections-core-count-list []

  set annual-infected-source-exposures-outer-count-list []
  set annual-infected-source-exposures-inner-count-list []
  set annual-infected-source-exposures-core-count-list []

  set annual-prevalence-outer-list []
  set annual-prevalence-inner-list []
  set annual-prevalence-core-list []

  set annual-group-size-outer-list []
  set annual-group-size-inner-list []
  set annual-group-size-core-list []
end






;; sharers setup
to setup-sharers
  create-sharers population-size [
    set shape "person"
    setxy random-xcor random-ycor
    set target-degree draw-degree ;; reported
    assign-risk-group
    assign-individual-sharing-probability
    set injection-partners []
    set seeded-infection? false
    set color blue
    set susceptible? true
    set acute? false
    set chronic? false
    set on-treatment? false
    set cured? false

    set infection-age 0
    set treatment-days 0
    set incident-infection? false
    set was-infected-this-year? false
    set shared-last-30-days? false
    set ever-infected? false
    set current-infection-episode-id -1
    set infection-start-tick -1
    set diagnostic-all-infected-receptions 0
    set diagnostic-nonsusceptible-recipient-receptions 0
    set diagnostic-susceptible-recipient-receptions 0
    set mechanism-receptions-while-infected 0

  ]

  create-persistent-partnerships true
  update-injection-partner-lists
  report-network-summary
end






to assign-risk-group
  if model-version = "M1" [
    set risk-group "baseline"
  ]

  if model-version = "M2" [
    ifelse target-degree <= 2 [
      set risk-group "outer"
    ] [
      set risk-group "inner"
    ]
  ]

  if member? model-version ["M3" "M4" "M5"] [
    if target-degree = 1 [
      set risk-group "outer"
    ]

    if target-degree = 2 [
      set risk-group "inner"
    ]

    if target-degree >= 3 [
      set risk-group "core"
    ]
  ]
end


to seed-infection
  ask n-of initial-infected sharers [
    set susceptible? false
    set acute? false
    set chronic? true
    set seeded-infection? true
    set cured? false
    set on-treatment? false
    set incident-infection? false
    set infection-age 0
    set ever-infected? true
    let new-episode-id next-infection-episode-id
    set next-infection-episode-id next-infection-episode-id + 1

    set current-infection-episode-id new-episode-id

    set infection-episodes lput (list new-episode-id who ticks 0 true -1 "active") infection-episodes
    set infection-start-tick ticks
    set color red
  ]
end






;; Network formation procedure

to create-persistent-partnerships [initial-network?]
  ask sharers [
    let keep-searching? true
    while [keep-searching? and count my-links < target-degree] [
      let candidate choose-partner self
      ifelse candidate = nobody [
        set keep-searching? false
      ] [
        create-link-with candidate [
          set partner-duration draw-partner-duration
          set assigned-duration-years-total assigned-duration-years-total + partner-duration / 364
          set assigned-duration-count assigned-duration-count + 1
          ;; Only baseline links receive a random remaining duration.
          if initial-network? and initial-stagger? [
            set partner-duration 1 + random partner-duration
          ]
        ]
        ;; Count only links actually created, once per undirected link.
        ifelse initial-network? [
          set initial-partnership-count initial-partnership-count + 1
        ] [
          set partnerships-formed partnerships-formed + 1
        ]
      ]
    ]
  ]
end


to-report verify-group-reception-annual-error
  let error-total 0
  (foreach diagnostic-annual-group-receptions-susceptible-list
    diagnostic-annual-group-receptions-nonsusceptible-list
    diagnostic-annual-receptions-from-infected-list
    [[sus non total] ->
      set error-total error-total + abs (sum sus + sum non - total)
    ])
  report error-total
end

to-report verify-maximum-link-accounting-error
  if empty? diagnostic-annual-link-accounting-error-list [ report -1 ]
  report max (map [v -> abs v] diagnostic-annual-link-accounting-error-list)
end

to-report verify-partnership-accounting-error
  report count links -
    (initial-partnership-count +
     partnerships-formed -
     partnerships-dissolved)
end



;; degree distribution

to-report draw-degree

  let r random-float 1

  ;; BASELINE
  if degree_scenario = "baseline" [

    if r < 0.50 [ report 1 ]
    if r < 0.80 [ report 2 ]
    if r < 0.95 [ report 3 ]
    if r < 0.98 [ report 4 ]

    report 5
  ]


  ;; swap 2-3
  if degree_scenario = "swap23" [

    if r < 0.50 [ report 1 ]
    if r < 0.65 [ report 2 ]
    if r < 0.95 [ report 3 ]
    if r < 0.98 [ report 4 ]

    report 5
  ]


  ;; swap 3-4
  if degree_scenario = "swap34" [

    if r < 0.50 [ report 1 ]
    if r < 0.65 [ report 2 ]
    if r < 0.68 [ report 3 ]
    if r < 0.98 [ report 4 ]

    report 5
  ]


  ;; swap 2-3 and 3-4
  if degree_scenario = "swap23_34" [

    if r < 0.50 [ report 1 ]
    if r < 0.53 [ report 2 ]
    if r < 0.83 [ report 3 ]
    if r < 0.98 [ report 4 ]

    report 5
  ]


  ;; swap 2-5
  if degree_scenario = "swap25" [

    if r < 0.50 [ report 1 ]
    if r < 0.52 [ report 2 ]
    if r < 0.82 [ report 3 ]
    if r < 0.97 [ report 4 ]

    report 5
  ]

end







to-report choose-partner [focal-agent]
  let eligible other sharers with [
    count my-links < target-degree and
    not link-neighbor? focal-agent
  ]

  if not any? eligible [
    report nobody
  ]

  if model-version = "M1" [
    report one-of eligible
  ]

  if model-version = "M2" [
    report choose-m2-partner focal-agent eligible
  ]
  if member? model-version ["M3" "M4" "M5"] [
    report choose-m3-partner focal-agent eligible
  ]

  report one-of eligible
end


to-report realised-mean-daily-injections
  if cumulative-agent-days = 0 [ report -1 ]
  report cumulative-daily-injections / cumulative-agent-days
end

to-report realised-mean-daily-sterile-syringes
  if cumulative-agent-days = 0 [ report -1 ]
  report cumulative-daily-sterile-syringes / cumulative-agent-days
end

;; Realised mean of original partnership lifetimes assigned since setup (years).
;; This is NOT the mean remaining lifetime of links at the end of the run.
to-report realised-mean-assigned-partnership-duration
  if assigned-duration-count = 0 [ report -1 ]
  report assigned-duration-years-total / assigned-duration-count
end

to-report draw-partner-duration
  let years random-poisson duration-lambda

  if years < duration-min-years [ set years duration-min-years ]
  if years > duration-max-years [ set years duration-max-years ]

  report years * 364
end




to-report choose-m2-partner [focal-agent eligible]
  let focal-group [risk-group] of focal-agent
  let chosen-group ""

  let p-outer-to-outer 0
  let p-inner-to-inner 0

  if homophily-level = "none" [
    report one-of eligible
  ]

  if homophily-level = "low" [
    set p-outer-to-outer 0.55
    set p-inner-to-inner 0.65
  ]

  if homophily-level = "medium" [
    set p-outer-to-outer 0.65
    set p-inner-to-inner 0.75
  ]

  if homophily-level = "high" [
    set p-outer-to-outer 0.75
    set p-inner-to-inner 0.85
  ]
  if focal-group = "outer" [
    ifelse random-float 1 < p-outer-to-outer [
      set chosen-group "outer"
    ] [
      set chosen-group "inner"
    ]
  ]

  if focal-group = "inner" [
    ifelse random-float 1 < p-inner-to-inner [
      set chosen-group "inner"
    ] [
      set chosen-group "outer"
    ]
  ]

  let preferred eligible with [risk-group = chosen-group]

  ifelse any? preferred [
    report one-of preferred
  ] [
    report one-of eligible
  ]
end




to-report choose-m3-partner [focal-agent eligible]
  let focal-group [risk-group] of focal-agent
  let chosen-group ""

  if homophily-level = "none" [
    report one-of eligible
  ]

  let r random-float 1

  if homophily-level = "low" [
    if focal-group = "outer" [
      if r < 0.55 [ set chosen-group "outer" ]
      if r >= 0.55 and r < 0.85 [ set chosen-group "inner" ]
      if r >= 0.85 [ set chosen-group "core" ]
    ]

    if focal-group = "inner" [
      if r < 0.25 [ set chosen-group "outer" ]
      if r >= 0.25 and r < 0.75 [ set chosen-group "inner" ]
      if r >= 0.75 [ set chosen-group "core" ]
    ]

    if focal-group = "core" [
      if r < 0.10 [ set chosen-group "outer" ]
      if r >= 0.10 and r < 0.35 [ set chosen-group "inner" ]
      if r >= 0.35 [ set chosen-group "core" ]
    ]
  ]

  if homophily-level = "medium" [
    if focal-group = "outer" [
      if r < 0.65 [ set chosen-group "outer" ]
      if r >= 0.65 and r < 0.90 [ set chosen-group "inner" ]
      if r >= 0.90 [ set chosen-group "core" ]
    ]

    if focal-group = "inner" [
      if r < 0.20 [ set chosen-group "outer" ]
      if r >= 0.20 and r < 0.80 [ set chosen-group "inner" ]
      if r >= 0.80 [ set chosen-group "core" ]
    ]

    if focal-group = "core" [
      if r < 0.05 [ set chosen-group "outer" ]
      if r >= 0.05 and r < 0.25 [ set chosen-group "inner" ]
      if r >= 0.25 [ set chosen-group "core" ]
    ]
  ]

  if homophily-level = "high" [
    if focal-group = "outer" [
      if r < 0.75 [ set chosen-group "outer" ]
      if r >= 0.75 and r < 0.95 [ set chosen-group "inner" ]
      if r >= 0.95 [ set chosen-group "core" ]
    ]

    if focal-group = "inner" [
      if r < 0.15 [ set chosen-group "outer" ]
      if r >= 0.15 and r < 0.85 [ set chosen-group "inner" ]
      if r >= 0.85 [ set chosen-group "core" ]
    ]

    if focal-group = "core" [
      if r < 0.03 [ set chosen-group "outer" ]
      if r >= 0.03 and r < 0.15 [ set chosen-group "inner" ]
      if r >= 0.15 [ set chosen-group "core" ]
    ]
  ]

  let preferred eligible with [risk-group = chosen-group]

  ifelse any? preferred [
    report one-of preferred
  ] [
    report one-of eligible
  ]
end






to update-injection-partner-lists
  ask sharers [
    set injection-partners [self] of link-neighbors
  ]
end









;;injection and syringe reporters

to-report draw-daily-injections
  let x random-poisson lambda-x ; daily injections per agent
  if x > 5 [ set x 5 ]
  report x
end

to-report draw-daily-sterile-syringes
  let s random-poisson lambda-s
  if s > 3 [ set s 3 ]
  report s
end








;;daily behaviour procedure
to update-daily-behaviour
  ask sharers [
    set injection-per-day draw-daily-injections
    set sterile-syringes-per-day draw-daily-sterile-syringes
    set syringe-deficit max list 0 (injection-per-day - sterile-syringes-per-day)
  ]
  ;; Track realised daily draws across all agent-days in this run.
  set cumulative-daily-injections cumulative-daily-injections + sum [injection-per-day] of sharers
  set cumulative-daily-sterile-syringes cumulative-daily-sterile-syringes + sum [sterile-syringes-per-day] of sharers
  set cumulative-agent-days cumulative-agent-days + count sharers
end








to go
  if ticks >= 364 * 8 ;; 8 years, 2012–2019
    [
      ;;export-rt-data
      ;; export-transmission-data
      stop
  ]
  ;; Day-start person-time convention matches existing susceptible denominator.
  ;; Newly infected episodes begin contributing infectious time the following day.
  set annual-never-infected-days annual-never-infected-days +
  count sharers with [susceptible? and not ever-infected?]
  set annual-infectious-days annual-infectious-days +
  count sharers with [acute? or chronic?]
  set annual-infectious-days-outer annual-infectious-days-outer +
  count sharers with [risk-group = "outer" and (acute? or chronic?)]
  set annual-infectious-days-inner annual-infectious-days-inner +
  count sharers with [risk-group = "inner" and (acute? or chronic?)]
  set annual-infectious-days-core annual-infectious-days-core +
  count sharers with [risk-group = "core" and (acute? or chronic?)]
  ;; Count susceptible agent-days at the start of each simulated day.
  set annual-susceptible-days annual-susceptible-days + count sharers with [susceptible?]
  set annual-susceptible-days-outer annual-susceptible-days-outer +
  count sharers with [susceptible? and risk-group = "outer"]

  set annual-susceptible-days-inner annual-susceptible-days-inner +
  count sharers with [susceptible? and risk-group = "inner"]

  set annual-susceptible-days-core annual-susceptible-days-core +
  count sharers with [susceptible? and risk-group = "core"]
  update-partnerships
  record-diagnostic-network-day
  update-daily-behaviour
  do-sharing-events
  update-30-day-sharing-rate
  update-disease-states
  ;; DEBUG
  if debug-mode?[
    show (word "average injections today of sharers:" mean [injection-per-day] of sharers)
    show (word "average sterile syringes today of sharers:" mean [sterile-syringes-per-day] of sharers)
    show (word "average syringe-deficit today of sharers:" mean [syringe-deficit] of sharers)
    show (word "number of sharers with sterile syringe-deficit today:" count sharers with [syringe-deficit > 0])
    show (word "sharing events today: " daily-sharing-events)
    show (word "agents who shared today: " count sharers with [shared-last-30-days?])
    show (word "number of recorded sharing pairs: " length sharing-events)
    show (word "first 10 sharing pairs: " sublist sharing-events 0 (min list 10 length sharing-events))
    show (word "new infections this year: " annual-new-infections)
  ]


  clock
  tick
end








to update-partnerships
  ask links [
    set partner-duration partner-duration - 1

    if partner-duration <= 0 [
      set partnerships-dissolved partnerships-dissolved + 1
      die
    ]
  ]

  create-persistent-partnerships false
  update-injection-partner-lists
end



to-report current-sharing-probability

  ;; M5 individual-level variability
  if model-version = "M5" [
    report individual-p-share
  ]

  ;; M4 fixed group-level probabilities
  if model-version = "M4" [

    if risk-group = "outer" [ report 0.008 ]
    if risk-group = "inner" [ report 0.012 ]
    if risk-group = "core"  [ report 0.022 ]

  ]

  ;; M1–M3 homogeneous sharing
  report p-share

end

to assign-individual-sharing-probability

  ;; default for M1–M3
  if model-version != "M5" [
    set individual-p-share p-share
    stop
  ]

  ;; M5 group-specific behavioural heterogeneity
  if risk-group = "outer" [
    set individual-p-share random-normal 0.008 0.002
  ]

  if risk-group = "inner" [
    set individual-p-share random-normal 0.012 0.003
  ]

  if risk-group = "core" [
    set individual-p-share random-normal 0.022 0.005
  ]

  ;; truncate to valid probability interval
  if individual-p-share < 0 [
    set individual-p-share 0
  ]

  if individual-p-share > 1 [
    set individual-p-share 1
  ]

end



;; sharing/transmission procedures
;; Select lender uniformly (original) or in proportion to lender's
;; own receptive sharing propensity (correlated M4/M5 scenario).
to-report choose-sharing-lender [partners]
  if not (correlated-sharing? and member? model-version ["M4" "M5"]) [
    report one-of partners
  ]

  let candidates sort partners
  let weights map [agent -> [current-sharing-probability] of agent] candidates
  let total-weight sum weights
  if total-weight <= 0 [ report one-of partners ]

  let draw random-float total-weight
  let running 0
  let index 0
  while [index < length candidates] [
    set running running + item index weights
    if draw < running [ report item index candidates ]
    set index index + 1
  ]
  report last candidates
end


to do-sharing-events
  set daily-sharing-events 0

  ask sharers [
    if syringe-deficit > 0 [
      if random-float 1 < current-sharing-probability [
        if not empty? injection-partners [

          ;; number of sharing acts is bounded by syringe deficit
          let sharing-acts 1 + random syringe-deficit

          repeat sharing-acts [
            let partner choose-sharing-lender injection-partners

            set sharing-events lput (list ticks [who] of partner who) sharing-events

            set annual-sharing-acts annual-sharing-acts + 1
            ;; Count ALL receptions from an infectious lender, including
            ;; receptions by already infected agents. Do not alter transmission.
            if ([acute?] of partner or [chronic?] of partner) [
              set diagnostic-all-infected-receptions diagnostic-all-infected-receptions + 1
              if (acute? or chronic?) [ set mechanism-receptions-while-infected mechanism-receptions-while-infected + 1 ]
              set diagnostic-annual-all-infected-receptions diagnostic-annual-all-infected-receptions + 1
              let group-index position risk-group ["baseline" "outer" "inner" "core"]
              if group-index = false [ error (word "Unexpected risk group: " risk-group) ]
              ifelse susceptible? [
                set diagnostic-group-receptions-susceptible replace-item group-index diagnostic-group-receptions-susceptible ((item group-index diagnostic-group-receptions-susceptible) + 1)
                set diagnostic-susceptible-recipient-receptions diagnostic-susceptible-recipient-receptions + 1
                set diagnostic-annual-susceptible-recipient-receptions diagnostic-annual-susceptible-recipient-receptions + 1
              ] [
                set diagnostic-group-receptions-nonsusceptible replace-item group-index diagnostic-group-receptions-nonsusceptible ((item group-index diagnostic-group-receptions-nonsusceptible) + 1)
                set diagnostic-nonsusceptible-recipient-receptions diagnostic-nonsusceptible-recipient-receptions + 1
                set diagnostic-annual-nonsusceptible-recipient-receptions diagnostic-annual-nonsusceptible-recipient-receptions + 1
              ]
            ]

            if susceptible? [
              set annual-susceptible-sharing-acts annual-susceptible-sharing-acts + 1

              if ([acute?] of partner or [chronic?] of partner) [
                set annual-infected-source-exposures annual-infected-source-exposures + 1
                if risk-group = "outer" [
                  set annual-infected-source-exposures-outer annual-infected-source-exposures-outer + 1
                ]

                if risk-group = "inner" [
                  set annual-infected-source-exposures-inner annual-infected-source-exposures-inner + 1
                ]
                if risk-group = "core" [
                  set annual-infected-source-exposures-core annual-infected-source-exposures-core + 1
                ]

                if random-float 1 < beta [
                  become-infected [who] of partner who
                ]
              ]
            ]

            set daily-sharing-events daily-sharing-events + 1
          ]
          set shared-last-30-days? true
        ]
      ]
    ]
  ]
end



;; for syringe-sharing rate Calibration
to update-30-day-sharing-rate
  set days-in-sharing-window days-in-sharing-window + 1

  if days-in-sharing-window = 30 [
    set share-30-day-rate count sharers with [shared-last-30-days?] / count sharers
    if debug-mode? [show (word "share-30-day-rate:" share-30-day-rate)]
    ask sharers [
      set shared-last-30-days? false
    ]

    set days-in-sharing-window 0
  ]
end


to-report calibration-error
  report abs(share-30-day-rate - 0.169)
end




to become-infected [infector-id infected-id]
  ;; Count first infections BEFORE setting ever-infected? to true.
  if not ever-infected? [
    set annual-primary-infections annual-primary-infections + 1
  ]
  set susceptible? false
  set acute? true
  set incident-infection? true
  set chronic? false
  set cured? false
  set on-treatment? false
  set infection-age 0
  set treatment-days 0
  set was-infected-this-year? true
  set ever-infected? true
  set infection-start-tick ticks
  set color orange
  let new-episode-id next-infection-episode-id
  set next-infection-episode-id next-infection-episode-id + 1

  set current-infection-episode-id new-episode-id

  set infection-episodes lput (list new-episode-id infected-id ticks 0 false -1 "active") infection-episodes

  ifelse [current-infection-episode-id] of sharer infector-id < initial-infected [
    ;; Seeded infection episodes are created first; reinfections have later episode IDs.
    set annual-seeded-source-infections annual-seeded-source-infections + 1
  ] [
    set annual-nonseeded-source-infections annual-nonseeded-source-infections + 1
  ]
  let infector-episode-id [current-infection-episode-id] of sharer infector-id

  if infector-episode-id != -1 [
    set infection-episodes map [
      episode ->
      ifelse-value item 0 episode = infector-episode-id [
        replace-item 3 episode ((item 3 episode) + 1)
      ] [
        episode
      ]
    ] infection-episodes
  ]

  set annual-new-infections annual-new-infections + 1
  if risk-group = "outer" [
    set annual-new-infections-outer annual-new-infections-outer + 1
  ]

  if risk-group = "inner" [
    set annual-new-infections-inner annual-new-infections-inner + 1
  ]
  if risk-group = "core" [
    set annual-new-infections-core annual-new-infections-core + 1
  ]
  record-transmission infector-id infected-id infector-episode-id new-episode-id
  set annual-source-transmissions annual-source-transmissions + 1
  let source-group [risk-group] of sharer infector-id
  if source-group = "outer" [
    set annual-source-transmissions-outer annual-source-transmissions-outer + 1
  ]
  if source-group = "inner" [
    set annual-source-transmissions-inner annual-source-transmissions-inner + 1
  ]
  if source-group = "core" [
    set annual-source-transmissions-core annual-source-transmissions-core + 1
  ]
end









;; Close the active infection episode on clearance/cure; no random draws.
;; Tick + 1 marks the end of the current simulation day.
;; Seeded cases have unknown pre-simulation infection dates: their recorded
;; duration is observed infectious time since tick 0, not full episode length.
to close-active-infection-episode [reason]
  if current-infection-episode-id >= 0 [
    let eid current-infection-episode-id
    let matched filter [ep -> item 0 ep = eid] infection-episodes
    if not empty? matched [
      let ep first matched
      if item 5 ep = -1 [
        let observed-days (ticks + 1 - item 2 ep)
        ifelse item 4 ep [
          set completed-seeded-observation-duration-days-list
          lput observed-days completed-seeded-observation-duration-days-list
        ] [
          set completed-incident-episode-duration-days-list
          lput observed-days completed-incident-episode-duration-days-list
        ]
        set episode-end-reasons lput reason episode-end-reasons
        set infection-episodes map [old ->
          ifelse-value (item 0 old = eid)
          [replace-item 6 (replace-item 5 old (ticks + 1)) reason]
          [old]
        ] infection-episodes
      ]
    ]
  ]
  set current-infection-episode-id -1
end

;; Completed incident episodes only; excludes seeded left-censored episodes
;; and incident episodes still infectious at the simulation endpoint.
to-report mean-completed-incident-episode-duration-days
  if empty? completed-incident-episode-duration-days-list [ report -1 ]
  report mean completed-incident-episode-duration-days-list
end

to-report active-incident-episode-count-at-end
  report count sharers with [
    (acute? or chronic?) and current-infection-episode-id >= 0 and
    current-infection-episode-id >= initial-infected
  ]
end

to-report active-seeded-episode-count-at-end
  report count sharers with [
    (acute? or chronic?) and current-infection-episode-id >= 0 and
    current-infection-episode-id < initial-infected
  ]
end

;;disease progression procedures
to update-disease-states
  ask sharers [
    if acute? [
      set infection-age infection-age + 1
      let acute-duration 182 ;; six months
                             ;; after acute period, either clear naturally or become chronic
      if infection-age >= acute-duration [
        let natural-clearance-prob 0.25
        ifelse random-float 1 < natural-clearance-prob [
          become-susceptible-after-clearance
        ] [
          set acute? false
          set chronic? true
          set color red
        ]
      ]
    ]

    if chronic? and not on-treatment? [
      start-treatment
    ]

    if on-treatment? [
      cure-or-resist
    ]
  ]
end




to-report current-treatment-rate
  ;; Simulation years 1-2: lower access; year 3 onward: higher access.
  if ticks < (2 * 364) [ report baseline-treatment ]
  report new-treatment-level
end



to-report mean-secondary-infections-censored-episodes
  let observation-window 182

  let eligible-episodes filter [
    episode ->
    item 4 episode = false and
    item 2 episode <= ticks - observation-window
  ] infection-episodes

  if empty? eligible-episodes [ report 0 ]

  report mean map [episode -> item 3 episode] eligible-episodes
end


to-report mean-secondary-infections-uncensored-episodes
  let eligible-episodes filter [
    episode -> item 4 episode = false
  ] infection-episodes

  if empty? eligible-episodes [ report 0 ]

  report mean map [episode -> item 3 episode] eligible-episodes
end



to start-treatment
  let annual-treatment-rate current-treatment-rate
  let daily-treatment-prob 1 - ((1 - annual-treatment-rate) ^ (1 / 364))

  if chronic? and not on-treatment? [
    if random-float 1 < daily-treatment-prob [
      set on-treatment? true
      set treatment-days 0
      set color yellow
    ]
  ]
end







to cure-or-resist
  set treatment-days treatment-days + 1
  let treatment-duration 84

  if treatment-days >= treatment-duration [
    set on-treatment? false
    set treatment-days 0

    let treatment-success-prob 0.95

    ifelse random-float 1 < treatment-success-prob [
      close-active-infection-episode "treatment-cure"
      set cured? true
      set susceptible? true
      set acute? false
      set chronic? false
      set on-treatment? false
      set infection-age 0
      set treatment-days 0
      set color green
    ] [
      set cured? false
      set susceptible? false
      set acute? false
      set chronic? true
      set color red
    ]
  ]
end









to become-susceptible-after-clearance
  close-active-infection-episode "spontaneous-clearance"
  set susceptible? true
  set acute? false
  set chronic? false
  set cured? false
  set on-treatment? false
  set infection-age 0
  set treatment-days 0
  set color blue
end






;; Scheduling
;; DIAGNOSTIC: sample active connectivity after replacement, before sharing.
;; Daily sums support year-wide averages; monthly snapshots show transient deficits.
to record-diagnostic-network-day
  let n count sharers
  if n = 0 [ stop ]
  let degree-now mean [count my-links] of sharers
  let deficit-now sum [max (list 0 (target-degree - count my-links))] of sharers
  set diagnostic-monthly-degree-sum diagnostic-monthly-degree-sum + degree-now
  set diagnostic-monthly-deficit-sum diagnostic-monthly-deficit-sum + deficit-now
  set diagnostic-monthly-below-target-sum diagnostic-monthly-below-target-sum + count sharers with [count my-links < target-degree]
  set diagnostic-monthly-samples diagnostic-monthly-samples + 1
  ;; 28-day blocks: 13 blocks per 364-day model year.
  if ((ticks + 1) mod 28 = 0) [
    set diagnostic-monthly-mean-degree-list lput degree-now diagnostic-monthly-mean-degree-list
    set diagnostic-monthly-target-degree-list lput (mean [target-degree] of sharers) diagnostic-monthly-target-degree-list
    set diagnostic-monthly-below-target-list lput (count sharers with [count my-links < target-degree]) diagnostic-monthly-below-target-list
    set diagnostic-monthly-total-degree-deficit-list lput deficit-now diagnostic-monthly-total-degree-deficit-list
    set diagnostic-monthly-isolated-list lput (count sharers with [count my-links = 0]) diagnostic-monthly-isolated-list
    set diagnostic-monthly-link-count-list lput (count links) diagnostic-monthly-link-count-list
  ]
end

;; Rank within EACH run; average ranks across replicates during analysis.
;; Each item is [all-infected-receptions, group, initial-target-degree, who].
;; Sorting is ascending on the count; no epidemiological RNG is consumed.
to-report diagnostic-sorted-infected-receptions
  let rows [ (list diagnostic-all-infected-receptions risk-group target-degree who) ] of sharers
  report sort-by [[a b] -> (item 0 a < item 0 b) or
    ((item 0 a = item 0 b) and (item 3 a < item 3 b))] rows
end

;; Mechanism: top 20% by cumulative infectious-source receptions.
;; Rows: [group, total receptions, receptions while acute/chronic,
;;        receptions while nonsusceptible, end-state acute/chronic, target degree, who].
;; The status counters are evaluated at each reception, not retrospectively.
to-report mechanism-top20-agent-rows
  let rows [ (list risk-group diagnostic-all-infected-receptions mechanism-receptions-while-infected diagnostic-nonsusceptible-recipient-receptions (acute? or chronic?) target-degree who) ] of sharers
  let ranked sort-by [[a b] -> ifelse-value (item 1 a = item 1 b) [item 6 a < item 6 b] [item 1 a > item 1 b]] rows
  report sublist ranked 0 (ceiling (0.20 * length ranked))
end

to-report mechanism-top20-core-fraction
  let top mechanism-top20-agent-rows
  report (length filter [r -> item 0 r = "core"] top) / length top
end

to-report mechanism-top20-core-exposure-fraction
  let top mechanism-top20-agent-rows
  let total sum map [r -> item 1 r] top
  if total = 0 [ report 0 ]
  report (sum map [r -> ifelse-value (item 0 r = "core") [item 1 r] [0]] top) / total
end

to-report mechanism-top20-while-infected-fraction
  let top mechanism-top20-agent-rows
  let total sum map [r -> item 1 r] top
  if total = 0 [ report 0 ]
  report (sum map [r -> item 2 r] top) / total
end

to-report mechanism-top20-while-nonsusceptible-fraction
  let top mechanism-top20-agent-rows
  let total sum map [r -> item 1 r] top
  if total = 0 [ report 0 ]
  report (sum map [r -> item 3 r] top) / total
end

to-report mechanism-top20-core-while-infected-fraction
  let top filter [r -> item 0 r = "core"] mechanism-top20-agent-rows
  let total sum map [r -> item 1 r] top
  if total = 0 [ report 0 ]
  report (sum map [r -> item 2 r] top) / total
end

;; Core's actual population fraction: reference denominator for enrichment.
to-report mechanism-core-population-fraction
  if not any? sharers [ report 0 ]
  report (count sharers with [risk-group = "core"]) / count sharers
end

;; Enrichment > 1 means core agents are overrepresented among top-20%.
;; Compare against the observed core fraction, not an assumed fixed 20%.
to-report mechanism-top20-core-enrichment
  let baseline mechanism-core-population-fraction
  if baseline = 0 [ report 0 ]
  report mechanism-top20-core-fraction / baseline
end

;; Joint share of ALL top-20% infectious-source receptions received by
;; core agents WHILE those recipients were acute or chronic at the event.
;; Unlike mechanism-top20-core-while-infected-fraction, the denominator
;; includes receptions to all top-20% agents, not only core agents.
to-report mechanism-top20-core-infected-joint-reception-fraction
  let top mechanism-top20-agent-rows
  let total sum map [r -> item 1 r] top
  if total = 0 [ report 0 ]
  let joint sum map [r -> ifelse-value (item 0 r = "core") [item 2 r] [0]] top
  report joint / total
end

to-report mechanism-top20-end-infected-fraction
  let top mechanism-top20-agent-rows
  report (length filter [r -> item 4 r] top) / length top
end

to-report diagnostic-top20-infected-reception-share
  let counts sort [diagnostic-all-infected-receptions] of sharers
  let total sum counts
  if total = 0 [ report 0 ]
  let n ceiling (0.20 * length counts)
  report (sum sublist counts (length counts - n) (length counts)) / total
end

to-report diagnostic-gini-infected-receptions
  let counts sort [diagnostic-all-infected-receptions] of sharers
  let total sum counts
  if total = 0 [ report 0 ]
  let n length counts
  let weighted 0
  (foreach counts (n-values n [i -> i + 1]) [[v i] -> set weighted weighted + i * v])
  report (2 * weighted / (n * total)) - ((n + 1) / n)
end

to-report diagnostic-mean-realised-degree
  report mean [count my-links] of sharers
end

to-report diagnostic-below-target-count
  report count sharers with [count my-links < target-degree]
end


;; Verification reporters: zero means exact accounting agreement.
to-report verify-infected-reception-partition-error
  report abs (sum [diagnostic-all-infected-receptions] of sharers -
    sum [diagnostic-susceptible-recipient-receptions + diagnostic-nonsusceptible-recipient-receptions] of sharers)
end

to-report verify-annual-reception-partition-error
  if length diagnostic-annual-receptions-from-infected-list != 8 [ report -1 ]
  let errors (map [[a b c] -> abs (a - b - c)]
    diagnostic-annual-receptions-from-infected-list
    diagnostic-annual-receptions-susceptible-recipient-list
    diagnostic-annual-receptions-nonsusceptible-recipient-list)
  report sum errors
end

to-report verify-ranked-count-error
  let rows diagnostic-sorted-infected-receptions
  report abs ((sum map [r -> item 0 r] rows) - sum [diagnostic-all-infected-receptions] of sharers)
end

to-report verify-ranked-order-error
  let rows diagnostic-sorted-infected-receptions
  let counts map [r -> item 0 r] rows
  if length counts < 2 [ report 0 ]
  let violations 0
  (foreach (but-last counts) (but-first counts) [[a b] -> if a > b [set violations violations + 1]])
  report violations
end

to-report verify-group-prevalence-error
  if empty? annual-prevalence-rate [ report -1 ]
  let groups ["baseline" "outer" "inner" "core"]
  let err 0
  foreach (n-values (length annual-prevalence-rate) [i -> i]) [i ->
    let expected item i annual-prevalence-rate
    let numerator 0
    let denominator 0
    foreach groups [g ->
      let n 0
      let p -1
      if g = "baseline" [
        set n item i diagnostic-annual-group-size-baseline-list
        set p item i diagnostic-annual-group-prevalence-baseline-list
      ]
      if g = "outer" [
        set n item i annual-group-size-outer-list
        set p item i diagnostic-annual-group-prevalence-outer-list
      ]
      if g = "inner" [
        set n item i annual-group-size-inner-list
        set p item i diagnostic-annual-group-prevalence-inner-list
      ]
      if g = "core" [
        set n item i annual-group-size-core-list
        set p item i diagnostic-annual-group-prevalence-core-list
      ]
      if n > 0 and p >= 0 [ set numerator numerator + n * p set denominator denominator + n ]
    ]
    if denominator > 0 [set err max (list err (abs (expected - numerator / denominator)))]
  ]
  report err
end

to-report verify-episode-duration-mean-error
  if empty? completed-incident-episode-duration-days-list [
    ifelse mean-completed-incident-episode-duration-days = -1 [report 0] [report 1]
  ]
  report abs (mean-completed-incident-episode-duration-days - mean completed-incident-episode-duration-days-list)
end

to-report verify-nonpositive-completed-episodes
  report length filter [d -> d <= 0] completed-incident-episode-duration-days-list
end

to-report verify-treatment-schedule
  ;; Report expected annual probabilities for simulation years 1-8.
  report (list baseline-treatment baseline-treatment new-treatment-level
    new-treatment-level new-treatment-level new-treatment-level new-treatment-level new-treatment-level)
end

to-report verify-daily-treatment-probabilities
  report (list (1 - ((1 - baseline-treatment) ^ (1 / 364)))
    (1 - ((1 - new-treatment-level) ^ (1 / 364))))
end

to clock
  ;; Increment day
  set day day + 1

  ;; 7 days per week
  if day > 7 [
    set day 1
    set week week + 1
  ]

  ;; 52 weeks per year (364 days)
  if week > 52 [
    record-annual-data
    set week 1
    set day 1
    set year year + 1
  ]
end










;; annual recording procedures
to record-annual-data
  if diagnostic-monthly-samples > 0 [
    set diagnostic-annual-mean-degree-list lput
    (diagnostic-monthly-degree-sum / diagnostic-monthly-samples)
    diagnostic-annual-mean-degree-list
    set diagnostic-annual-below-target-list lput
    (diagnostic-monthly-below-target-sum / diagnostic-monthly-samples)
    diagnostic-annual-below-target-list
  ]
  set diagnostic-monthly-degree-sum 0
  set diagnostic-monthly-deficit-sum 0
  set diagnostic-monthly-below-target-sum 0
  set diagnostic-monthly-samples 0
  set diagnostic-annual-link-accounting-error-list lput verify-partnership-accounting-error diagnostic-annual-link-accounting-error-list
  set diagnostic-annual-initial-link-count-list lput initial-partnership-count diagnostic-annual-initial-link-count-list
  set diagnostic-annual-link-count-list lput count links diagnostic-annual-link-count-list
  set diagnostic-annual-group-receptions-susceptible-list lput diagnostic-group-receptions-susceptible diagnostic-annual-group-receptions-susceptible-list
  set diagnostic-annual-group-receptions-nonsusceptible-list lput diagnostic-group-receptions-nonsusceptible diagnostic-annual-group-receptions-nonsusceptible-list
  set diagnostic-annual-group-susceptible-person-years-list lput (list (annual-susceptible-days / 364) (annual-susceptible-days-outer / 364) (annual-susceptible-days-inner / 364) (annual-susceptible-days-core / 364)) diagnostic-annual-group-susceptible-person-years-list
  set diagnostic-group-receptions-susceptible n-values 4 [0]
  set diagnostic-group-receptions-nonsusceptible n-values 4 [0]
  set diagnostic-annual-sharing-events-list lput annual-sharing-acts diagnostic-annual-sharing-events-list
  set diagnostic-annual-receptions-from-infected-list lput diagnostic-annual-all-infected-receptions diagnostic-annual-receptions-from-infected-list
  set diagnostic-annual-receptions-nonsusceptible-recipient-list lput diagnostic-annual-nonsusceptible-recipient-receptions diagnostic-annual-receptions-nonsusceptible-recipient-list
  set diagnostic-annual-receptions-susceptible-recipient-list lput diagnostic-annual-susceptible-recipient-receptions diagnostic-annual-receptions-susceptible-recipient-list
  foreach ["baseline" "outer" "inner" "core"] [g ->
    let group-agents sharers with [risk-group = g]
    let group-prev -1
    let group-receptions 0
    if any? group-agents [
      set group-prev (count group-agents with [acute? or chronic?]) / count group-agents
      set group-receptions sum [diagnostic-all-infected-receptions] of group-agents
    ]
    if g = "baseline" [
      set diagnostic-annual-group-size-baseline-list lput count group-agents diagnostic-annual-group-size-baseline-list
      set diagnostic-annual-group-prevalence-baseline-list lput group-prev diagnostic-annual-group-prevalence-baseline-list
      set diagnostic-cumulative-group-infected-receptions-baseline-list lput group-receptions diagnostic-cumulative-group-infected-receptions-baseline-list
    ]
    if g = "outer" [
      set diagnostic-annual-group-prevalence-outer-list lput group-prev diagnostic-annual-group-prevalence-outer-list
      set diagnostic-cumulative-group-infected-receptions-outer-list lput group-receptions diagnostic-cumulative-group-infected-receptions-outer-list
    ]
    if g = "inner" [
      set diagnostic-annual-group-prevalence-inner-list lput group-prev diagnostic-annual-group-prevalence-inner-list
      set diagnostic-cumulative-group-infected-receptions-inner-list lput group-receptions diagnostic-cumulative-group-infected-receptions-inner-list
    ]
    if g = "core" [
      set diagnostic-annual-group-prevalence-core-list lput group-prev diagnostic-annual-group-prevalence-core-list
      set diagnostic-cumulative-group-infected-receptions-core-list lput group-receptions diagnostic-cumulative-group-infected-receptions-core-list
    ]
  ]
  set diagnostic-annual-all-infected-receptions 0
  set diagnostic-annual-nonsusceptible-recipient-receptions 0
  set diagnostic-annual-susceptible-recipient-receptions 0
  ;; Primary incidence: first infections / never-infected susceptible person-years.
  let never-infected-py annual-never-infected-days / 364
  let primary-rate -1
  if never-infected-py > 0 [
    set primary-rate 100 * annual-primary-infections / never-infected-py
  ]
  set annual-never-infected-person-years-list
  lput never-infected-py annual-never-infected-person-years-list
  set annual-primary-infections-list
  lput annual-primary-infections annual-primary-infections-list
  set annual-primary-incidence-rate-list
  lput primary-rate annual-primary-incidence-rate-list

  ;; Transmission rate by source: infections attributed to infectious sources
  ;; per infectious person-year. This is NOT a reproduction number.
  let infectious-py annual-infectious-days / 364
  let transmission-rate -1
  if infectious-py > 0 [
    set transmission-rate annual-source-transmissions / infectious-py
  ]
  set annual-infectious-days-list lput annual-infectious-days annual-infectious-days-list
  set annual-source-transmissions-list
  lput annual-source-transmissions annual-source-transmissions-list
  set annual-transmission-rate-list
  lput transmission-rate annual-transmission-rate-list

  foreach ["outer" "inner" "core"] [g ->
    let group-days 0
    let group-transmissions 0
    if g = "outer" [
      set group-days annual-infectious-days-outer
      set group-transmissions annual-source-transmissions-outer
    ]
    if g = "inner" [
      set group-days annual-infectious-days-inner
      set group-transmissions annual-source-transmissions-inner
    ]
    if g = "core" [
      set group-days annual-infectious-days-core
      set group-transmissions annual-source-transmissions-core
    ]
    let group-py group-days / 364
    let group-rate -1
    if group-py > 0 [set group-rate group-transmissions / group-py]
    if g = "outer" [
      set annual-infectious-person-years-outer-list
      lput group-py annual-infectious-person-years-outer-list
      set annual-source-transmissions-outer-list
      lput group-transmissions annual-source-transmissions-outer-list
      set annual-transmission-rate-outer-list
      lput group-rate annual-transmission-rate-outer-list
    ]
    if g = "inner" [
      set annual-infectious-person-years-inner-list
      lput group-py annual-infectious-person-years-inner-list
      set annual-source-transmissions-inner-list
      lput group-transmissions annual-source-transmissions-inner-list
      set annual-transmission-rate-inner-list
      lput group-rate annual-transmission-rate-inner-list
    ]
    if g = "core" [
      set annual-infectious-person-years-core-list
      lput group-py annual-infectious-person-years-core-list
      set annual-source-transmissions-core-list
      lput group-transmissions annual-source-transmissions-core-list
      set annual-transmission-rate-core-list
      lput group-rate annual-transmission-rate-core-list
    ]
  ]
  ;;incidence exposure and infections among susceptibles
  let person-years annual-susceptible-days / 364
  let annual-incidence 0
  if person-years > 0 [
    ;; Infections per 100 susceptible person-years.
    set annual-incidence 100 * annual-new-infections / person-years
  ]
  set annual-susceptible-person-years-list lput person-years annual-susceptible-person-years-list
  set annual-seeded-source-infections-list lput annual-seeded-source-infections annual-seeded-source-infections-list
  set annual-nonseeded-source-infections-list lput annual-nonseeded-source-infections annual-nonseeded-source-infections-list
  let component-sizes network-component-sizes
  set annual-component-count-list lput length component-sizes annual-component-count-list
  set annual-largest-component-size-list lput (max component-sizes) annual-largest-component-size-list
  set annual-pair-component-count-list lput (length filter [n -> n = 2] component-sizes) annual-pair-component-count-list
  let prevalence count sharers with [acute? or chronic?] / count sharers
  set annual-prevalence count sharers with [acute? or chronic?]
  set annual-incidence-rate lput annual-incidence annual-incidence-rate
  set annual-prevalence-rate lput prevalence annual-prevalence-rate
  set annual-new-infections-list lput annual-new-infections annual-new-infections-list
  set annual-partnerships-formed-list lput partnerships-formed annual-partnerships-formed-list
  set annual-partnerships-dissolved-list lput partnerships-dissolved annual-partnerships-dissolved-list
  set annual-prevalence-count-list lput annual-prevalence annual-prevalence-count-list
  set annual-sharing-acts-list lput annual-sharing-acts annual-sharing-acts-list
  set annual-susceptible-sharing-acts-list lput annual-susceptible-sharing-acts annual-susceptible-sharing-acts-list
  set annual-infected-source-exposures-list lput annual-infected-source-exposures annual-infected-source-exposures-list

  ;;incidence exposure and infections among susceptibles
  let groups ["outer" "inner" "core"]

  foreach groups [g ->
    let group-size count sharers with [risk-group = g]
    let infected-count count sharers with [
      risk-group = g and (acute? or chronic?)
    ]

    let susceptible-days 0
    let infection-count 0
    let exposure-count 0

    if g = "outer" [
      set susceptible-days annual-susceptible-days-outer
      set infection-count annual-new-infections-outer
      set exposure-count annual-infected-source-exposures-outer
    ]

    if g = "inner" [
      set susceptible-days annual-susceptible-days-inner
      set infection-count annual-new-infections-inner
      set exposure-count annual-infected-source-exposures-inner
    ]

    if g = "core" [
      set susceptible-days annual-susceptible-days-core
      set infection-count annual-new-infections-core
      set exposure-count annual-infected-source-exposures-core
    ]

    let group-person-years susceptible-days / 364

    ;; -1 denotes a non-applicable or undefined rate.
    let incidence-rate -1
    let exposure-rate -1
    let group-prevalence -1

    if group-person-years > 0 [
      set incidence-rate 100 * infection-count / group-person-years
      set exposure-rate 100 * exposure-count / group-person-years
    ]

    if group-size > 0 [
      set group-prevalence infected-count / group-size
    ]

    if g = "outer" [
      set annual-susceptible-person-years-outer-list
      lput group-person-years annual-susceptible-person-years-outer-list
      set annual-new-infections-outer-count-list
      lput infection-count annual-new-infections-outer-count-list
      set annual-infected-source-exposures-outer-count-list
      lput exposure-count annual-infected-source-exposures-outer-count-list
      set annual-new-infections-outer-rate-list
      lput incidence-rate annual-new-infections-outer-rate-list
      set annual-infected-source-exposures-outer-rate-list
      lput exposure-rate annual-infected-source-exposures-outer-rate-list
      set annual-prevalence-outer-list
      lput group-prevalence annual-prevalence-outer-list
      set annual-group-size-outer-list
      lput group-size annual-group-size-outer-list
    ]

    if g = "inner" [
      set annual-susceptible-person-years-inner-list
      lput group-person-years annual-susceptible-person-years-inner-list
      set annual-new-infections-inner-count-list
      lput infection-count annual-new-infections-inner-count-list
      set annual-infected-source-exposures-inner-count-list
      lput exposure-count annual-infected-source-exposures-inner-count-list
      set annual-new-infections-inner-rate-list
      lput incidence-rate annual-new-infections-inner-rate-list
      set annual-infected-source-exposures-inner-rate-list
      lput exposure-rate annual-infected-source-exposures-inner-rate-list
      set annual-prevalence-inner-list
      lput group-prevalence annual-prevalence-inner-list
      set annual-group-size-inner-list
      lput group-size annual-group-size-inner-list
    ]

    if g = "core" [
      set annual-susceptible-person-years-core-list
      lput group-person-years annual-susceptible-person-years-core-list
      set annual-new-infections-core-count-list
      lput infection-count annual-new-infections-core-count-list
      set annual-infected-source-exposures-core-count-list
      lput exposure-count annual-infected-source-exposures-core-count-list
      set annual-new-infections-core-rate-list
      lput incidence-rate annual-new-infections-core-rate-list
      set annual-infected-source-exposures-core-rate-list
      lput exposure-rate annual-infected-source-exposures-core-rate-list
      set annual-prevalence-core-list
      lput group-prevalence annual-prevalence-core-list
      set annual-group-size-core-list
      lput group-size annual-group-size-core-list
    ]
  ]
  set mean-secondary-infections-list lput mean-secondary-infections-uncensored-episodes mean-secondary-infections-list
  set mean-secondary-infections-excluding-recent-list lput mean-secondary-infections-censored-episodes mean-secondary-infections-excluding-recent-list
  if debug-mode? [show (word "annual prevalence rate:" annual-prevalence-rate)
    show (word "annual incidence rate:" annual-incidence-rate)
    show (word " annual new infections:"annual-new-infections)
    show (word "annual prevalence:" annual-prevalence)
    show (word "annual sharing acts: " annual-sharing-acts)
    show (word "annual susceptible sharing acts: " annual-susceptible-sharing-acts)
    show (word "annual infected-source exposures: " annual-infected-source-exposures)
    show (word "annual-prevalence: " annual-prevalence)
  ]

  set annual-sharing-acts 0
  set annual-susceptible-sharing-acts 0
  set annual-infected-source-exposures 0
  set annual-infected-source-exposures-outer 0
  set annual-infected-source-exposures-inner 0
  set annual-infected-source-exposures-core 0
  ask sharers [ ;;prevents incidence from acummulating for years
    set was-infected-this-year? false
    set incident-infection? false
  ]

  set annual-never-infected-days 0
  set annual-primary-infections 0
  set annual-infectious-days 0
  set annual-source-transmissions 0
  set annual-infectious-days-outer 0
  set annual-infectious-days-inner 0
  set annual-infectious-days-core 0
  set annual-source-transmissions-outer 0
  set annual-source-transmissions-inner 0
  set annual-source-transmissions-core 0
  set annual-susceptible-days 0
  set annual-seeded-source-infections 0
  set annual-nonseeded-source-infections 0
  set annual-new-infections 0
  set annual-new-infections-outer 0
  set annual-new-infections-inner 0
  set annual-new-infections-core 0
  set annual-susceptible-days-outer 0
  set annual-susceptible-days-inner 0
  set annual-susceptible-days-core 0
end


to export-rt-data
  let filename "rt_episode_output.csv"

  if not file-exists? filename [
    file-open filename
    file-print "run,model_version,homophily_level,beta,year,rt_uncensored,rt_censored"
    file-close
  ]

  file-open filename

  let n length mean-secondary-infections-list

  foreach (range n)
  [
    i ->

    file-print (word
      behaviorspace-run-number ","
      model-version ","
      homophily-level ","
      beta ","
      (i + 1) ","
      item i mean-secondary-infections-list ","
      item i mean-secondary-infections-excluding-recent-list
    )
  ]

  file-close
end



to export-transmission-data
  let filename "transmission_output.csv"

  if not file-exists? filename [
    file-open filename
    file-print "run,model_version,homophily_level,beta,tick,infector,infected"
    file-close
  ]

  file-open filename

  foreach transmission-data [
    row ->
    file-print (word
      behaviorspace-run-number ","
      model-version ","
      homophily-level ","
      beta ","
      item 0 row ","
      item 1 row ","
      item 2 row
    )
  ]

  file-close
end


to-report count-outer-agents
  report count sharers with [risk-group = "outer"]
end

to-report count-inner-agents
  report count sharers with [risk-group = "inner"]
end

to-report count-oo-links
  report count links with [
    [risk-group] of end1 = "outer" and
    [risk-group] of end2 = "outer"
  ]
end

to-report count-ii-links
  report count links with [
    [risk-group] of end1 = "inner" and
    [risk-group] of end2 = "inner"
  ]
end

to-report count-oi-links
  report count links with [
    ([risk-group] of end1 = "outer" and [risk-group] of end2 = "inner")
  ]
end

to-report count-io-links
  report count links with [
    ([risk-group] of end1 = "inner" and [risk-group] of end2 = "outer")
  ]
end

to-report mean-degree-outer
  if count sharers with [risk-group = "outer"] = 0 [ report 0 ]
  report mean [count my-links] of sharers with [risk-group = "outer"]
end

to-report mean-degree-inner
  if count sharers with [risk-group = "inner"] = 0 [ report 0 ]
  report mean [count my-links] of sharers with [risk-group = "inner"]
end






to record-transmission [infector-id infected-id source-episode-id recipient-episode-id]
  set transmission-data lput
  (list ticks infector-id infected-id source-episode-id recipient-episode-id)
  transmission-data
end



;; Two-year follow-up: seeded infections form a distinct year-0 observation cohort.
;; Their true infection dates are unknown; tick 0 is the START OF OBSERVATION,
;; not the date of acquisition. Incident episodes use their actual start ticks.
;; An episode is eligible only if its full 728-tick window has elapsed.
;; Return -1 when there are no eligible episodes (not a zero reproduction value).
to-report two-year-secondary-counts [include-seeded? include-incident?]
  let window 728
  let counts []

  foreach infection-episodes [episode ->
    let episode-id item 0 episode
    let start-tick item 2 episode
    let seeded? item 4 episode

    if ((seeded? and include-seeded?) or
      ((not seeded?) and include-incident?)) [
      if (start-tick + window <= ticks) [
        let secondary-count 0

        foreach transmission-data [event ->
          if ((item 3 event = episode-id) and
            (item 0 event >= start-tick) and
            (item 0 event < start-tick + window)) [
            set secondary-count secondary-count + 1
          ]
        ]

        set counts lput secondary-count counts
      ]
    ]
  ]

  report counts
end


;; Incident-only lifetime-to-end-of-run mean, right-censored at year 8.
;; Not a time-specific effective reproduction number.
to-report mean-secondary-infections-incident-censored-at-year8
  report mean-secondary-infections-uncensored-episodes
end

to-report mean-secondary-infections-two-year-seeded-year0
  let counts two-year-secondary-counts true false
  if empty? counts [ report -1 ]
  report mean counts
end

to-report mean-secondary-infections-two-year-incident
  let counts two-year-secondary-counts false true
  if empty? counts [ report -1 ]
  report mean counts
end

to-report eligible-two-year-seeded-episodes
  report length two-year-secondary-counts true false
end

to-report eligible-two-year-incident-episodes
  report length two-year-secondary-counts false true
end

to-report mean-secondary-infections-two-year-cohort
  ;; Pooled descriptive mean; report seeded and incident means separately too.
  let counts two-year-secondary-counts true true
  if empty? counts [ report -1 ]
  report mean counts
end


to-report prevalence-outer
  let outer sharers with [risk-group = "outer"]
  if count outer = 0 [ report 0 ]
  report count outer with [acute? or chronic?] / count outer
end

to-report prevalence-inner
  let inner sharers with [risk-group = "inner"]
  if count inner = 0 [ report 0 ]
  report count inner with [acute? or chronic?] / count inner
end

to-report prevalence-core
  let core sharers with [risk-group = "core"]
  if count core = 0 [ report 0 ]
  report count core with [acute? or chronic?] / count core
end

to-report incident-infections-outer
  report count sharers with [risk-group = "outer" and incident-infection?]
end

to-report incident-infections-inner
  report count sharers with [risk-group = "inner" and incident-infection?]
end

to-report incident-infections-core
  report count sharers with [risk-group = "core" and incident-infection?]
end



to report-network-summary
  if debug-mode? [
    show (word "Model version: " model-version)
    show (word "Number of sharers: " count sharers)
    show (word "Number of partnerships: " count links)

    show (word "Mean target degree: " mean [target-degree] of sharers)
    show (word "Mean realised degree: " mean [count my-links] of sharers)

    show (word "Minimum realised degree: " min [count my-links] of sharers)
    show (word "Maximum realised degree: " max [count my-links] of sharers)

    show (word "Agents below target degree: "
      count sharers with [count my-links < target-degree])

    show "Realised degree distribution:"
    show (word "Isolated Degree 0: " count sharers with [count my-links = 0])
    show (word "Degree 1: " count sharers with [count my-links = 1])
    show (word "Degree 2: " count sharers with [count my-links = 2])
    show (word "Degree 3: " count sharers with [count my-links = 3])
    show (word "Degree 4: " count sharers with [count my-links = 4])
    show (word "Degree 5: " count sharers with [count my-links = 5])

    if model-version = "M2" [
      show "M2 group-level network summary:"
      show (word "Outer agents: " count sharers with [risk-group = "outer"])
      show (word "Inner agents: " count sharers with [risk-group = "inner"])

      show (word "Mean target degree - outer: "
        mean [target-degree] of sharers with [risk-group = "outer"])
      show (word "Mean target degree - inner: "
        mean [target-degree] of sharers with [risk-group = "inner"])

      show (word "Mean realised degree - outer: "
        mean [count my-links] of sharers with [risk-group = "outer"])
      show (word "Mean realised degree - inner: "
        mean [count my-links] of sharers with [risk-group = "inner"])

      show (word "Outer agents below target degree: "
        count sharers with [risk-group = "outer" and count my-links < target-degree])
      show (word "Inner agents below target degree: "
        count sharers with [risk-group = "inner" and count my-links < target-degree])

      show "M2 realised degree distribution by group:"
      show (word "Outer degree 0: " count sharers with [risk-group = "outer" and count my-links = 0])
      show (word "Outer degree 1: " count sharers with [risk-group = "outer" and count my-links = 1])
      show (word "Outer degree 2: " count sharers with [risk-group = "outer" and count my-links = 2])
      show (word "Outer degree 3: " count sharers with [risk-group = "outer" and count my-links = 3])
      show (word "Outer degree 4: " count sharers with [risk-group = "outer" and count my-links = 4])
      show (word "Outer degree 5: " count sharers with [risk-group = "outer" and count my-links = 5])

      show (word "Inner degree 0: " count sharers with [risk-group = "inner" and count my-links = 0])
      show (word "Inner degree 1: " count sharers with [risk-group = "inner" and count my-links = 1])
      show (word "Inner degree 2: " count sharers with [risk-group = "inner" and count my-links = 2])
      show (word "Inner degree 3: " count sharers with [risk-group = "inner" and count my-links = 3])
      show (word "Inner degree 4: " count sharers with [risk-group = "inner" and count my-links = 4])
      show (word "Inner degree 5: " count sharers with [risk-group = "inner" and count my-links = 5])

      show "M2 mixing pattern:"
      show (word "Outer-Outer links: " count-oo-links)
      show (word "Outer-Inner links: " count-oi-links)
      show (word "Inner-Outer links: " count-io-links)
      show (word "Inner-Inner links: " count-ii-links)
      show (word "proportion-oo-links: " proportion-oo-links)
      show (word "proportion-ii-links: " proportion-ii-links)
      show (word "proportion-cross-links: " proportion-cross-links)
      show (word "inner-share-of-agents: " inner-share-of-agents)
      show (word "outer-share-of-agents: " outer-share-of-agents)
      show (word "inner-share-of-degree: " inner-share-of-degree)
      show (word "outer-share-of-degree: " outer-share-of-degree)

    ]
  ]
end









to-report inner-share-of-agents
  report count sharers with [risk-group = "inner"] / count sharers
end

to-report count-core-agents
  report count sharers with [risk-group = "core"]
end

to-report count-cc-links
  report count links with [
    [risk-group] of end1 = "core" and
    [risk-group] of end2 = "core"
  ]
end

to-report count-oc-links
  report count links with [
    ([risk-group] of end1 = "outer" and [risk-group] of end2 = "core") or
    ([risk-group] of end1 = "core" and [risk-group] of end2 = "outer")
  ]
end

to-report count-ic-links
  report count links with [
    ([risk-group] of end1 = "inner" and [risk-group] of end2 = "core") or
    ([risk-group] of end1 = "core" and [risk-group] of end2 = "inner")
  ]
end

to-report count-cross-links
  report count links with [
    [risk-group] of end1 != [risk-group] of end2
  ]
end

to-report proportion-oo-links
  if count links = 0 [ report 0 ]
  report count-oo-links / count links
end

to-report proportion-ii-links
  if count links = 0 [ report 0 ]
  report count-ii-links / count links
end

to-report proportion-cc-links
  if count links = 0 [ report 0 ]
  report count-cc-links / count links
end

to-report proportion-oc-links
  if count links = 0 [ report 0 ]
  report count-oc-links / count links
end

to-report proportion-ic-links
  if count links = 0 [ report 0 ]
  report count-ic-links / count links
end

to-report proportion-cross-links
  if count links = 0 [ report 0 ]
  report count-cross-links / count links
end

to-report mean-degree-core
  if count sharers with [risk-group = "core"] = 0 [ report 0 ]
  report mean [count my-links] of sharers with [risk-group = "core"]
end

to-report core-share-of-agents
  report count sharers with [risk-group = "core"] / count sharers
end

to-report core-share-of-degree
  let total-degree sum [count my-links] of sharers
  if total-degree = 0 [ report 0 ]
  report sum [count my-links] of sharers with [risk-group = "core"] / total-degree
end

to-report inner-share-of-degree
  let total-degree sum [count my-links] of sharers
  if total-degree = 0 [ report 0 ]
  report sum [count my-links] of sharers with [risk-group = "inner"] / total-degree
end

to-report outer-share-of-agents
  report count sharers with [risk-group = "outer"] / count sharers
end

to-report outer-share-of-degree
  let total-degree sum [count my-links] of sharers
  if total-degree = 0 [ report 0 ]
  report sum [count my-links] of sharers with [risk-group = "outer"] / total-degree
end

;; Sizes of connected components including isolated agents.
to-report network-component-sizes
  let unvisited sort sharers
  let sizes []
  while [not empty? unvisited] [
    let frontier (list first unvisited)
    let visited (list first unvisited)
    set unvisited but-first unvisited
    while [not empty? frontier] [
      let focal first frontier
      set frontier but-first frontier
      let neighbours sort [link-neighbors] of focal
      foreach neighbours [ neighbour ->
        if not member? neighbour visited [
          set visited lput neighbour visited
          set frontier lput neighbour frontier
          set unvisited remove neighbour unvisited
        ]
      ]
    ]
    set sizes lput length visited sizes
  ]
  report sizes
end
@#$#@#$#@
GRAPHICS-WINDOW
827
10
1238
422
-1
-1
13.0
1
10
1
1
1
0
0
0
1
-15
15
-15
15
0
0
1
ticks
30.0

BUTTON
4
162
67
195
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
66
162
129
195
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
128
162
191
195
step
go
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

MONITOR
308
260
365
305
NIL
week
17
1
11

MONITOR
367
260
424
305
NIL
year
17
1
11

TEXTBOX
308
242
399
260
output monitors
12
0.0
1

MONITOR
248
260
305
305
NIL
day
17
1
11

SWITCH
290
193
422
226
debug-mode?
debug-mode?
1
1
-1000

SWITCH
423
194
559
227
correlated-sharing?
correlated-sharing?
1
1
-1000

INPUTBOX
67
103
129
163
pop-size
1001.0
1
0
Number

TEXTBOX
322
178
397
196
Model Testing
11
0.0
1

SLIDER
572
34
744
67
lambda-s
lambda-s
0
5
1.46
0.01
1
NIL
HORIZONTAL

TEXTBOX
545
18
777
46
Calibrated Average Daily Sterile Syringe (s)
11
0.0
1

INPUTBOX
65
194
127
254
lambda-x
2.0
1
0
Number

SLIDER
572
68
744
101
p-share
p-share
0
0.2
0.012
0.002
1
NIL
HORIZONTAL

SLIDER
15
252
187
285
initial-infected
initial-infected
0
count turtles
600.0
1
1
NIL
HORIZONTAL

SLIDER
572
100
744
133
beta
beta
0
1
0.0044
0.0001
1
NIL
HORIZONTAL

CHOOSER
32
44
170
89
model-version
model-version
"M1" "M2" "M3" "M4" "M5"
4

CHOOSER
292
44
430
89
homophily-level
homophily-level
"none" "low" "medium" "high"
0

SLIDER
571
134
743
167
new-treatment-level
new-treatment-level
0
1
0.1
0.001
1
NIL
HORIZONTAL

CHOOSER
291
91
429
136
degree_scenario
degree_scenario
"baseline" "swap23" "swap34" "swap23_34" "swap25"
0

SLIDER
571
168
743
201
baseline-treatment
baseline-treatment
0
1
0.05
0.0001
1
NIL
HORIZONTAL

CHOOSER
571
204
743
249
treatment-scenario
treatment-scenario
"low" "main" "high"
1

SWITCH
423
230
559
263
initial-stagger?
initial-stagger?
0
1
-1000

@#$#@#$#@
## WHAT IS IT?

The model explains the transmission of HCV among syringe-sharers. 

## HOW IT WORKS

The agents transmission mechanism depend on base infection rate (slider) and critical contact which depend on agent's number of syringes and it's risk factor within it's network

## HOW TO USE IT

The global variable consist of: 
1)initial number of HCV cases (seed infection cases): it can be adjusdted for different population.
2)Number of PWID depends on the model setup, the full population consist of both syringe-sharers and non-syringe sharers, but only syringe sharers takes part in trasnsmission in both cases. If we cosidering a setup with syrige-sharers only, we just ensure that number of PWID is the same as the total syringe-sharers.
3) Infection-rate refers to base infection rate (prevalence rate) in the case study of interest e.g we used HCV prevalence rate in Ireland in 2014 in this model.
4) our probability of syringe-sharing among PWID was also set based on a study in the Uk. It can be adjusted for another population
5) The total syringe sharers was computed based on Irish estimate
6) Clearing rate refers to natural clearance/ recovery from HCV infection
7)Rate at which agents who do not clear the infection initiate treatment.
8) Links represents agents interactions in this model, although agents weren't created as link node and the infection do not diffuse through the links but through actual syringe-sharing. This can also be adjusted to see the model outcomes based on varied number of links.
9) Treatment peer-effect is a parameter which suggest the influence of those who are currently on other infected agent
10) The switch was used for debugging to fix errors and abnormality in model behaviour.


## THINGS TO NOTICE
Two major outcomes were used for the model analysis:
1) Annual number of infection cases (it was calibrated and validated against real HCV cases in Ireland). It was also used to compare other heterogeneous model versions.
2)Transmission data which was used to estimate the basic reproduction number.

## THINGS TO TRY

1) use different infection and treatment rates
2) Try different number of links
3) Full population setup vs syringe-sharers only setup
4)Model sensitivity to syringe-sharing probability.

## EXTENDING THE MODEL

Heterogeneity in agents or network can be added and it's impact can be investigated

## NETLOGO FEATURES

The evaluation of treatment outcome was modelled as a daily check for consistency with the transmission processes.

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="01 FULL comparison six beta M1-M5 all homophily 100 seeds" repetitions="1" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="2912" />
    <metric>replicate-id</metric>
    <metric>run-seed</metric>
    <metric>item 0 annual-primary-infections-list</metric>
    <metric>item 1 annual-primary-infections-list</metric>
    <metric>item 2 annual-primary-infections-list</metric>
    <metric>item 3 annual-primary-infections-list</metric>
    <metric>item 4 annual-primary-infections-list</metric>
    <metric>item 5 annual-primary-infections-list</metric>
    <metric>item 6 annual-primary-infections-list</metric>
    <metric>item 7 annual-primary-infections-list</metric>
    <metric>item 0 annual-never-infected-person-years-list</metric>
    <metric>item 1 annual-never-infected-person-years-list</metric>
    <metric>item 2 annual-never-infected-person-years-list</metric>
    <metric>item 3 annual-never-infected-person-years-list</metric>
    <metric>item 4 annual-never-infected-person-years-list</metric>
    <metric>item 5 annual-never-infected-person-years-list</metric>
    <metric>item 6 annual-never-infected-person-years-list</metric>
    <metric>item 7 annual-never-infected-person-years-list</metric>
    <metric>item 0 annual-primary-incidence-rate-list</metric>
    <metric>item 1 annual-primary-incidence-rate-list</metric>
    <metric>item 2 annual-primary-incidence-rate-list</metric>
    <metric>item 3 annual-primary-incidence-rate-list</metric>
    <metric>item 4 annual-primary-incidence-rate-list</metric>
    <metric>item 5 annual-primary-incidence-rate-list</metric>
    <metric>item 6 annual-primary-incidence-rate-list</metric>
    <metric>item 7 annual-primary-incidence-rate-list</metric>
    <metric>item 0 annual-infectious-days-list</metric>
    <metric>item 1 annual-infectious-days-list</metric>
    <metric>item 2 annual-infectious-days-list</metric>
    <metric>item 3 annual-infectious-days-list</metric>
    <metric>item 4 annual-infectious-days-list</metric>
    <metric>item 5 annual-infectious-days-list</metric>
    <metric>item 6 annual-infectious-days-list</metric>
    <metric>item 7 annual-infectious-days-list</metric>
    <metric>item 0 annual-source-transmissions-list</metric>
    <metric>item 1 annual-source-transmissions-list</metric>
    <metric>item 2 annual-source-transmissions-list</metric>
    <metric>item 3 annual-source-transmissions-list</metric>
    <metric>item 4 annual-source-transmissions-list</metric>
    <metric>item 5 annual-source-transmissions-list</metric>
    <metric>item 6 annual-source-transmissions-list</metric>
    <metric>item 7 annual-source-transmissions-list</metric>
    <metric>item 0 annual-transmission-rate-list</metric>
    <metric>item 1 annual-transmission-rate-list</metric>
    <metric>item 2 annual-transmission-rate-list</metric>
    <metric>item 3 annual-transmission-rate-list</metric>
    <metric>item 4 annual-transmission-rate-list</metric>
    <metric>item 5 annual-transmission-rate-list</metric>
    <metric>item 6 annual-transmission-rate-list</metric>
    <metric>item 7 annual-transmission-rate-list</metric>
    <metric>item 0 annual-infectious-person-years-outer-list</metric>
    <metric>item 1 annual-infectious-person-years-outer-list</metric>
    <metric>item 2 annual-infectious-person-years-outer-list</metric>
    <metric>item 3 annual-infectious-person-years-outer-list</metric>
    <metric>item 4 annual-infectious-person-years-outer-list</metric>
    <metric>item 5 annual-infectious-person-years-outer-list</metric>
    <metric>item 6 annual-infectious-person-years-outer-list</metric>
    <metric>item 7 annual-infectious-person-years-outer-list</metric>
    <metric>item 0 annual-infectious-person-years-inner-list</metric>
    <metric>item 1 annual-infectious-person-years-inner-list</metric>
    <metric>item 2 annual-infectious-person-years-inner-list</metric>
    <metric>item 3 annual-infectious-person-years-inner-list</metric>
    <metric>item 4 annual-infectious-person-years-inner-list</metric>
    <metric>item 5 annual-infectious-person-years-inner-list</metric>
    <metric>item 6 annual-infectious-person-years-inner-list</metric>
    <metric>item 7 annual-infectious-person-years-inner-list</metric>
    <metric>item 0 annual-infectious-person-years-core-list</metric>
    <metric>item 1 annual-infectious-person-years-core-list</metric>
    <metric>item 2 annual-infectious-person-years-core-list</metric>
    <metric>item 3 annual-infectious-person-years-core-list</metric>
    <metric>item 4 annual-infectious-person-years-core-list</metric>
    <metric>item 5 annual-infectious-person-years-core-list</metric>
    <metric>item 6 annual-infectious-person-years-core-list</metric>
    <metric>item 7 annual-infectious-person-years-core-list</metric>
    <metric>item 0 annual-source-transmissions-outer-list</metric>
    <metric>item 1 annual-source-transmissions-outer-list</metric>
    <metric>item 2 annual-source-transmissions-outer-list</metric>
    <metric>item 3 annual-source-transmissions-outer-list</metric>
    <metric>item 4 annual-source-transmissions-outer-list</metric>
    <metric>item 5 annual-source-transmissions-outer-list</metric>
    <metric>item 6 annual-source-transmissions-outer-list</metric>
    <metric>item 7 annual-source-transmissions-outer-list</metric>
    <metric>item 0 annual-source-transmissions-inner-list</metric>
    <metric>item 1 annual-source-transmissions-inner-list</metric>
    <metric>item 2 annual-source-transmissions-inner-list</metric>
    <metric>item 3 annual-source-transmissions-inner-list</metric>
    <metric>item 4 annual-source-transmissions-inner-list</metric>
    <metric>item 5 annual-source-transmissions-inner-list</metric>
    <metric>item 6 annual-source-transmissions-inner-list</metric>
    <metric>item 7 annual-source-transmissions-inner-list</metric>
    <metric>item 0 annual-source-transmissions-core-list</metric>
    <metric>item 1 annual-source-transmissions-core-list</metric>
    <metric>item 2 annual-source-transmissions-core-list</metric>
    <metric>item 3 annual-source-transmissions-core-list</metric>
    <metric>item 4 annual-source-transmissions-core-list</metric>
    <metric>item 5 annual-source-transmissions-core-list</metric>
    <metric>item 6 annual-source-transmissions-core-list</metric>
    <metric>item 7 annual-source-transmissions-core-list</metric>
    <metric>item 0 annual-transmission-rate-outer-list</metric>
    <metric>item 1 annual-transmission-rate-outer-list</metric>
    <metric>item 2 annual-transmission-rate-outer-list</metric>
    <metric>item 3 annual-transmission-rate-outer-list</metric>
    <metric>item 4 annual-transmission-rate-outer-list</metric>
    <metric>item 5 annual-transmission-rate-outer-list</metric>
    <metric>item 6 annual-transmission-rate-outer-list</metric>
    <metric>item 7 annual-transmission-rate-outer-list</metric>
    <metric>item 0 annual-transmission-rate-inner-list</metric>
    <metric>item 1 annual-transmission-rate-inner-list</metric>
    <metric>item 2 annual-transmission-rate-inner-list</metric>
    <metric>item 3 annual-transmission-rate-inner-list</metric>
    <metric>item 4 annual-transmission-rate-inner-list</metric>
    <metric>item 5 annual-transmission-rate-inner-list</metric>
    <metric>item 6 annual-transmission-rate-inner-list</metric>
    <metric>item 7 annual-transmission-rate-inner-list</metric>
    <metric>item 0 annual-transmission-rate-core-list</metric>
    <metric>item 1 annual-transmission-rate-core-list</metric>
    <metric>item 2 annual-transmission-rate-core-list</metric>
    <metric>item 3 annual-transmission-rate-core-list</metric>
    <metric>item 4 annual-transmission-rate-core-list</metric>
    <metric>item 5 annual-transmission-rate-core-list</metric>
    <metric>item 6 annual-transmission-rate-core-list</metric>
    <metric>item 7 annual-transmission-rate-core-list</metric>
    <metric>item 0 annual-prevalence-count-list</metric>
    <metric>item 1 annual-prevalence-count-list</metric>
    <metric>item 2 annual-prevalence-count-list</metric>
    <metric>item 3 annual-prevalence-count-list</metric>
    <metric>item 4 annual-prevalence-count-list</metric>
    <metric>item 5 annual-prevalence-count-list</metric>
    <metric>item 6 annual-prevalence-count-list</metric>
    <metric>item 7 annual-prevalence-count-list</metric>
    <metric>item 0 annual-prevalence-rate</metric>
    <metric>item 1 annual-prevalence-rate</metric>
    <metric>item 2 annual-prevalence-rate</metric>
    <metric>item 3 annual-prevalence-rate</metric>
    <metric>item 4 annual-prevalence-rate</metric>
    <metric>item 5 annual-prevalence-rate</metric>
    <metric>item 6 annual-prevalence-rate</metric>
    <metric>item 7 annual-prevalence-rate</metric>
    <metric>item 0 annual-new-infections-list</metric>
    <metric>item 1 annual-new-infections-list</metric>
    <metric>item 2 annual-new-infections-list</metric>
    <metric>item 3 annual-new-infections-list</metric>
    <metric>item 4 annual-new-infections-list</metric>
    <metric>item 5 annual-new-infections-list</metric>
    <metric>item 6 annual-new-infections-list</metric>
    <metric>item 7 annual-new-infections-list</metric>
    <metric>item 0 annual-incidence-rate</metric>
    <metric>item 1 annual-incidence-rate</metric>
    <metric>item 2 annual-incidence-rate</metric>
    <metric>item 3 annual-incidence-rate</metric>
    <metric>item 4 annual-incidence-rate</metric>
    <metric>item 5 annual-incidence-rate</metric>
    <metric>item 6 annual-incidence-rate</metric>
    <metric>item 7 annual-incidence-rate</metric>
    <metric>item 0 annual-new-infections-outer-rate-list</metric>
    <metric>item 1 annual-new-infections-outer-rate-list</metric>
    <metric>item 2 annual-new-infections-outer-rate-list</metric>
    <metric>item 3 annual-new-infections-outer-rate-list</metric>
    <metric>item 4 annual-new-infections-outer-rate-list</metric>
    <metric>item 5 annual-new-infections-outer-rate-list</metric>
    <metric>item 6 annual-new-infections-outer-rate-list</metric>
    <metric>item 7 annual-new-infections-outer-rate-list</metric>
    <metric>item 0 annual-new-infections-inner-rate-list</metric>
    <metric>item 1 annual-new-infections-inner-rate-list</metric>
    <metric>item 2 annual-new-infections-inner-rate-list</metric>
    <metric>item 3 annual-new-infections-inner-rate-list</metric>
    <metric>item 4 annual-new-infections-inner-rate-list</metric>
    <metric>item 5 annual-new-infections-inner-rate-list</metric>
    <metric>item 6 annual-new-infections-inner-rate-list</metric>
    <metric>item 7 annual-new-infections-inner-rate-list</metric>
    <metric>item 0 annual-new-infections-core-rate-list</metric>
    <metric>item 1 annual-new-infections-core-rate-list</metric>
    <metric>item 2 annual-new-infections-core-rate-list</metric>
    <metric>item 3 annual-new-infections-core-rate-list</metric>
    <metric>item 4 annual-new-infections-core-rate-list</metric>
    <metric>item 5 annual-new-infections-core-rate-list</metric>
    <metric>item 6 annual-new-infections-core-rate-list</metric>
    <metric>item 7 annual-new-infections-core-rate-list</metric>
    <metric>item 0 annual-sharing-acts-list</metric>
    <metric>item 1 annual-sharing-acts-list</metric>
    <metric>item 2 annual-sharing-acts-list</metric>
    <metric>item 3 annual-sharing-acts-list</metric>
    <metric>item 4 annual-sharing-acts-list</metric>
    <metric>item 5 annual-sharing-acts-list</metric>
    <metric>item 6 annual-sharing-acts-list</metric>
    <metric>item 7 annual-sharing-acts-list</metric>
    <metric>item 0 annual-susceptible-sharing-acts-list</metric>
    <metric>item 1 annual-susceptible-sharing-acts-list</metric>
    <metric>item 2 annual-susceptible-sharing-acts-list</metric>
    <metric>item 3 annual-susceptible-sharing-acts-list</metric>
    <metric>item 4 annual-susceptible-sharing-acts-list</metric>
    <metric>item 5 annual-susceptible-sharing-acts-list</metric>
    <metric>item 6 annual-susceptible-sharing-acts-list</metric>
    <metric>item 7 annual-susceptible-sharing-acts-list</metric>
    <metric>item 0 annual-infected-source-exposures-list</metric>
    <metric>item 1 annual-infected-source-exposures-list</metric>
    <metric>item 2 annual-infected-source-exposures-list</metric>
    <metric>item 3 annual-infected-source-exposures-list</metric>
    <metric>item 4 annual-infected-source-exposures-list</metric>
    <metric>item 5 annual-infected-source-exposures-list</metric>
    <metric>item 6 annual-infected-source-exposures-list</metric>
    <metric>item 7 annual-infected-source-exposures-list</metric>
    <metric>item 0 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 1 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 2 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 3 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 4 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 5 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 6 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 7 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 0 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 1 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 2 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 3 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 4 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 5 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 6 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 7 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 0 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 1 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 2 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 3 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 4 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 5 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 6 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 7 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 0 mean-secondary-infections-list</metric>
    <metric>item 1 mean-secondary-infections-list</metric>
    <metric>item 2 mean-secondary-infections-list</metric>
    <metric>item 3 mean-secondary-infections-list</metric>
    <metric>item 4 mean-secondary-infections-list</metric>
    <metric>item 5 mean-secondary-infections-list</metric>
    <metric>item 6 mean-secondary-infections-list</metric>
    <metric>item 7 mean-secondary-infections-list</metric>
    <metric>item 0 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 1 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 2 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 3 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 4 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 5 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 6 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 7 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 0 annual-susceptible-person-years-list</metric>
    <metric>item 1 annual-susceptible-person-years-list</metric>
    <metric>item 2 annual-susceptible-person-years-list</metric>
    <metric>item 3 annual-susceptible-person-years-list</metric>
    <metric>item 4 annual-susceptible-person-years-list</metric>
    <metric>item 5 annual-susceptible-person-years-list</metric>
    <metric>item 6 annual-susceptible-person-years-list</metric>
    <metric>item 7 annual-susceptible-person-years-list</metric>
    <metric>item 0 annual-seeded-source-infections-list</metric>
    <metric>item 1 annual-seeded-source-infections-list</metric>
    <metric>item 2 annual-seeded-source-infections-list</metric>
    <metric>item 3 annual-seeded-source-infections-list</metric>
    <metric>item 4 annual-seeded-source-infections-list</metric>
    <metric>item 5 annual-seeded-source-infections-list</metric>
    <metric>item 6 annual-seeded-source-infections-list</metric>
    <metric>item 7 annual-seeded-source-infections-list</metric>
    <metric>item 0 annual-nonseeded-source-infections-list</metric>
    <metric>item 1 annual-nonseeded-source-infections-list</metric>
    <metric>item 2 annual-nonseeded-source-infections-list</metric>
    <metric>item 3 annual-nonseeded-source-infections-list</metric>
    <metric>item 4 annual-nonseeded-source-infections-list</metric>
    <metric>item 5 annual-nonseeded-source-infections-list</metric>
    <metric>item 6 annual-nonseeded-source-infections-list</metric>
    <metric>item 7 annual-nonseeded-source-infections-list</metric>
    <metric>item 0 annual-component-count-list</metric>
    <metric>item 1 annual-component-count-list</metric>
    <metric>item 2 annual-component-count-list</metric>
    <metric>item 3 annual-component-count-list</metric>
    <metric>item 4 annual-component-count-list</metric>
    <metric>item 5 annual-component-count-list</metric>
    <metric>item 6 annual-component-count-list</metric>
    <metric>item 7 annual-component-count-list</metric>
    <metric>item 0 annual-largest-component-size-list</metric>
    <metric>item 1 annual-largest-component-size-list</metric>
    <metric>item 2 annual-largest-component-size-list</metric>
    <metric>item 3 annual-largest-component-size-list</metric>
    <metric>item 4 annual-largest-component-size-list</metric>
    <metric>item 5 annual-largest-component-size-list</metric>
    <metric>item 6 annual-largest-component-size-list</metric>
    <metric>item 7 annual-largest-component-size-list</metric>
    <metric>item 0 annual-pair-component-count-list</metric>
    <metric>item 1 annual-pair-component-count-list</metric>
    <metric>item 2 annual-pair-component-count-list</metric>
    <metric>item 3 annual-pair-component-count-list</metric>
    <metric>item 4 annual-pair-component-count-list</metric>
    <metric>item 5 annual-pair-component-count-list</metric>
    <metric>item 6 annual-pair-component-count-list</metric>
    <metric>item 7 annual-pair-component-count-list</metric>
    <metric>item 0 annual-partnerships-formed-list</metric>
    <metric>item 1 annual-partnerships-formed-list</metric>
    <metric>item 2 annual-partnerships-formed-list</metric>
    <metric>item 3 annual-partnerships-formed-list</metric>
    <metric>item 4 annual-partnerships-formed-list</metric>
    <metric>item 5 annual-partnerships-formed-list</metric>
    <metric>item 6 annual-partnerships-formed-list</metric>
    <metric>item 7 annual-partnerships-formed-list</metric>
    <metric>item 0 annual-partnerships-dissolved-list</metric>
    <metric>item 1 annual-partnerships-dissolved-list</metric>
    <metric>item 2 annual-partnerships-dissolved-list</metric>
    <metric>item 3 annual-partnerships-dissolved-list</metric>
    <metric>item 4 annual-partnerships-dissolved-list</metric>
    <metric>item 5 annual-partnerships-dissolved-list</metric>
    <metric>item 6 annual-partnerships-dissolved-list</metric>
    <metric>item 7 annual-partnerships-dissolved-list</metric>
    <metric>mean-completed-incident-episode-duration-days</metric>
    <metric>active-incident-episode-count-at-end</metric>
    <metric>active-seeded-episode-count-at-end</metric>
    <metric>realised-mean-daily-injections</metric>
    <metric>realised-mean-daily-sterile-syringes</metric>
    <metric>realised-mean-assigned-partnership-duration</metric>
    <metric>assigned-duration-count</metric>
    <metric>share-30-day-rate</metric>
    <metric>mean-secondary-infections-two-year-cohort</metric>
    <metric>mean-secondary-infections-two-year-seeded-year0</metric>
    <metric>mean-secondary-infections-two-year-incident</metric>
    <metric>eligible-two-year-seeded-episodes</metric>
    <metric>eligible-two-year-incident-episodes</metric>
    <metric>mean-secondary-infections-incident-censored-at-year8</metric>
    <metric>count-outer-agents</metric>
    <metric>count-inner-agents</metric>
    <metric>count-core-agents</metric>
    <metric>mean-degree-outer</metric>
    <metric>mean-degree-inner</metric>
    <metric>mean-degree-core</metric>
    <metric>count-oo-links</metric>
    <metric>count-ii-links</metric>
    <metric>count-cc-links</metric>
    <metric>count-cross-links</metric>
    <metric>proportion-oo-links</metric>
    <metric>proportion-ii-links</metric>
    <metric>proportion-cc-links</metric>
    <metric>proportion-cross-links</metric>
    <metric>outer-share-of-agents</metric>
    <metric>inner-share-of-agents</metric>
    <metric>core-share-of-agents</metric>
    <metric>outer-share-of-degree</metric>
    <metric>inner-share-of-degree</metric>
    <metric>core-share-of-degree</metric>
    <metric>prevalence-outer</metric>
    <metric>prevalence-inner</metric>
    <metric>prevalence-core</metric>
    <metric>incident-infections-outer</metric>
    <metric>incident-infections-inner</metric>
    <metric>incident-infections-core</metric>
    <metric>length completed-incident-episode-duration-days-list</metric>
    <metric>length completed-seeded-observation-duration-days-list</metric>
    <metric>verify-treatment-schedule</metric>
    <metric>verify-daily-treatment-probabilities</metric>
    <metric>verify-partnership-accounting-error</metric>
    <metric>verify-maximum-link-accounting-error</metric>
    <metric>verify-infected-reception-partition-error</metric>
    <metric>verify-annual-reception-partition-error</metric>
    <enumeratedValueSet variable="initial-infected">
      <value value="600" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-lambda">
      <value value="3" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-min-years">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-max-years">
      <value value="6" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="model-version">
      <value value="&quot;M1&quot;" />
      <value value="&quot;M2&quot;" />
      <value value="&quot;M3&quot;" />
      <value value="&quot;M4&quot;" />
      <value value="&quot;M5&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="homophily-level">
      <value value="&quot;none&quot;" />
      <value value="&quot;low&quot;" />
      <value value="&quot;medium&quot;" />
      <value value="&quot;high&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.0044" />
      <value value="0.01" />
      <value value="0.02" />
      <value value="0.05" />
      <value value="0.1" />
      <value value="0.2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-stagger?">
      <value value="true" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="replicate-id">
      <value value="1" />
      <value value="2" />
      <value value="3" />
      <value value="4" />
      <value value="5" />
      <value value="6" />
      <value value="7" />
      <value value="8" />
      <value value="9" />
      <value value="10" />
      <value value="11" />
      <value value="12" />
      <value value="13" />
      <value value="14" />
      <value value="15" />
      <value value="16" />
      <value value="17" />
      <value value="18" />
      <value value="19" />
      <value value="20" />
      <value value="21" />
      <value value="22" />
      <value value="23" />
      <value value="24" />
      <value value="25" />
      <value value="26" />
      <value value="27" />
      <value value="28" />
      <value value="29" />
      <value value="30" />
      <value value="31" />
      <value value="32" />
      <value value="33" />
      <value value="34" />
      <value value="35" />
      <value value="36" />
      <value value="37" />
      <value value="38" />
      <value value="39" />
      <value value="40" />
      <value value="41" />
      <value value="42" />
      <value value="43" />
      <value value="44" />
      <value value="45" />
      <value value="46" />
      <value value="47" />
      <value value="48" />
      <value value="49" />
      <value value="50" />
      <value value="51" />
      <value value="52" />
      <value value="53" />
      <value value="54" />
      <value value="55" />
      <value value="56" />
      <value value="57" />
      <value value="58" />
      <value value="59" />
      <value value="60" />
      <value value="61" />
      <value value="62" />
      <value value="63" />
      <value value="64" />
      <value value="65" />
      <value value="66" />
      <value value="67" />
      <value value="68" />
      <value value="69" />
      <value value="70" />
      <value value="71" />
      <value value="72" />
      <value value="73" />
      <value value="74" />
      <value value="75" />
      <value value="76" />
      <value value="77" />
      <value value="78" />
      <value value="79" />
      <value value="80" />
      <value value="81" />
      <value value="82" />
      <value value="83" />
      <value value="84" />
      <value value="85" />
      <value value="86" />
      <value value="87" />
      <value value="88" />
      <value value="89" />
      <value value="90" />
      <value value="91" />
      <value value="92" />
      <value value="93" />
      <value value="94" />
      <value value="95" />
      <value value="96" />
      <value value="97" />
      <value value="98" />
      <value value="99" />
      <value value="100" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="baseline-treatment">
      <value value="0.05" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="new-treatment-level">
      <value value="0.1" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="degree_scenario">
      <value value="&quot;baseline&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="correlated-sharing?">
      <value value="false" />
    </enumeratedValueSet>
  </experiment>
  <experiment name="TREATMENT SENSITIVITY low main high M1 M2 M3 M4 M5" repetitions="1" runMetricsEveryStep="false">
    <setup>setup-treatment-sensitivity</setup>
    <go>go</go>
    <timeLimit steps="2912" />
    <metric>treatment-scenario</metric>
    <metric>baseline-treatment</metric>
    <metric>new-treatment-level</metric>
    <metric>verify-treatment-schedule</metric>
    <metric>verify-daily-treatment-probabilities</metric>
    <metric>replicate-id</metric>
    <metric>run-seed</metric>
    <metric>item 0 annual-primary-infections-list</metric>
    <metric>item 1 annual-primary-infections-list</metric>
    <metric>item 2 annual-primary-infections-list</metric>
    <metric>item 3 annual-primary-infections-list</metric>
    <metric>item 4 annual-primary-infections-list</metric>
    <metric>item 5 annual-primary-infections-list</metric>
    <metric>item 6 annual-primary-infections-list</metric>
    <metric>item 7 annual-primary-infections-list</metric>
    <metric>item 0 annual-never-infected-person-years-list</metric>
    <metric>item 1 annual-never-infected-person-years-list</metric>
    <metric>item 2 annual-never-infected-person-years-list</metric>
    <metric>item 3 annual-never-infected-person-years-list</metric>
    <metric>item 4 annual-never-infected-person-years-list</metric>
    <metric>item 5 annual-never-infected-person-years-list</metric>
    <metric>item 6 annual-never-infected-person-years-list</metric>
    <metric>item 7 annual-never-infected-person-years-list</metric>
    <metric>item 0 annual-primary-incidence-rate-list</metric>
    <metric>item 1 annual-primary-incidence-rate-list</metric>
    <metric>item 2 annual-primary-incidence-rate-list</metric>
    <metric>item 3 annual-primary-incidence-rate-list</metric>
    <metric>item 4 annual-primary-incidence-rate-list</metric>
    <metric>item 5 annual-primary-incidence-rate-list</metric>
    <metric>item 6 annual-primary-incidence-rate-list</metric>
    <metric>item 7 annual-primary-incidence-rate-list</metric>
    <metric>item 0 annual-infectious-days-list</metric>
    <metric>item 1 annual-infectious-days-list</metric>
    <metric>item 2 annual-infectious-days-list</metric>
    <metric>item 3 annual-infectious-days-list</metric>
    <metric>item 4 annual-infectious-days-list</metric>
    <metric>item 5 annual-infectious-days-list</metric>
    <metric>item 6 annual-infectious-days-list</metric>
    <metric>item 7 annual-infectious-days-list</metric>
    <metric>item 0 annual-source-transmissions-list</metric>
    <metric>item 1 annual-source-transmissions-list</metric>
    <metric>item 2 annual-source-transmissions-list</metric>
    <metric>item 3 annual-source-transmissions-list</metric>
    <metric>item 4 annual-source-transmissions-list</metric>
    <metric>item 5 annual-source-transmissions-list</metric>
    <metric>item 6 annual-source-transmissions-list</metric>
    <metric>item 7 annual-source-transmissions-list</metric>
    <metric>item 0 annual-transmission-rate-list</metric>
    <metric>item 1 annual-transmission-rate-list</metric>
    <metric>item 2 annual-transmission-rate-list</metric>
    <metric>item 3 annual-transmission-rate-list</metric>
    <metric>item 4 annual-transmission-rate-list</metric>
    <metric>item 5 annual-transmission-rate-list</metric>
    <metric>item 6 annual-transmission-rate-list</metric>
    <metric>item 7 annual-transmission-rate-list</metric>
    <metric>item 0 annual-infectious-person-years-outer-list</metric>
    <metric>item 1 annual-infectious-person-years-outer-list</metric>
    <metric>item 2 annual-infectious-person-years-outer-list</metric>
    <metric>item 3 annual-infectious-person-years-outer-list</metric>
    <metric>item 4 annual-infectious-person-years-outer-list</metric>
    <metric>item 5 annual-infectious-person-years-outer-list</metric>
    <metric>item 6 annual-infectious-person-years-outer-list</metric>
    <metric>item 7 annual-infectious-person-years-outer-list</metric>
    <metric>item 0 annual-infectious-person-years-inner-list</metric>
    <metric>item 1 annual-infectious-person-years-inner-list</metric>
    <metric>item 2 annual-infectious-person-years-inner-list</metric>
    <metric>item 3 annual-infectious-person-years-inner-list</metric>
    <metric>item 4 annual-infectious-person-years-inner-list</metric>
    <metric>item 5 annual-infectious-person-years-inner-list</metric>
    <metric>item 6 annual-infectious-person-years-inner-list</metric>
    <metric>item 7 annual-infectious-person-years-inner-list</metric>
    <metric>item 0 annual-infectious-person-years-core-list</metric>
    <metric>item 1 annual-infectious-person-years-core-list</metric>
    <metric>item 2 annual-infectious-person-years-core-list</metric>
    <metric>item 3 annual-infectious-person-years-core-list</metric>
    <metric>item 4 annual-infectious-person-years-core-list</metric>
    <metric>item 5 annual-infectious-person-years-core-list</metric>
    <metric>item 6 annual-infectious-person-years-core-list</metric>
    <metric>item 7 annual-infectious-person-years-core-list</metric>
    <metric>item 0 annual-source-transmissions-outer-list</metric>
    <metric>item 1 annual-source-transmissions-outer-list</metric>
    <metric>item 2 annual-source-transmissions-outer-list</metric>
    <metric>item 3 annual-source-transmissions-outer-list</metric>
    <metric>item 4 annual-source-transmissions-outer-list</metric>
    <metric>item 5 annual-source-transmissions-outer-list</metric>
    <metric>item 6 annual-source-transmissions-outer-list</metric>
    <metric>item 7 annual-source-transmissions-outer-list</metric>
    <metric>item 0 annual-source-transmissions-inner-list</metric>
    <metric>item 1 annual-source-transmissions-inner-list</metric>
    <metric>item 2 annual-source-transmissions-inner-list</metric>
    <metric>item 3 annual-source-transmissions-inner-list</metric>
    <metric>item 4 annual-source-transmissions-inner-list</metric>
    <metric>item 5 annual-source-transmissions-inner-list</metric>
    <metric>item 6 annual-source-transmissions-inner-list</metric>
    <metric>item 7 annual-source-transmissions-inner-list</metric>
    <metric>item 0 annual-source-transmissions-core-list</metric>
    <metric>item 1 annual-source-transmissions-core-list</metric>
    <metric>item 2 annual-source-transmissions-core-list</metric>
    <metric>item 3 annual-source-transmissions-core-list</metric>
    <metric>item 4 annual-source-transmissions-core-list</metric>
    <metric>item 5 annual-source-transmissions-core-list</metric>
    <metric>item 6 annual-source-transmissions-core-list</metric>
    <metric>item 7 annual-source-transmissions-core-list</metric>
    <metric>item 0 annual-transmission-rate-outer-list</metric>
    <metric>item 1 annual-transmission-rate-outer-list</metric>
    <metric>item 2 annual-transmission-rate-outer-list</metric>
    <metric>item 3 annual-transmission-rate-outer-list</metric>
    <metric>item 4 annual-transmission-rate-outer-list</metric>
    <metric>item 5 annual-transmission-rate-outer-list</metric>
    <metric>item 6 annual-transmission-rate-outer-list</metric>
    <metric>item 7 annual-transmission-rate-outer-list</metric>
    <metric>item 0 annual-transmission-rate-inner-list</metric>
    <metric>item 1 annual-transmission-rate-inner-list</metric>
    <metric>item 2 annual-transmission-rate-inner-list</metric>
    <metric>item 3 annual-transmission-rate-inner-list</metric>
    <metric>item 4 annual-transmission-rate-inner-list</metric>
    <metric>item 5 annual-transmission-rate-inner-list</metric>
    <metric>item 6 annual-transmission-rate-inner-list</metric>
    <metric>item 7 annual-transmission-rate-inner-list</metric>
    <metric>item 0 annual-transmission-rate-core-list</metric>
    <metric>item 1 annual-transmission-rate-core-list</metric>
    <metric>item 2 annual-transmission-rate-core-list</metric>
    <metric>item 3 annual-transmission-rate-core-list</metric>
    <metric>item 4 annual-transmission-rate-core-list</metric>
    <metric>item 5 annual-transmission-rate-core-list</metric>
    <metric>item 6 annual-transmission-rate-core-list</metric>
    <metric>item 7 annual-transmission-rate-core-list</metric>
    <metric>item 0 annual-prevalence-count-list</metric>
    <metric>item 1 annual-prevalence-count-list</metric>
    <metric>item 2 annual-prevalence-count-list</metric>
    <metric>item 3 annual-prevalence-count-list</metric>
    <metric>item 4 annual-prevalence-count-list</metric>
    <metric>item 5 annual-prevalence-count-list</metric>
    <metric>item 6 annual-prevalence-count-list</metric>
    <metric>item 7 annual-prevalence-count-list</metric>
    <metric>item 0 annual-prevalence-rate</metric>
    <metric>item 1 annual-prevalence-rate</metric>
    <metric>item 2 annual-prevalence-rate</metric>
    <metric>item 3 annual-prevalence-rate</metric>
    <metric>item 4 annual-prevalence-rate</metric>
    <metric>item 5 annual-prevalence-rate</metric>
    <metric>item 6 annual-prevalence-rate</metric>
    <metric>item 7 annual-prevalence-rate</metric>
    <metric>item 0 annual-new-infections-list</metric>
    <metric>item 1 annual-new-infections-list</metric>
    <metric>item 2 annual-new-infections-list</metric>
    <metric>item 3 annual-new-infections-list</metric>
    <metric>item 4 annual-new-infections-list</metric>
    <metric>item 5 annual-new-infections-list</metric>
    <metric>item 6 annual-new-infections-list</metric>
    <metric>item 7 annual-new-infections-list</metric>
    <metric>item 0 annual-incidence-rate</metric>
    <metric>item 1 annual-incidence-rate</metric>
    <metric>item 2 annual-incidence-rate</metric>
    <metric>item 3 annual-incidence-rate</metric>
    <metric>item 4 annual-incidence-rate</metric>
    <metric>item 5 annual-incidence-rate</metric>
    <metric>item 6 annual-incidence-rate</metric>
    <metric>item 7 annual-incidence-rate</metric>
    <metric>item 0 annual-new-infections-outer-rate-list</metric>
    <metric>item 1 annual-new-infections-outer-rate-list</metric>
    <metric>item 2 annual-new-infections-outer-rate-list</metric>
    <metric>item 3 annual-new-infections-outer-rate-list</metric>
    <metric>item 4 annual-new-infections-outer-rate-list</metric>
    <metric>item 5 annual-new-infections-outer-rate-list</metric>
    <metric>item 6 annual-new-infections-outer-rate-list</metric>
    <metric>item 7 annual-new-infections-outer-rate-list</metric>
    <metric>item 0 annual-new-infections-inner-rate-list</metric>
    <metric>item 1 annual-new-infections-inner-rate-list</metric>
    <metric>item 2 annual-new-infections-inner-rate-list</metric>
    <metric>item 3 annual-new-infections-inner-rate-list</metric>
    <metric>item 4 annual-new-infections-inner-rate-list</metric>
    <metric>item 5 annual-new-infections-inner-rate-list</metric>
    <metric>item 6 annual-new-infections-inner-rate-list</metric>
    <metric>item 7 annual-new-infections-inner-rate-list</metric>
    <metric>item 0 annual-new-infections-core-rate-list</metric>
    <metric>item 1 annual-new-infections-core-rate-list</metric>
    <metric>item 2 annual-new-infections-core-rate-list</metric>
    <metric>item 3 annual-new-infections-core-rate-list</metric>
    <metric>item 4 annual-new-infections-core-rate-list</metric>
    <metric>item 5 annual-new-infections-core-rate-list</metric>
    <metric>item 6 annual-new-infections-core-rate-list</metric>
    <metric>item 7 annual-new-infections-core-rate-list</metric>
    <metric>item 0 annual-sharing-acts-list</metric>
    <metric>item 1 annual-sharing-acts-list</metric>
    <metric>item 2 annual-sharing-acts-list</metric>
    <metric>item 3 annual-sharing-acts-list</metric>
    <metric>item 4 annual-sharing-acts-list</metric>
    <metric>item 5 annual-sharing-acts-list</metric>
    <metric>item 6 annual-sharing-acts-list</metric>
    <metric>item 7 annual-sharing-acts-list</metric>
    <metric>item 0 annual-susceptible-sharing-acts-list</metric>
    <metric>item 1 annual-susceptible-sharing-acts-list</metric>
    <metric>item 2 annual-susceptible-sharing-acts-list</metric>
    <metric>item 3 annual-susceptible-sharing-acts-list</metric>
    <metric>item 4 annual-susceptible-sharing-acts-list</metric>
    <metric>item 5 annual-susceptible-sharing-acts-list</metric>
    <metric>item 6 annual-susceptible-sharing-acts-list</metric>
    <metric>item 7 annual-susceptible-sharing-acts-list</metric>
    <metric>item 0 annual-infected-source-exposures-list</metric>
    <metric>item 1 annual-infected-source-exposures-list</metric>
    <metric>item 2 annual-infected-source-exposures-list</metric>
    <metric>item 3 annual-infected-source-exposures-list</metric>
    <metric>item 4 annual-infected-source-exposures-list</metric>
    <metric>item 5 annual-infected-source-exposures-list</metric>
    <metric>item 6 annual-infected-source-exposures-list</metric>
    <metric>item 7 annual-infected-source-exposures-list</metric>
    <metric>item 0 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 1 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 2 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 3 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 4 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 5 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 6 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 7 annual-infected-source-exposures-outer-rate-list</metric>
    <metric>item 0 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 1 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 2 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 3 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 4 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 5 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 6 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 7 annual-infected-source-exposures-inner-rate-list</metric>
    <metric>item 0 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 1 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 2 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 3 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 4 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 5 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 6 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 7 annual-infected-source-exposures-core-rate-list</metric>
    <metric>item 0 mean-secondary-infections-list</metric>
    <metric>item 1 mean-secondary-infections-list</metric>
    <metric>item 2 mean-secondary-infections-list</metric>
    <metric>item 3 mean-secondary-infections-list</metric>
    <metric>item 4 mean-secondary-infections-list</metric>
    <metric>item 5 mean-secondary-infections-list</metric>
    <metric>item 6 mean-secondary-infections-list</metric>
    <metric>item 7 mean-secondary-infections-list</metric>
    <metric>item 0 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 1 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 2 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 3 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 4 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 5 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 6 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 7 mean-secondary-infections-excluding-recent-list</metric>
    <metric>item 0 annual-susceptible-person-years-list</metric>
    <metric>item 1 annual-susceptible-person-years-list</metric>
    <metric>item 2 annual-susceptible-person-years-list</metric>
    <metric>item 3 annual-susceptible-person-years-list</metric>
    <metric>item 4 annual-susceptible-person-years-list</metric>
    <metric>item 5 annual-susceptible-person-years-list</metric>
    <metric>item 6 annual-susceptible-person-years-list</metric>
    <metric>item 7 annual-susceptible-person-years-list</metric>
    <metric>item 0 annual-seeded-source-infections-list</metric>
    <metric>item 1 annual-seeded-source-infections-list</metric>
    <metric>item 2 annual-seeded-source-infections-list</metric>
    <metric>item 3 annual-seeded-source-infections-list</metric>
    <metric>item 4 annual-seeded-source-infections-list</metric>
    <metric>item 5 annual-seeded-source-infections-list</metric>
    <metric>item 6 annual-seeded-source-infections-list</metric>
    <metric>item 7 annual-seeded-source-infections-list</metric>
    <metric>item 0 annual-nonseeded-source-infections-list</metric>
    <metric>item 1 annual-nonseeded-source-infections-list</metric>
    <metric>item 2 annual-nonseeded-source-infections-list</metric>
    <metric>item 3 annual-nonseeded-source-infections-list</metric>
    <metric>item 4 annual-nonseeded-source-infections-list</metric>
    <metric>item 5 annual-nonseeded-source-infections-list</metric>
    <metric>item 6 annual-nonseeded-source-infections-list</metric>
    <metric>item 7 annual-nonseeded-source-infections-list</metric>
    <metric>item 0 annual-component-count-list</metric>
    <metric>item 1 annual-component-count-list</metric>
    <metric>item 2 annual-component-count-list</metric>
    <metric>item 3 annual-component-count-list</metric>
    <metric>item 4 annual-component-count-list</metric>
    <metric>item 5 annual-component-count-list</metric>
    <metric>item 6 annual-component-count-list</metric>
    <metric>item 7 annual-component-count-list</metric>
    <metric>item 0 annual-largest-component-size-list</metric>
    <metric>item 1 annual-largest-component-size-list</metric>
    <metric>item 2 annual-largest-component-size-list</metric>
    <metric>item 3 annual-largest-component-size-list</metric>
    <metric>item 4 annual-largest-component-size-list</metric>
    <metric>item 5 annual-largest-component-size-list</metric>
    <metric>item 6 annual-largest-component-size-list</metric>
    <metric>item 7 annual-largest-component-size-list</metric>
    <metric>item 0 annual-pair-component-count-list</metric>
    <metric>item 1 annual-pair-component-count-list</metric>
    <metric>item 2 annual-pair-component-count-list</metric>
    <metric>item 3 annual-pair-component-count-list</metric>
    <metric>item 4 annual-pair-component-count-list</metric>
    <metric>item 5 annual-pair-component-count-list</metric>
    <metric>item 6 annual-pair-component-count-list</metric>
    <metric>item 7 annual-pair-component-count-list</metric>
    <metric>item 0 annual-partnerships-formed-list</metric>
    <metric>item 1 annual-partnerships-formed-list</metric>
    <metric>item 2 annual-partnerships-formed-list</metric>
    <metric>item 3 annual-partnerships-formed-list</metric>
    <metric>item 4 annual-partnerships-formed-list</metric>
    <metric>item 5 annual-partnerships-formed-list</metric>
    <metric>item 6 annual-partnerships-formed-list</metric>
    <metric>item 7 annual-partnerships-formed-list</metric>
    <metric>item 0 annual-partnerships-dissolved-list</metric>
    <metric>item 1 annual-partnerships-dissolved-list</metric>
    <metric>item 2 annual-partnerships-dissolved-list</metric>
    <metric>item 3 annual-partnerships-dissolved-list</metric>
    <metric>item 4 annual-partnerships-dissolved-list</metric>
    <metric>item 5 annual-partnerships-dissolved-list</metric>
    <metric>item 6 annual-partnerships-dissolved-list</metric>
    <metric>item 7 annual-partnerships-dissolved-list</metric>
    <metric>mean-completed-incident-episode-duration-days</metric>
    <metric>active-incident-episode-count-at-end</metric>
    <metric>active-seeded-episode-count-at-end</metric>
    <metric>realised-mean-daily-injections</metric>
    <metric>realised-mean-daily-sterile-syringes</metric>
    <metric>realised-mean-assigned-partnership-duration</metric>
    <metric>assigned-duration-count</metric>
    <metric>share-30-day-rate</metric>
    <metric>mean-secondary-infections-two-year-cohort</metric>
    <metric>mean-secondary-infections-two-year-seeded-year0</metric>
    <metric>mean-secondary-infections-two-year-incident</metric>
    <metric>eligible-two-year-seeded-episodes</metric>
    <metric>eligible-two-year-incident-episodes</metric>
    <metric>mean-secondary-infections-incident-censored-at-year8</metric>
    <metric>count-outer-agents</metric>
    <metric>count-inner-agents</metric>
    <metric>count-core-agents</metric>
    <metric>mean-degree-outer</metric>
    <metric>mean-degree-inner</metric>
    <metric>mean-degree-core</metric>
    <metric>count-oo-links</metric>
    <metric>count-ii-links</metric>
    <metric>count-cc-links</metric>
    <metric>count-cross-links</metric>
    <metric>proportion-oo-links</metric>
    <metric>proportion-ii-links</metric>
    <metric>proportion-cc-links</metric>
    <metric>proportion-cross-links</metric>
    <metric>outer-share-of-agents</metric>
    <metric>inner-share-of-agents</metric>
    <metric>core-share-of-agents</metric>
    <metric>outer-share-of-degree</metric>
    <metric>inner-share-of-degree</metric>
    <metric>core-share-of-degree</metric>
    <metric>prevalence-outer</metric>
    <metric>prevalence-inner</metric>
    <metric>prevalence-core</metric>
    <metric>incident-infections-outer</metric>
    <metric>incident-infections-inner</metric>
    <metric>incident-infections-core</metric>
    <metric>run-seed</metric>
    <metric>length completed-incident-episode-duration-days-list</metric>
    <metric>length completed-seeded-observation-duration-days-list</metric>
    <metric>verify-treatment-schedule</metric>
    <metric>verify-daily-treatment-probabilities</metric>
    <metric>verify-partnership-accounting-error</metric>
    <metric>verify-maximum-link-accounting-error</metric>
    <metric>verify-infected-reception-partition-error</metric>
    <metric>verify-annual-reception-partition-error</metric>
    <enumeratedValueSet variable="initial-infected">
      <value value="600" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-lambda">
      <value value="3" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-min-years">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-max-years">
      <value value="6" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="degree_scenario">
      <value value="&quot;baseline&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="model-version">
      <value value="&quot;M1&quot;" />
      <value value="&quot;M2&quot;" />
      <value value="&quot;M3&quot;" />
      <value value="&quot;M4&quot;" />
      <value value="&quot;M5&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="homophily-level">
      <value value="&quot;none&quot;" />
      <value value="&quot;low&quot;" />
      <value value="&quot;medium&quot;" />
      <value value="&quot;high&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.1" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-stagger?">
      <value value="true" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="replicate-id">
      <value value="1" />
      <value value="2" />
      <value value="3" />
      <value value="4" />
      <value value="5" />
      <value value="6" />
      <value value="7" />
      <value value="8" />
      <value value="9" />
      <value value="10" />
      <value value="11" />
      <value value="12" />
      <value value="13" />
      <value value="14" />
      <value value="15" />
      <value value="16" />
      <value value="17" />
      <value value="18" />
      <value value="19" />
      <value value="20" />
      <value value="21" />
      <value value="22" />
      <value value="23" />
      <value value="24" />
      <value value="25" />
      <value value="26" />
      <value value="27" />
      <value value="28" />
      <value value="29" />
      <value value="30" />
      <value value="31" />
      <value value="32" />
      <value value="33" />
      <value value="34" />
      <value value="35" />
      <value value="36" />
      <value value="37" />
      <value value="38" />
      <value value="39" />
      <value value="40" />
      <value value="41" />
      <value value="42" />
      <value value="43" />
      <value value="44" />
      <value value="45" />
      <value value="46" />
      <value value="47" />
      <value value="48" />
      <value value="49" />
      <value value="50" />
      <value value="51" />
      <value value="52" />
      <value value="53" />
      <value value="54" />
      <value value="55" />
      <value value="56" />
      <value value="57" />
      <value value="58" />
      <value value="59" />
      <value value="60" />
      <value value="61" />
      <value value="62" />
      <value value="63" />
      <value value="64" />
      <value value="65" />
      <value value="66" />
      <value value="67" />
      <value value="68" />
      <value value="69" />
      <value value="70" />
      <value value="71" />
      <value value="72" />
      <value value="73" />
      <value value="74" />
      <value value="75" />
      <value value="76" />
      <value value="77" />
      <value value="78" />
      <value value="79" />
      <value value="80" />
      <value value="81" />
      <value value="82" />
      <value value="83" />
      <value value="84" />
      <value value="85" />
      <value value="86" />
      <value value="87" />
      <value value="88" />
      <value value="89" />
      <value value="90" />
      <value value="91" />
      <value value="92" />
      <value value="93" />
      <value value="94" />
      <value value="95" />
      <value value="96" />
      <value value="97" />
      <value value="98" />
      <value value="99" />
      <value value="100" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="treatment-scenario">
      <value value="&quot;low&quot;" />
      <value value="&quot;main&quot;" />
      <value value="&quot;high&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="correlated-sharing?">
      <value value="false" />
    </enumeratedValueSet>
  </experiment>
  <experiment name="CORRELATED SHARING EXPERIMENT" repetitions="1" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="2912" />
    <metric>annual-prevalence-rate</metric>
    <metric>annual-prevalence-count-list</metric>
    <metric>annual-primary-incidence-rate-list</metric>
    <metric>annual-primary-infections-list</metric>
    <metric>annual-never-infected-person-years-list</metric>
    <metric>annual-incidence-rate</metric>
    <metric>annual-new-infections-list</metric>
    <metric>annual-sharing-acts-list</metric>
    <metric>annual-infected-source-exposures-list</metric>
    <metric>run-seed</metric>
    <metric>current-treatment-rate</metric>
    <metric>annual-source-transmissions-list</metric>
    <metric>annual-never-infected-person-years-list</metric>
    <steppedValueSet variable="replicate-id" first="1" step="1" last="100" />
    <enumeratedValueSet variable="model-version">
      <value value="&quot;M4&quot;" />
      <value value="&quot;M5&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="homophily-level">
      <value value="&quot;none&quot;" />
      <value value="&quot;low&quot;" />
      <value value="&quot;medium&quot;" />
      <value value="&quot;high&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="correlated-sharing?">
      <value value="false" />
      <value value="true" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-stagger?">
      <value value="true" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.1" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-infected">
      <value value="600" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="baseline-treatment">
      <value value="0.05" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="new-treatment-level">
      <value value="0.1" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-lambda">
      <value value="3" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-min-years">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-max-years">
      <value value="6" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="degree_scenario">
      <value value="&quot;baseline&quot;" />
    </enumeratedValueSet>
  </experiment>
  <experiment name="05 Top 20 percent exposure rank" repetitions="1" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="2912" />
    <exitCondition>ticks &gt;= 2912</exitCondition>
    <metric>replicate-id</metric>
    <metric>run-seed</metric>
    <metric>mechanism-core-population-fraction</metric>
    <metric>mechanism-top20-core-enrichment</metric>
    <metric>mechanism-top20-core-infected-joint-reception-fraction</metric>
    <metric>mechanism-top20-core-fraction</metric>
    <metric>mechanism-top20-core-exposure-fraction</metric>
    <metric>mechanism-top20-while-infected-fraction</metric>
    <metric>mechanism-top20-while-nonsusceptible-fraction</metric>
    <metric>mechanism-top20-core-while-infected-fraction</metric>
    <metric>mechanism-top20-end-infected-fraction</metric>
    <metric>mechanism-top20-agent-rows</metric>
    <steppedValueSet variable="replicate-id" first="1" step="1" last="100" />
    <enumeratedValueSet variable="initial-infected">
      <value value="600" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-lambda">
      <value value="3" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-min-years">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-max-years">
      <value value="6" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="baseline-treatment">
      <value value="0.05" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="new-treatment-level">
      <value value="0.1" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="model-version">
      <value value="&quot;M3&quot;" />
      <value value="&quot;M4&quot;" />
      <value value="&quot;M5&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="homophily-level">
      <value value="&quot;none&quot;" />
      <value value="&quot;high&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-stagger?">
      <value value="true" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.1" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="degree_scenario">
      <value value="&quot;baseline&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="correlated-sharing?">
      <value value="false" />
    </enumeratedValueSet>
  </experiment>
  <experiment name="RUN STABILITY M1 main beta 0.10 1000 seeds" repetitions="1" runMetricsEveryStep="false">
    <setup>setup-treatment-sensitivity</setup>
    <go>go</go>
    <timeLimit steps="2912" />
    <metric>run-seed</metric>
    <metric>baseline-treatment</metric>
    <metric>new-treatment-level</metric>
    <metric>item 7 annual-prevalence-count-list</metric>
    <metric>item 7 annual-prevalence-rate</metric>
    <metric>item 7 annual-primary-incidence-rate-list</metric>
    <metric>count sharers with [chronic?]</metric>
    <enumeratedValueSet variable="initial-infected">
      <value value="600" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-lambda">
      <value value="3" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-min-years">
      <value value="2" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="duration-max-years">
      <value value="6" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="degree_scenario">
      <value value="&quot;baseline&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="model-version">
      <value value="&quot;M1&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="homophily-level">
      <value value="&quot;none&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.1" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="initial-stagger?">
      <value value="true" />
    </enumeratedValueSet>
    <steppedValueSet variable="replicate-id" first="1" step="1" last="1000" />
    <enumeratedValueSet variable="treatment-scenario">
      <value value="&quot;main&quot;" />
    </enumeratedValueSet>
    <enumeratedValueSet variable="correlated-sharing?">
      <value value="false" />
    </enumeratedValueSet>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
