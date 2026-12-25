(define (problem kitchen-rush-tonight)

  (:domain kitchen-rush)

  (:objects
    Christian Simone Akshata - chef
    pasta soup risotto - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 - plate
    kitchen - location
  )

  (:init

    ;; All three chefs are in the kitchen and available
    (chef-at Christian kitchen)
    (chef-at Simone kitchen)
    (chef-at Akshata kitchen)

    (hands-free Christian)
    (hands-free Simone)
    (hands-free Akshata)

    ;; Kitchen layout
    (prep-station kitchen)
    (sink kitchen)
    (pass kitchen)

    ;; Two available burners
    (burner-at burner1 kitchen)
    (burner-at burner2 kitchen)
    (burner-free burner1)
    (burner-free burner2)

    ;; Pasta is already prepared but must be fetched
    (ingredients-at pasta kitchen)
    (prepped pasta)

    ;; Soup and risotto need preparation
    (ingredients-at soup kitchen)
    (needs-prep soup)

    (ingredients-at risotto kitchen)
    (needs-prep risotto)

    ;; Three clean plates are available
    (plate-at plate1 kitchen)
    (plate-at plate2 kitchen)
    (plate-at plate3 kitchen)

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
