(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)

  (:objects
    christian simone - chef
    pasta soup - dish
    burner1 - burner
    plate1 plate2 - plate
    kitchen storage prep-area stove-area pass-area sink-area - location
  )

  (:init
    ;; Chefs are at the kitchen
    (chef-at christian kitchen)
    (chef-at simone kitchen)
    (hands-free christian)
    (hands-free simone)

    ;; Kitchen layout
    (connected kitchen storage)
    (connected storage kitchen)
    (connected kitchen prep-area)
    (connected prep-area kitchen)
    (connected prep-area stove-area)
    (connected stove-area prep-area)
    (connected stove-area pass-area)
    (connected pass-area stove-area)
    (connected pass-area sink-area)
    (connected sink-area pass-area)

    ;; Kitchen stations
    (prep-station prep-area)
    (sink sink-area)
    (pass pass-area)

    ;; Ingredients
    (ingredients-at pasta storage)
    (ingredients-at soup storage)

    ;; Dish preparation status
    (prepped pasta)
    (needs-prep soup)

    ;; Burner
    (burner-at burner1 stove-area)
    (burner-free burner1)

    ;; Plates
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (clean plate1)
    (clean plate2)
  )

  (:goal
    (and
      (served pasta)
      (served soup)
    )
  )
)
