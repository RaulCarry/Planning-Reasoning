;; p04 with chef personalities -- large: 3 chefs, 7 dishes, 3 burners on 2 stoves, 4 clean + 3 dirty plates
;; Layout:
;;   pantry -- prep1 -- stove-a -- pass
;;     |         |         |        |
;;   fridge -- prep2 -- stove-b -- sink
(define (problem kitchen-rush-skills-p04)
  (:domain kitchen-rush-skills)
  (:objects
    christian simone akshata - chef
    risotto soup steak pasta salmon curry omelette - dish
    burner1 burner2 burner3 - burner
    plate1 plate2 plate3 plate4 plate5 plate6 plate7 - plate
    pantry fridge prep1 prep2 stove-a stove-b sink pass - location)
  (:init
    (connected pantry prep1)   (connected prep1 pantry)
    (connected prep1 stove-a)  (connected stove-a prep1)
    (connected stove-a pass)   (connected pass stove-a)
    (connected fridge prep2)   (connected prep2 fridge)
    (connected prep2 stove-b)  (connected stove-b prep2)
    (connected stove-b sink)   (connected sink stove-b)
    (connected pantry fridge)  (connected fridge pantry)
    (connected prep1 prep2)    (connected prep2 prep1)
    (connected stove-a stove-b) (connected stove-b stove-a)
    (connected pass sink)      (connected sink pass)
    (prep-station prep1) (prep-station prep2)
    (sink sink)
    (pass pass)
    (burner-at burner1 stove-a) (burner-free burner1)
    (burner-at burner2 stove-a) (burner-free burner2)
    (burner-at burner3 stove-b) (burner-free burner3)
    (chef-at christian pass)   (hands-free christian)
    (chef-at simone pantry)    (hands-free simone)
    (chef-at akshata stove-b)  (hands-free akshata)
    (ingredients-at risotto pantry)  (needs-prep risotto)
    (ingredients-at pasta pantry)    (prepped pasta)
    (ingredients-at curry pantry)    (needs-prep curry)
    (ingredients-at soup fridge)     (needs-prep soup)
    (ingredients-at steak fridge)    (needs-prep steak)
    (ingredients-at salmon fridge)   (needs-prep salmon)
    (ingredients-at omelette fridge) (prepped omelette)
    (plate-at plate1 pass) (clean plate1)
    (plate-at plate2 pass) (clean plate2)
    (plate-at plate3 pass) (clean plate3)
    (plate-at plate4 pass) (clean plate4)
    (plate-at plate5 sink) (dirty plate5)
    (plate-at plate6 sink) (dirty plate6)
    (plate-at plate7 sink) (dirty plate7)
    ;; chef personalities: 1 = speciality, 3 = everything else
    (= (total-cost) 0)
    (= (prep-cost christian) 3) (= (stove-cost christian) 1) (= (plating-cost christian) 3) ; stove master
    (= (prep-cost simone) 1) (= (stove-cost simone) 3) (= (plating-cost simone) 3) ; prep expert
    (= (prep-cost akshata) 3) (= (stove-cost akshata) 3) (= (plating-cost akshata) 1) ; plating artist
  )
  (:goal (and (served risotto) (served soup) (served steak) (served pasta)
              (served salmon) (served curry) (served omelette)))
  (:metric minimize (total-cost))
)
