(define (problem kitchen-rush-seven-orders)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    risotto soup steak pasta salmon curry omelette - dish
    burner1 burner2 burner3 - burner
    plate1 plate2 plate3 plate4 plate5 plate6 plate7 - plate
    pantry prep-area1 stove-a pass-area
    fridge prep-area2 stove-b sink-area - location
  )

  (:init
    ;; top row: pantry - prep area 1 - stove A - pass
    (connected pantry prep-area1)
    (connected prep-area1 pantry)
    (connected prep-area1 stove-a)
    (connected stove-a prep-area1)
    (connected stove-a pass-area)
    (connected pass-area stove-a)

    ;; bottom row: fridge - prep area 2 - stove B - sink
    (connected fridge prep-area2)
    (connected prep-area2 fridge)
    (connected prep-area2 stove-b)
    (connected stove-b prep-area2)
    (connected stove-b sink-area)
    (connected sink-area stove-b)

    ;; connections between the rows
    (connected pantry fridge)
    (connected fridge pantry)
    (connected prep-area1 prep-area2)
    (connected prep-area2 prep-area1)
    (connected stove-a stove-b)
    (connected stove-b stove-a)
    (connected pass-area sink-area)
    (connected sink-area pass-area)

    ;; stations
    (prep-station prep-area1)
    (prep-station prep-area2)
    (sink sink-area)
    (pass pass-area)

    ;; chefs
    (chef-at christian pass-area)
    (chef-at simone pantry)
    (chef-at akshata stove-b)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; burners
    (burner-at burner1 stove-a)
    (burner-at burner2 stove-a)
    (burner-at burner3 stove-b)
    (burner-free burner1)
    (burner-free burner2)
    (burner-free burner3)

    ;; clean plates at the pass
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (plate-at plate3 pass-area)
    (plate-at plate4 pass-area)
    (clean plate1)
    (clean plate2)
    (clean plate3)
    (clean plate4)

    ;; dirty plates at the sink
    (plate-at plate5 sink-area)
    (plate-at plate6 sink-area)
    (plate-at plate7 sink-area)
    (dirty plate5)
    (dirty plate6)
    (dirty plate7)

    ;; ingredients
    (ingredients-at risotto pantry)
    (ingredients-at pasta pantry)
    (ingredients-at curry pantry)
    (ingredients-at soup fridge)
    (ingredients-at steak fridge)
    (ingredients-at salmon fridge)
    (ingredients-at omelette fridge)

    ;; preparation status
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
