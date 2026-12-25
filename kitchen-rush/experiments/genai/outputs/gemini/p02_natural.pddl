(define (problem kitchen-rush-tonight)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    pasta soup risotto - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 - plate
    pantry prep-area stove sink pass - location
  )

  (:init
    ;; Kitchen layout (undirected connectivity)
    (connected pantry prep-area)
    (connected prep-area pantry)
    (connected prep-area stove)
    (connected stove prep-area)
    (connected stove pass)
    (connected pass stove)
    (connected pass sink)
    (connected sink pass)
    (connected sink prep-area)
    (connected prep-area sink)

    (prep-station prep-area)
    (sink sink)
    (pass pass)

    ;; Chefs
    (chef-at christian pantry)
    (chef-at simone prep-area)
    (chef-at akshata pass)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; Ingredients and dish prep states
    (ingredients-at pasta pantry)
    (ingredients-at soup pantry)
    (ingredients-at risotto pantry)
    (prepped pasta)
    (needs-prep soup)
    (needs-prep risotto)

    ;; Burners
    (burner-at burner1 stove)
    (burner-at burner2 stove)
    (burner-free burner1)
    (burner-free burner2)

    ;; Plates
    (plate-at plate1 pass)
    (plate-at plate2 pass)
    (plate-at plate3 pass)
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
