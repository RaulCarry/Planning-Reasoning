(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef

    risotto soup steak pasta salmon curry omelette - dish

    burner-a1 burner-a2 burner-b1 - burner

    plate1 plate2 plate3 plate4 plate5 plate6 plate7 - plate

    pantry prep1 stove-a pass
    fridge prep2 stove-b sink - location
  )

  (:init
    ;; Chefs' initial positions
    (chef-at christian pass)
    (chef-at simone pantry)
    (chef-at akshata stove-b)

    ;; All chefs have empty hands
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; Kitchen connections (both directions)
    (connected pantry prep1)
    (connected prep1 pantry)
    (connected prep1 stove-a)
    (connected stove-a prep1)
    (connected stove-a pass)
    (connected pass stove-a)

    (connected fridge prep2)
    (connected prep2 fridge)
    (connected prep2 stove-b)
    (connected stove-b prep2)
    (connected stove-b sink)
    (connected sink stove-b)

    (connected pantry fridge)
    (connected fridge pantry)
    (connected prep1 prep2)
    (connected prep2 prep1)
    (connected stove-a stove-b)
    (connected stove-b stove-a)
    (connected pass sink)
    (connected sink pass)

    ;; Kitchen stations
    (prep-station prep1)
    (prep-station prep2)
    (sink sink)
    (pass pass)

    ;; Burners and their locations
    (burner-at burner-a1 stove-a)
    (burner-at burner-a2 stove-a)
    (burner-at burner-b1 stove-b)

    ;; All burners are initially free
    (burner-free burner-a1)
    (burner-free burner-a2)
    (burner-free burner-b1)

    ;; Plates at the pass
    (plate-at plate1 pass)
    (plate-at plate2 pass)
    (plate-at plate3 pass)
    (plate-at plate4 pass)

    ;; Clean plates
    (clean plate1)
    (clean plate2)
    (clean plate3)
    (clean plate4)

    ;; Dirty plates at the sink
    (plate-at plate5 sink)
    (plate-at plate6 sink)
    (plate-at plate7 sink)

    (dirty plate5)
    (dirty plate6)
    (dirty plate7)

    ;; Ingredients in the pantry
    (ingredients-at risotto pantry)
    (ingredients-at pasta pantry)
    (ingredients-at curry pantry)

    ;; Ingredients in the fridge
    (ingredients-at soup fridge)
    (ingredients-at steak fridge)
    (ingredients-at salmon fridge)
    (ingredients-at omelette fridge)

    ;; Dishes requiring preparation
    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)
    (needs-prep salmon)
    (needs-prep curry)

    ;; Dishes already ready to cook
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
