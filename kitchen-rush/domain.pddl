;; Kitchen Rush -- classical PDDL domain (STRIPS + typing)
;; Planning and Reasoning 2026/27 group project
;; Chefs fetch ingredients, prep them, cook dishes on a limited number of
;; burners, plate them and serve them at the pass. A dish occupies its burner
;; from start-cooking until it is plated, so with few burners the chefs must
;; plan which dishes go on the stove first and who handles each step.

(define (domain kitchen-rush)
  (:requirements :strips :typing)

  (:types chef dish burner plate location)

  (:predicates
    ;; kitchen layout and chefs
    (chef-at ?c - chef ?l - location)
    (connected ?from ?to - location)
    (prep-station ?l - location)
    (sink ?l - location)
    (pass ?l - location)
    (hands-free ?c - chef)
    (carrying ?c - chef ?d - dish)
    (carrying-plate ?c - chef ?p - plate)
    ;; dish life cycle
    (ingredients-at ?d - dish ?l - location)
    (needs-prep ?d - dish)
    (prepped ?d - dish)
    (on-burner ?d - dish ?b - burner)
    (on-plate ?d - dish ?p - plate)
    (served ?d - dish)
    ;; resources
    (burner-at ?b - burner ?l - location)
    (burner-free ?b - burner)
    (plate-at ?p - plate ?l - location)
    (clean ?p - plate)
    (dirty ?p - plate))

  ;; walk to an adjacent area of the kitchen
  (:action move
    :parameters (?c - chef ?from ?to - location)
    :precondition (and (chef-at ?c ?from) (connected ?from ?to))
    :effect (and (chef-at ?c ?to) (not (chef-at ?c ?from))))

  ;; pick up the ingredients of a dish from where they are stored
  (:action fetch-ingredients
    :parameters (?c - chef ?d - dish ?l - location)
    :precondition (and (chef-at ?c ?l) (ingredients-at ?d ?l) (hands-free ?c))
    :effect (and (carrying ?c ?d)
                 (not (ingredients-at ?d ?l)) (not (hands-free ?c))))

  ;; chop / mix the ingredients at a prep station
  (:action prep
    :parameters (?c - chef ?d - dish ?l - location)
    :precondition (and (chef-at ?c ?l) (prep-station ?l)
                       (carrying ?c ?d) (needs-prep ?d))
    :effect (and (prepped ?d) (not (needs-prep ?d))))

  ;; put the dish on a free burner; the chef's hands are free again
  (:action start-cooking
    :parameters (?c - chef ?d - dish ?b - burner ?l - location)
    :precondition (and (chef-at ?c ?l) (burner-at ?b ?l) (burner-free ?b)
                       (carrying ?c ?d) (prepped ?d))
    :effect (and (on-burner ?d ?b) (hands-free ?c)
                 (not (carrying ?c ?d)) (not (burner-free ?b))))

  ;; take a clean plate from where it is (shelf at the pass, or the sink)
  (:action take-plate
    :parameters (?c - chef ?p - plate ?l - location)
    :precondition (and (chef-at ?c ?l) (plate-at ?p ?l) (clean ?p) (hands-free ?c))
    :effect (and (carrying-plate ?c ?p)
                 (not (plate-at ?p ?l)) (not (hands-free ?c))))

  ;; take the dish off the burner (it is done) onto the plate; frees the burner
  (:action plate-dish
    :parameters (?c - chef ?d - dish ?p - plate ?b - burner ?l - location)
    :precondition (and (chef-at ?c ?l) (burner-at ?b ?l) (on-burner ?d ?b)
                       (carrying-plate ?c ?p) (clean ?p))
    :effect (and (on-plate ?d ?p) (burner-free ?b)
                 (not (on-burner ?d ?b)) (not (clean ?p))))

  ;; hand the plated dish over at the pass
  (:action serve
    :parameters (?c - chef ?d - dish ?p - plate ?l - location)
    :precondition (and (chef-at ?c ?l) (pass ?l)
                       (carrying-plate ?c ?p) (on-plate ?d ?p))
    :effect (and (served ?d) (hands-free ?c)
                 (not (carrying-plate ?c ?p)) (not (on-plate ?d ?p))))

  ;; wash a dirty plate at the sink so it can be used again
  (:action wash-plate
    :parameters (?c - chef ?p - plate ?l - location)
    :precondition (and (chef-at ?c ?l) (sink ?l) (plate-at ?p ?l)
                       (dirty ?p) (hands-free ?c))
    :effect (and (clean ?p) (not (dirty ?p))))
)
