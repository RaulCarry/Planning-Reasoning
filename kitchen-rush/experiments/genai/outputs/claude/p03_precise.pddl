(define (problem kitchen-rush-service)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    risotto soup steak pasta - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 plate4 - plate
    pantry prep-counter stove pass-area sink-area - location
  )

  (:init
    ;; chefs
    (chef-at christian pass-area)
    (chef-at simone pantry)
    (chef-at akshata stove)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; kitchen layout (two-way connections)
    (connected pantry prep-counter)
    (connected prep-counter pantry)
    (connected prep-counter stove)
    (connected stove prep-counter)
    (connected stove pass-area)
    (connected pass-area stove)
    (connected sink-area prep-counter)
    (connected prep-counter sink-area)
    (connected sink-area stove)
    (connected stove sink-area)

    ;; stations
    (prep-station prep-counter)
    (sink sink-area)
    (pass pass-area)

    ;; burners
    (burner-at burner1 stove)
    (burner-at burner2 stove)
    (burner-free burner1)
    (burner-free burner2)

    ;; plates
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (plate-at plate3 pass-area)
    (plate-at plate4 sink-area)
    (clean plate1)
    (clean plate2)
    (clean plate3)
    (dirty plate4)

    ;; dishes
    (ingredients-at risotto pantry)
    (ingredients-at soup pantry)
    (ingredients-at steak pantry)
    (ingredients-at pasta pantry)
    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)
    (prepped pasta)
  )

  (:goal
    (and
      (served risotto)
      (served soup)
      (served steak)
      (served pasta)
    )
  )
)
