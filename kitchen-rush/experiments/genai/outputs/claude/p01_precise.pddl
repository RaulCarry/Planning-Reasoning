(define (problem kitchen-rush-p01)
  (:domain kitchen-rush)

  (:objects
    christian simone - chef
    pasta soup - dish
    burner1 - burner
    plate1 plate2 - plate
    pantry prep-counter stove pass-area - location)

  (:init
    ;; chefs
    (chef-at christian pass-area)
    (chef-at simone pantry)
    (hands-free christian)
    (hands-free simone)

    ;; layout (both directions)
    (connected pantry prep-counter)
    (connected prep-counter pantry)
    (connected prep-counter stove)
    (connected stove prep-counter)
    (connected stove pass-area)
    (connected pass-area stove)
    (prep-station prep-counter)
    (pass pass-area)

    ;; dishes
    (ingredients-at pasta pantry)
    (ingredients-at soup pantry)
    (prepped pasta)
    (needs-prep soup)

    ;; burner
    (burner-at burner1 stove)
    (burner-free burner1)

    ;; plates
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (clean plate1)
    (clean plate2))

  (:goal (and
    (served pasta)
    (served soup))))
