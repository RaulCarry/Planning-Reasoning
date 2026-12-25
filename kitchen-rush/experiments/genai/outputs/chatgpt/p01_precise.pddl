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
    ;; Chefs' initial positions and hands
    (chef-at christian pass)
    (chef-at simone pantry)
    (hands-free christian)
    (hands-free simone)

    ;; Kitchen connections (both directions)
    (connected pantry prep-counter)
    (connected prep-counter pantry)
    (connected prep-counter stove)
    (connected stove prep-counter)
    (connected stove pass)
    (connected pass stove)

    ;; Kitchen stations
    (prep-station prep-counter)
    (pass pass)

    ;; Burner
    (burner-at burner1 stove)
    (burner-free burner1)

    ;; Plates
    (plate-at plate1 pass)
    (plate-at plate2 pass)
    (clean plate1)
    (clean plate2)

    ;; Ingredients
    (ingredients-at pasta pantry)
    (ingredients-at soup pantry)

    ;; Dish preparation requirements
    ;; Pasta is already ready to cook
    (prepped pasta)

    ;; Soup requires preparation
    (needs-prep soup)
  )

  (:goal
    (and
      (served pasta)
      (served soup)
    )
  )
)
