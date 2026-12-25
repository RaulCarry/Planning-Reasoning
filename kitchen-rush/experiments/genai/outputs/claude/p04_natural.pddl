;; Kitchen Rush: tonight's service
;; The situation does not describe the layout, the chefs' positions, where the
;; ingredients are or the plates. The following are ASSUMPTIONS; change them to
;; match the real kitchen:
;;   * layout: pantry <-> prep-area <-> stove-area <-> pass-area
;;   * all chefs start in the pantry, where all ingredients are stored
;;   * all burners are in the stove area
;;   * seven clean plates are at the pass (one per dish, because a served plate
;;     does not come back in this domain), so no sink or washing is needed
(define (problem kitchen-rush-tonight)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    risotto soup steak pasta salmon curry omelette - dish
    burner1 burner2 burner3 - burner
    plate1 plate2 plate3 plate4 plate5 plate6 plate7 - plate
    pantry prep-area stove-area pass-area - location
  )

  (:init
    ;; layout
    (connected pantry prep-area)
    (connected prep-area pantry)
    (connected prep-area stove-area)
    (connected stove-area prep-area)
    (connected stove-area pass-area)
    (connected pass-area stove-area)
    (prep-station prep-area)
    (pass pass-area)

    ;; chefs
    (chef-at christian pantry)
    (chef-at simone pantry)
    (chef-at akshata pantry)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; burners
    (burner-at burner1 stove-area)
    (burner-at burner2 stove-area)
    (burner-at burner3 stove-area)
    (burner-free burner1)
    (burner-free burner2)
    (burner-free burner3)

    ;; ingredients
    (ingredients-at risotto pantry)
    (ingredients-at soup pantry)
    (ingredients-at steak pantry)
    (ingredients-at pasta pantry)
    (ingredients-at salmon pantry)
    (ingredients-at curry pantry)
    (ingredients-at omelette pantry)

    ;; preparation status
    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)
    (needs-prep salmon)
    (needs-prep curry)
    (prepped pasta)
    (prepped omelette)

    ;; plates
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (plate-at plate3 pass-area)
    (plate-at plate4 pass-area)
    (plate-at plate5 pass-area)
    (plate-at plate6 pass-area)
    (plate-at plate7 pass-area)
    (clean plate1)
    (clean plate2)
    (clean plate3)
    (clean plate4)
    (clean plate5)
    (clean plate6)
    (clean plate7)
  )

  (:goal
    (and
      (served risotto)
      (served soup)
      (served steak)
      (served pasta)
      (served salmon)
      (served curry)
      (served omelette)
    )
  )
)
