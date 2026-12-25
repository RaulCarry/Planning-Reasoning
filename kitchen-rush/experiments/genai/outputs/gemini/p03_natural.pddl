(define (problem kitchen-rush-problem)
  (:domain kitchen-rush)

  (:objects
    christian simone akshata - chef
    soup steak pasta risotto - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 plate4 - plate
    pantry prep-station-loc stove-loc sink-loc pass-loc - location
  )

  (:init
    ;; kitchen layout
    (connected pantry prep-station-loc)
    (connected prep-station-loc pantry)
    (connected prep-station-loc stove-loc)
    (connected stove-loc prep-station-loc)
    (connected stove-loc pass-loc)
    (connected pass-loc stove-loc)
    (connected pass-loc sink-loc)
    (connected sink-loc pass-loc)
    (connected sink-loc prep-station-loc)
    (connected prep-station-loc sink-loc)

    (prep-station prep-station-loc)
    (sink sink-loc)
    (pass pass-loc)

    ;; chefs and initial free hands
    (chef-at christian prep-station-loc)
    (chef-at simone stove-loc)
    (chef-at akshata pass-loc)
    (hands-free christian)
    (hands-free simone)
    (hands-free akshata)

    ;; ingredients and prep status
    (ingredients-at soup pantry)
    (ingredients-at steak pantry)
    (ingredients-at pasta pantry)
    (ingredients-at risotto pantry)

    (needs-prep risotto)
    (needs-prep soup)
    (needs-prep steak)
    (prepped pasta)

    ;; burners
    (burner-at burner1 stove-loc)
    (burner-at burner2 stove-loc)
    (burner-free burner1)
    (burner-free burner2)

    ;; plates
    (plate-at plate1 pass-loc)
    (plate-at plate2 pass-loc)
    (plate-at plate3 pass-loc)
    (plate-at plate4 pass-loc)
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
