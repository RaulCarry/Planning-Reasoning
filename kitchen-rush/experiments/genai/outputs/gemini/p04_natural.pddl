(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    risotto soup steak pasta salmon curry omelette - dish
    burner1 burner2 burner3 - burner
    plate1 plate2 plate3 plate4 plate5 plate6 plate7 - plate
    pantry prep-area stove pass-area sink-area - location
  )

  (:init
    ;; kitchen layout
    (connected pantry prep-area)
    (connected prep-area pantry)
    (connected prep-area stove)
    (connected stove prep-area)
    (connected stove pass-area)
    (connected pass-area stove)
    (connected pass-area sink-area)
    (connected sink-area pass-area)
    (connected sink-area prep-area)
    (connected prep-area sink-area)

    (prep-station prep-area)
    (sink sink-area)
    (pass pass-area)

    ;; chefs
    (chef-at christian prep-area)
    (chef-at simone stove)
    (chef-at akshata pass-area)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; burners
    (burner-at burner1 stove)
    (burner-at burner2 stove)
    (burner-at burner3 stove)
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

    ;; prep requirements (only pasta and omelette do not need prep)
    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)
    (needs-prep salmon)
    (needs-prep curry)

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
