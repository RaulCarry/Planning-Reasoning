(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)
  (:objects
    christian simone akshata - chef
    risotto soup pasta - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 plate4 - plate
    pantry prep-counter stove pass sink - location
  )
  (:init
    ;; chef positions and hands
    (chef-at christian pass)
    (chef-at simone pantry)
    (chef-at akshata stove)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; kitchen layout (bidirectional connections)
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

    ;; stations
    (prep-station prep-counter)
    (sink sink)
    (pass pass)

    ;; burners
    (burner-at burner1 stove)
    (burner-at burner2 stove)
    (burner-free burner1)
    (burner-free burner2)

    ;; plates
    (plate-at plate1 pass)
    (plate-at plate2 pass)
    (plate-at plate3 pass)
    (plate-at plate4 sink)
    (clean plate1)
    (clean plate2)
    (clean plate3)
    (dirty plate4)

    ;; dishes
    (ingredients-at risotto pantry)
    (ingredients-at soup pantry)
    (ingredients-at pasta pantry)
    (needs-prep risotto)
    (needs-prep soup)
    (prepped pasta)
  )
  (:goal
    (and
      (served risotto)
      (served soup)
      (served pasta)
    )
  )
)
