(define (problem kitchen-rush-problem)

  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    risotto soup steak pasta - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 plate4 - plate
    pantry prep-counter stove pass sink - location
  )

  (:init

    ;; Chef starting locations
    (chef-at christian pass)
    (chef-at simone pantry)
    (chef-at akshata stove)

    ;; All chefs have empty hands
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; Kitchen connections (bidirectional)
    (connected pantry prep-counter)
    (connected prep-counter pantry)
    (connected prep-counter stove)
    (connected stove prep-counter)
    (connected stove pass)
    (connected pass stove)
    (connected sink prep-counter)
    (connected prep-counter sink)
    (connected sink stove)
    (connected stove sink)

    ;; Kitchen stations
    (prep-station prep-counter)
    (sink sink)
    (pass pass)

    ;; Burners located at the stove
    (burner-at burner1 stove)
    (burner-at burner2 stove)
    (burner-free burner1)
    (burner-free burner2)

    ;; Plates: three clean at the pass
    (plate-at plate1 pass)
    (plate-at plate2 pass)
    (plate-at plate3 pass)
    (clean plate1)
    (clean plate2)
    (clean plate3)

    ;; One dirty plate at the sink
    (plate-at plate4 sink)
    (dirty plate4)

    ;; All ingredients are in the pantry
    (ingredients-at risotto pantry)
    (ingredients-at soup pantry)
    (ingredients-at steak pantry)
    (ingredients-at pasta pantry)

    ;; Dishes requiring preparation
    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)

    ;; Pasta is already prepared and ready to cook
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
