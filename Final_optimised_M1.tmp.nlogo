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
  annual-infected-source-exposures
  annual-susceptible-sharing-acts
  annual-new-infections-list
  annual-prevalence-count-list
  annual-sharing-acts-list
  annual-susceptible-sharing-acts-list
  annual-infected-source-exposures-list
  partnerships-formed
  partnerships-dissolved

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
  secondary-infections
  incident-infection?
]


links-own [
  partner-duration
]





;; global setup
to setup
  clear-all
  set population-size pop-size
  set day 1
  set week 1
  set year 1
  set partnerships-formed 0
  set partnerships-dissolved 0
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
  set annual-sharing-acts 0
  set annual-infected-source-exposures 0
  set annual-susceptible-sharing-acts 0
  set annual-prevalence 0

  setup-sharers

  reset-ticks
  seed-infection


end








to setup-sharers
  create-sharers population-size [
    set shape "person"
    setxy random-xcor random-ycor
    set target-degree draw-degree ;; reported
    set injection-partners []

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
    set infection-start-tick -1
    set secondary-infections 0
  ]

  create-persistent-partnerships
  update-injection-partner-lists
  report-network-summary
end



to-report draw-degree

  let r random-float 1

  ;; --------------------------------------------------
  ;; Baseline
  ;; 50, 30, 15, 3, 2
  ;; --------------------------------------------------
  if degree-scenario = "baseline" [
    if r < 0.50 [ report 1 ]
    if r < 0.80 [ report 2 ]
    if r < 0.95 [ report 3 ]
    if r < 0.98 [ report 4 ]
    report 5
  ]

  ;; --------------------------------------------------
  ;; Sensitivity 1
  ;; 50, 15, 30, 3, 2
  ;; --------------------------------------------------
  if degree-scenario = "swap-2-3" [
    if r < 0.50 [ report 1 ]
    if r < 0.65 [ report 2 ]
    if r < 0.95 [ report 3 ]
    if r < 0.98 [ report 4 ]
    report 5
  ]

  ;; --------------------------------------------------
  ;; Sensitivity 2
  ;; 50, 15, 3, 30, 2
  ;; --------------------------------------------------
  if degree-scenario = "degree2-low15" [
    if r < 0.50 [ report 1 ]
    if r < 0.65 [ report 2 ]
    if r < 0.68 [ report 3 ]
    if r < 0.98 [ report 4 ]
    report 5
  ]

  ;; --------------------------------------------------
  ;; Sensitivity 3
  ;; 50, 3, 30, 15, 2
  ;; --------------------------------------------------
  if degree-scenario = "degree2-low3" [
    if r < 0.50 [ report 1 ]
    if r < 0.53 [ report 2 ]
    if r < 0.83 [ report 3 ]
    if r < 0.98 [ report 4 ]
    report 5
  ]

  ;; --------------------------------------------------
  ;; Sensitivity 4
  ;; 50, 2, 30, 15, 3
  ;; --------------------------------------------------
  if degree-scenario = "degree2-low2" [
    if r < 0.50 [ report 1 ]
    if r < 0.52 [ report 2 ]
    if r < 0.82 [ report 3 ]
    if r < 0.97 [ report 4 ]
    report 5
  ]

end








to seed-infection
  ask n-of initial-infected sharers [
    set susceptible? false
    set acute? false
    set chronic? true
    set cured? false
    set on-treatment? false
    set incident-infection? false
    set infection-age 0
    set ever-infected? true
    set infection-start-tick ticks
    set secondary-infections 0
    set color red
  ]
end





to create-persistent-partnerships
  ask sharers [
    while [count my-links < target-degree] [
      let candidate one-of other sharers with [
        count my-links < target-degree and
        not link-neighbor? myself
      ]

      ifelse candidate != nobody [
        create-link-with candidate [
          set partner-duration draw-partner-duration
        ]

        set partnerships-formed partnerships-formed + 1
      ] [
        stop
      ]
    ]
  ]
end


to-report draw-partner-duration
  let years random-poisson 3

  if years < 2 [ set years 2 ]
  if years > 6 [ set years 6 ]

  report years * 364
end










to update-injection-partner-lists
  ask sharers [
    set injection-partners [self] of link-neighbors
  ]
end

to report-network-summary
  if debug-mode?
  [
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
end













to go
  if ticks >= 364 * 8 ;; 8 years, 2012–2019
  [
    stop
  ]
  update-partnerships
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

  create-persistent-partnerships
  update-injection-partner-lists
end









to do-sharing-events
  set daily-sharing-events 0

  ask sharers [
    if syringe-deficit > 0 [
      if random-float 1 < p-share [
        if not empty? injection-partners [

          ;; number of sharing acts is bounded by syringe deficit
          let sharing-acts 1 + random syringe-deficit

          repeat sharing-acts [
            let partner one-of injection-partners

            set sharing-events lput (list ticks [who] of partner who) sharing-events

            set annual-sharing-acts annual-sharing-acts + 1

            if susceptible? [
              set annual-susceptible-sharing-acts annual-susceptible-sharing-acts + 1

              if ([acute?] of partner or [chronic?] of partner) [
                set annual-infected-source-exposures annual-infected-source-exposures + 1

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
    show (word "share-30-day-rate:" share-30-day-rate)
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
  set secondary-infections 0
  set color orange

  ask sharer infector-id [
    set secondary-infections secondary-infections + 1
  ]

  set annual-new-infections annual-new-infections + 1
  record-transmission infector-id infected-id
end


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



to-report beta-calibration-error
  if empty? annual-prevalence-rate [
    report 999
  ]

  let final-prevalence last annual-prevalence-rate
  report abs(final-prevalence - 0.6)
end







to-report current-treatment-rate
  let current-year 2012 + floor (ticks / 364)

  if current-year < 2014 [
    report 0.004
  ]

  report 0.13
end



to-report observed-Rt-incident
  let infectious-agents sharers with [incident-infection?]

  if count infectious-agents = 0 [
    report 0
  ]

  report mean [secondary-infections] of infectious-agents
end




to-report observed-Rt-incident-excluding-recent
  let observation-window 182

  let infectious-agents sharers with [
    incident-infection? and
    infection-start-tick <= ticks - observation-window
  ]

  if count infectious-agents = 0 [
    report 0
  ]

  report mean [secondary-infections] of infectious-agents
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
  set susceptible? true
  set acute? false
  set chronic? false
  set cured? false
  set on-treatment? false
  set infection-age 0
  set treatment-days 0
  set color blue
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















to record-annual-data
  let at-risk count sharers with [susceptible?]
  let annual-incidence 0

  if at-risk > 0 [
    set annual-incidence annual-new-infections / at-risk
  ]
  let prevalence count sharers with [acute? or chronic?] / count sharers
  set annual-prevalence count sharers with [acute? or chronic?]
  set annual-incidence-rate lput annual-incidence annual-incidence-rate
  set annual-prevalence-rate lput prevalence annual-prevalence-rate
  set annual-prevalence count sharers with [acute? or chronic?]
  set annual-new-infections-list lput annual-new-infections annual-new-infections-list
  set annual-prevalence-count-list lput annual-prevalence annual-prevalence-count-list
  set annual-sharing-acts-list lput annual-sharing-acts annual-sharing-acts-list
  set annual-susceptible-sharing-acts-list lput annual-susceptible-sharing-acts annual-susceptible-sharing-acts-list
  set annual-infected-source-exposures-list lput annual-infected-source-exposures annual-infected-source-exposures-list
  show (word "annual prevalence rate:" annual-prevalence-rate)
  show (word "annual incidence rate:" annual-incidence-rate)
  show (word " annual new infections:"annual-new-infections)
  show (word "annual prevalence:" annual-prevalence)
  show (word "annual sharing acts: " annual-sharing-acts)
  show (word "annual susceptible sharing acts: " annual-susceptible-sharing-acts)
  show (word "annual infected-source exposures: " annual-infected-source-exposures)
  show (word "annual-prevalence: " annual-prevalence)

  set annual-sharing-acts 0
  set annual-susceptible-sharing-acts 0
  set annual-infected-source-exposures 0
  ask sharers [
    set was-infected-this-year? false
  ]

  set annual-new-infections 0
end












to record-transmission [infector-id infected-id]
  set transmission-data lput (list ticks infector-id infected-id) transmission-data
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
377
262
434
307
NIL
week
17
1
11

MONITOR
434
262
491
307
NIL
year
17
1
11

TEXTBOX
365
246
456
264
output monitors
12
0.0
1

MONITOR
319
262
376
307
NIL
day
17
1
11

SWITCH
339
166
471
199
debug-mode?
debug-mode?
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
370
150
445
168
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
0.02
0.0044
0.0001
1
NIL
HORIZONTAL

CHOOSER
319
82
457
127
degree-scenario
degree-scenario
"baseline" "swap-2-3" "degree2-low15" "degree2-low3" "degree2-low2"
4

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
  <experiment name="stability of cal 30 days sharing rate" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>calibration-error</metric>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="incidence and prevalence-experiment" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>annual-incidence-rate</metric>
    <metric>annual-prevalence-rate</metric>
    <enumeratedValueSet variable="initial-infected">
      <value value="600"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.0103"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="new infections" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>annual-new-infections</metric>
    <metric>annual-prevalence</metric>
    <enumeratedValueSet variable="initial-infected">
      <value value="600"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="treatment-rate">
      <value value="0.004"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.0044"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="validation experiment" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>annual-prevalence-count-list</metric>
    <metric>annual-prevalence-rate</metric>
    <metric>annual-new-infections-list</metric>
    <metric>annual-incidence-rate</metric>
    <metric>annual-sharing-acts-list</metric>
    <metric>annual-susceptible-sharing-acts-list</metric>
    <metric>annual-infected-source-exposures-list</metric>
    <metric>share-30-day-rate</metric>
    <metric>observed-Rt-incident</metric>
    <metric>observed-Rt-incident-excluding-recent</metric>
    <metric>count sharers with [incident-infection?]</metric>
    <metric>count sharers with [incident-infection? and infection-start-tick &lt;= ticks - 182]</metric>
    <metric>sum [secondary-infections] of sharers with [incident-infection?]</metric>
    <enumeratedValueSet variable="initial-infected">
      <value value="600"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.004"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="Netwrok formation experiment" repetitions="100" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <metric>count sharers</metric>
    <metric>count links</metric>
    <metric>mean [target-degree] of sharers</metric>
    <metric>mean [count my-links] of sharers</metric>
    <metric>count sharers with [count my-links &lt; target-degree]</metric>
    <metric>count sharers with [count my-links = 0]</metric>
    <metric>count sharers with [count my-links = 1]</metric>
    <metric>count sharers with [count my-links = 2]</metric>
    <metric>count sharers with [count my-links = 3]</metric>
    <metric>count sharers with [count my-links = 4]</metric>
    <metric>count sharers with [count my-links = 5]</metric>
    <metric>mean [partner-duration / 364] of links</metric>
    <metric>median [partner-duration / 364] of links</metric>
    <metric>min [partner-duration / 364] of links</metric>
    <metric>max [partner-duration / 364] of links</metric>
    <metric>partnerships-formed</metric>
    <metric>partnerships-dissolved</metric>
    <enumeratedValueSet variable="initial-infected">
      <value value="600"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-s">
      <value value="1.46"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="pop-size">
      <value value="1001"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="beta">
      <value value="0.004"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="lambda-x">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="debug-mode?">
      <value value="false"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="p-share">
      <value value="0.012"/>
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
