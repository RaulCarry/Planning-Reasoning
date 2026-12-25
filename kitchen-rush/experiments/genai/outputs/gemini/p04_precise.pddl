(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    risotto soup steak pasta salmon curry omelette - dish
    burner-1 burner-2 burner-3 - burner
    plate-1 plate-2 plate-3 plate-4 plate-5 plate-6 plate-7 - plate
    pantry prep-1 stove-a pass fridge prep-2 stove-b sink - location
  )

  (:init
    ;; kitchen layout
    (prep-station prep-1)
    (prep-station prep-2)
    (sink sink)
    (pass pass)

    ;; connections (bidirectional)
    (connected pantry prep-1)
    (connected prep-1 pantry)
    (connected prep-1 stove-a)
    (connected stove-a prep-1)
    (connected stove-a pass)
    (connected pass stove-a)

    (connected fridge prep-2)
    (connected prep-2 fridge)
    (connected prep-2 stove-b)
    (connected stove-b prep-2)
    (connected stove-b sink)
    (connected sink stove-b)

    (connected pantry fridge)
    (connected fridge pantry)
    (connected prep-1 prep-2)
    (connected prep-2 prep-1)
    (connected stove-a stove-b)
    (connected stove-b stove-a)
    (connected pass sink)
    (connected sink pass)

    ;; chefs
    (chef-at christian pass)
    (chef-at simone pantry)
    (chef-at akshata stove-b)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; burners
    (burner-at burner-1 stove-a)
    (burner-at burner-2 stove-a)
    (burner-at burner-3 stove-b)
    (burner-free burner-1)
    (burner-free burner-2)
    (burner-free burner-3)

    ;; plates
    (plate-at plate-1 pass)
    (plate-at plate-2 pass)
    (plate-at plate-3 pass)
    (plate-at plate-4 pass)
    (clean plate-1)
    (clean plate-2)
    (clean plate-3)
    (clean plate-4)

    (plate-at plate-5 sink)
    (plate-at plate-6 sink)
    (plate-at plate-7 sink)
    (dirty plate-5)
    (dirty plate-6)
    (dirty plate-7)

    ;; dish ingredients and prep state
    (ingredients-at risotto pantry)
    (ingredients-at pasta pantry)
    (ingredients-at curry pantry)
    (ingredients-at soup fridge)
    (ingredients-at steak fridge)
    (ingredients-at salmon fridge)
    (ingredients-at omelette fridge)

    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)
    (needs-prep salmon)
    (needs-prep curry)

    (prepped pasta)
    (prepped omelette)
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
