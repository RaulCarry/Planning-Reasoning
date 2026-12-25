(define (problem kitchen-rush-tonight)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    soup steak pasta risotto - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 plate4 - plate
    kitchen - location
  )

  (:init
    ;; Assumption: no layout was given, so the kitchen is a single location
    (prep-station kitchen)
    (sink kitchen)
    (pass kitchen)

    ;; All three chefs are free
    (chef-at christian kitchen)
    (chef-at simone kitchen)
    (chef-at akshata kitchen)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; Two free burners
    (burner-at burner1 kitchen)
    (burner-at burner2 kitchen)
    (burner-free burner1)
    (burner-free burner2)

    ;; Ingredients for all four dishes still have to be fetched
    (ingredients-at soup kitchen)
    (ingredients-at steak kitchen)
    (ingredients-at pasta kitchen)
    (ingredients-at risotto kitchen)

    ;; Soup, steak and risotto need prep; pasta does not
    (needs-prep soup)
    (needs-prep steak)
    (needs-prep risotto)
    (prepped pasta)

    ;; Assumption: plates were not mentioned, so there is one clean plate per dish
    (plate-at plate1 kitchen)
    (plate-at plate2 kitchen)
    (plate-at plate3 kitchen)
    (plate-at plate4 kitchen)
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
