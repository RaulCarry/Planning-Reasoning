;; p03 with chef personalities -- medium-large: 3 chefs, 4 dishes, 2 burners, 3 clean + 1 dirty plate
;; Layout:  pantry -- prep-counter -- stove -- pass
;;                         \          /
;;                           sink ---
(define (problem kitchen-rush-skills-p03)
  (:domain kitchen-rush-skills)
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
    (plate-at plate4 sink) (dirty plate4)
    ;; chef personalities: 1 = speciality, 3 = everything else
    (= (total-cost) 0)
    (= (prep-cost christian) 3) (= (stove-cost christian) 1) (= (plating-cost christian) 3) ; stove master
    (= (prep-cost simone) 1) (= (stove-cost simone) 3) (= (plating-cost simone) 3) ; prep expert
    (= (prep-cost akshata) 3) (= (stove-cost akshata) 3) (= (plating-cost akshata) 1) ; plating artist
  )
  (:goal (and (served risotto) (served soup) (served steak) (served pasta)))
  (:metric minimize (total-cost))
)
