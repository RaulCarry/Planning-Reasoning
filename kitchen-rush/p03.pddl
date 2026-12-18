;; p03 -- medium-large: 3 chefs, 4 dishes, 2 burners, 3 clean + 1 dirty plate
;; Layout:  pantry -- prep-counter -- stove -- pass
;;                         \          /
;;                           sink ---
(define (problem kitchen-rush-p03)
  (:domain kitchen-rush)
  (:objects
    christian simone akshata - chef
    risotto soup steak pasta - dish
    burner1 burner2 - burner
    plate1 plate2 plate3 plate4 - plate
    pantry prep-counter stove sink pass - location)
  (:init
    (connected pantry prep-counter) (connected prep-counter pantry)
    (connected prep-counter stove)  (connected stove prep-counter)
    (connected stove pass)          (connected pass stove)
    (connected prep-counter sink)   (connected sink prep-counter)
    (connected sink stove)          (connected stove sink)
    (prep-station prep-counter)
    (sink sink)
    (pass pass)
    (burner-at burner1 stove) (burner-free burner1)
    (burner-at burner2 stove) (burner-free burner2)
    (chef-at christian pass)   (hands-free christian)
    (chef-at simone pantry)    (hands-free simone)
    (chef-at akshata stove)    (hands-free akshata)
    (ingredients-at risotto pantry) (needs-prep risotto)
    (ingredients-at soup pantry)    (needs-prep soup)
    (ingredients-at steak pantry)   (needs-prep steak)
    (ingredients-at pasta pantry)   (prepped pasta)
    (plate-at plate1 pass) (clean plate1)
    (plate-at plate2 pass) (clean plate2)
    (plate-at plate3 pass) (clean plate3)
    (plate-at plate4 sink) (dirty plate4))
  (:goal (and (served risotto) (served soup) (served steak) (served pasta)))
)
