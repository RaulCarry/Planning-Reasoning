(define (problem kitchen-rush-today)
  (:domain kitchen-rush)

  (:objects
    Christian Simone Akshata - chef

    soup steak pasta risotto - dish

    burner1 burner2 - burner

    plate1 plate2 plate3 plate4 - plate

    pantry prep-area stove-area pass-area - location
  )

  (:init
    ;; Chefs' initial positions and availability
    (chef-at Christian pantry)
    (chef-at Simone pantry)
    (chef-at Akshata pantry)

    (hands-free Christian)
    (hands-free Simone)
    (hands-free Akshata)

    ;; Kitchen connectivity
    (connected pantry prep-area)
    (connected prep-area pantry)

    (connected prep-area stove-area)
    (connected stove-area prep-area)

    (connected stove-area pass-area)
    (connected pass-area stove-area)

    ;; Kitchen stations
    (prep-station prep-area)
    (pass pass-area)

    ;; Ingredients available in the pantry
    (ingredients-at soup pantry)
    (ingredients-at steak pantry)
    (ingredients-at pasta pantry)
    (ingredients-at risotto pantry)

    ;; Dishes requiring preparation
    (needs-prep soup)
    (needs-prep steak)
    (needs-prep risotto)

    ;; Pasta requires no preparation
    (prepped pasta)

    ;; Two available burners
    (burner-at burner1 stove-area)
    (burner-at burner2 stove-area)

    (burner-free burner1)
    (burner-free burner2)

    ;; Four clean plates available at the pass
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (plate-at plate3 pass-area)
    (plate-at plate4 pass-area)

    (clean plate1)
    (clean plate2)
    (clean plate3)
    (clean plate4)
  )

  (:goal
    (and
      (served soup)
      (served steak)
      (served pasta)
      (served risotto)
    )
  )
)
