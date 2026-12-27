;; p01 with chef personalities -- small: 2 chefs, 2 dishes, 1 burner, 2 clean plates
;; Layout:  pantry -- prep-counter -- stove -- pass
(define (problem kitchen-rush-skills-p01)
  (:domain kitchen-rush-skills)
  (:objects
    christian simone - chef
    pasta soup - dish
    burner1 - burner
    plate1 plate2 - plate
    pantry prep-counter stove pass - location)
  (:init
    (connected pantry prep-counter) (connected prep-counter pantry)
    (connected prep-counter stove)  (connected stove prep-counter)
    (connected stove pass)          (connected pass stove)
    (prep-station prep-counter)
    (pass pass)
    (burner-at burner1 stove) (burner-free burner1)
    (chef-at christian pass) (hands-free christian)
    (chef-at simone pantry)  (hands-free simone)
    (ingredients-at pasta pantry) (prepped pasta)      ; dry pasta: no prep
    (ingredients-at soup pantry)  (needs-prep soup)    ; vegetables to chop
    (plate-at plate1 pass) (clean plate1)
    (plate-at plate2 pass) (clean plate2)
    ;; chef personalities: 1 = speciality, 3 = everything else
    (= (total-cost) 0)
    (= (prep-cost christian) 3) (= (stove-cost christian) 1) (= (plating-cost christian) 3) ; stove master
    (= (prep-cost simone) 1) (= (stove-cost simone) 3) (= (plating-cost simone) 3) ; prep expert
  )
  (:goal (and (served pasta) (served soup)))
  (:metric minimize (total-cost))
)
