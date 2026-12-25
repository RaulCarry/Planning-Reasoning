(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)

  (:objects
    Christian Simone Akshata - chef

    risotto soup steak pasta salmon curry omelette - dish

    burner1 burner2 burner3 - burner

    plate1 plate2 plate3 plate4 plate5 plate6 plate7 - plate

    kitchen - location
  )

  (:init
    ;; Chefs are at the kitchen and have free hands
    (chef-at Christian kitchen)
    (chef-at Simone kitchen)
    (chef-at Akshata kitchen)

    (hands-free Christian)
    (hands-free Simone)
    (hands-free Akshata)

    ;; Kitchen location properties
    (prep-station kitchen)
    (sink kitchen)
    (pass kitchen)

    ;; All ingredients are available in the kitchen
    (ingredients-at risotto kitchen)
    (ingredients-at soup kitchen)
    (ingredients-at steak kitchen)
    (ingredients-at pasta kitchen)
    (ingredients-at salmon kitchen)
    (ingredients-at curry kitchen)
    (ingredients-at omelette kitchen)

    ;; Dishes that require preparation
    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)
    (needs-prep salmon)
    (needs-prep curry)

    ;; Dishes that do not require preparation
    (prepped pasta)
    (prepped omelette)

    ;; Three burners, all free
    (burner-at burner1 kitchen)
    (burner-at burner2 kitchen)
    (burner-at burner3 kitchen)

    (burner-free burner1)
    (burner-free burner2)
    (burner-free burner3)

    ;; Seven clean plates available at the kitchen
    (plate-at plate1 kitchen)
    (plate-at plate2 kitchen)
    (plate-at plate3 kitchen)
    (plate-at plate4 kitchen)
    (plate-at plate5 kitchen)
    (plate-at plate6 kitchen)
    (plate-at plate7 kitchen)

    (clean plate1)
    (clean plate2)
    (clean plate3)
    (clean plate4)
    (clean plate5)
    (clean plate6)
    (clean plate7)
  )

  (:goal
    (and
      (served risotto)
      (served soup)
      (served steak)
      (served pasta)
      (served salmon)
      (served curry)
      (served omelette)
    )
  )
)
