;; p01 -- small: 2 chefs, 2 dishes, 1 burner, 2 clean plates
;; Layout:  pantry -- prep-counter -- stove -- pass
(define (problem kitchen-rush-p01)
  (:domain kitchen-rush)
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
    (plate-at plate2 pass) (clean plate2))
  (:goal (and (served pasta) (served soup)))
)
