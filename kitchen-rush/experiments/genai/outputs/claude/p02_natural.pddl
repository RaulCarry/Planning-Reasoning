(define (problem kitchen-rush-three-chefs)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    pasta soup risotto - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 - plate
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

    (prep-station prep-area)
    (pass pass-area)
    (sink sink-area)

    ;; chefs
    (chef-at christian pantry)
    (chef-at simone pantry)
    (chef-at akshata pantry)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; dishes
    (ingredients-at pasta pantry)
    (ingredients-at soup pantry)
    (ingredients-at risotto pantry)
    (prepped pasta)
    (needs-prep soup)
    (needs-prep risotto)

    ;; burners
    (burner-at burner1 stove)
    (burner-at burner2 stove)
    (burner-free burner1)
    (burner-free burner2)

    ;; plates
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (plate-at plate3 pass-area)
    (clean plate1)
    (clean plate2)
    (clean plate3)
  )

  (:goal
    (and
      (served pasta)
      (served soup)
      (served risotto)
    )
  )
)
