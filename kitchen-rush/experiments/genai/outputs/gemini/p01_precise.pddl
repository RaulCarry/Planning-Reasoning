(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)

  (:objects
    christian simone - chef
    pasta soup - dish
    burner1 - burner
    plate1 plate2 - plate
    pantry prep-counter stove pass - location
  )

  (:init
    ;; kitchen layout
    (connected pantry prep-counter)
    (connected prep-counter pantry)
    (connected prep-counter stove)
    (connected stove prep-counter)
    (connected stove pass)
    (connected pass stove)

    (prep-station prep-counter)
    (pass pass)

    ;; chefs
    (chef-at christian pass)
    (hands-free christian)
    (chef-at simone pantry)
    (hands-free simone)

    ;; burner
    (burner-at burner1 stove)
    (burner-free burner1)

    ;; plates
    (plate-at plate1 pass)
    (clean plate1)
    (plate-at plate2 pass)
    (clean plate2)

    ;; dishes
    (ingredients-at pasta pantry)
    (prepped pasta)
    (ingredients-at soup pantry)
    (needs-prep soup)
  )

  (:goal
    (and
      (served pasta)
      (served soup)
    )
  )
)
