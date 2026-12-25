;; Kitchen Rush problem: one pasta and one soup, two chefs, one burner.
;; The situation does not describe the layout, plates or starting positions.
;; Those parts are ASSUMED (marked below) so that the problem can be solved.
(define (problem kitchen-rush-pasta-soup)
  (:domain kitchen-rush)

  (:objects
    christian simone - chef
    pasta soup - dish
    burner1 - burner
    plate1 plate2 - plate                     ; ASSUMED: one plate per dish
    pantry counter stove pass-area - location ; ASSUMED layout
  )

  (:init
    ;; ASSUMED layout: pantry - counter - stove - pass-area, walkable both ways
    (connected pantry counter) (connected counter pantry)
    (connected counter stove) (connected stove counter)
    (connected stove pass-area) (connected pass-area stove)
    (prep-station counter)
    (pass pass-area)

    ;; chefs: both free (starting positions ASSUMED)
    (chef-at christian pantry)
    (chef-at simone pantry)
    (hands-free christian)
    (hands-free simone)

    ;; dishes: pasta is ready to cook, soup still needs prep
    ;; (ingredient location ASSUMED)
    (ingredients-at pasta pantry)
    (ingredients-at soup pantry)
    (prepped pasta)
    (needs-prep soup)

    ;; the only burner, free
    (burner-at burner1 stove)
    (burner-free burner1)

    ;; ASSUMED: two clean plates at the pass
    (plate-at plate1 pass-area)
    (plate-at plate2 pass-area)
    (clean plate1)
    (clean plate2)
  )

  (:goal (and
    (served pasta)
    (served soup)
  ))
)
