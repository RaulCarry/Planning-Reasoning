(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)
  (:objects
    christian simone - chef
    pasta soup - dish
    burner1 - burner
    plate1 plate2 - plate
    pantry prep stove pass sink - location
  )
  (:init
    ;; kitchen layout
    (prep-station prep)
    (sink sink)
    (pass pass)
    (connected pantry prep)
    (connected prep pantry)
    (connected prep stove)
    (connected stove prep)
    (connected stove pass)
    (connected pass stove)
    (connected pass sink)
    (connected sink pass)
    (connected pantry stove)
    (connected stove pantry)

    ;; chefs
    (chef-at christian pantry)
    (chef-at simone prep)
    (hands-free christian)
    (hands-free simone)

    ;; dishes
    (ingredients-at pasta pantry)
    (prepped pasta)
    (ingredients-at soup pantry)
    (needs-prep soup)

    ;; burner
    (burner-at burner1 stove)
    (burner-free burner1)

    ;; plates
    (plate-at plate1 pass)
    (clean plate1)
    (plate-at plate2 pass)
    (clean plate2)
  )
  (:goal
    (and
      (served pasta)
      (served soup)
    )
  )
)
