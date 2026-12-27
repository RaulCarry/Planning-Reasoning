;; Kitchen Rush with chef personalities -- classical PDDL + action costs
;; Planning and Reasoning 2026/27 group project
;; Same kitchen as ../domain.pddl, with two changes:
;;  1. the cost of an action depends on WHO does it: each chef has a speciality.
;;     Moving, washing plates and handing over cost 1 for everybody.
;;  2. new action hand-over. Without it the chef who fetches a dish must also
;;     prep and cook it, so a stove specialist could never use their skill.

(define (domain kitchen-rush-skills)
  (:requirements :strips :typing :action-costs)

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

  ;; how much each kind of work costs each chef (values are set in the problem)
  (:functions
    (total-cost) - number
    (prep-cost ?c - chef)     ; fetch-ingredients, prep
    (stove-cost ?c - chef)    ; start-cooking
    (plating-cost ?c - chef)) ; take-plate, plate-dish, serve

  ;; walk to an adjacent area of the kitchen
  (:action move
    :parameters (?c - chef ?from ?to - location)
    :precondition (and (chef-at ?c ?from) (connected ?from ?to))
    :effect (and (chef-at ?c ?to) (not (chef-at ?c ?from))
                 (increase (total-cost) 1)))

  ;; pick up the ingredients of a dish from where they are stored
  (:action fetch-ingredients
    :parameters (?c - chef ?d - dish ?l - location)
    :precondition (and (chef-at ?c ?l) (ingredients-at ?d ?l) (hands-free ?c))
    :effect (and (carrying ?c ?d)
                 (not (ingredients-at ?d ?l)) (not (hands-free ?c))
                 (increase (total-cost) (prep-cost ?c))))

  ;; chop / mix the ingredients at a prep station
  (:action prep
    :parameters (?c - chef ?d - dish ?l - location)
    :precondition (and (chef-at ?c ?l) (prep-station ?l)
                       (carrying ?c ?d) (needs-prep ?d))
    :effect (and (prepped ?d) (not (needs-prep ?d))
                 (increase (total-cost) (prep-cost ?c))))

  ;; give a dish to another chef standing in the same place, so that each chef
  ;; can do the part they are good at
  (:action hand-over
    :parameters (?from ?to - chef ?d - dish ?l - location)
    :precondition (and (chef-at ?from ?l) (chef-at ?to ?l)
                       (carrying ?from ?d) (hands-free ?to))
    :effect (and (carrying ?to ?d) (hands-free ?from)
                 (not (carrying ?from ?d)) (not (hands-free ?to))
                 (increase (total-cost) 1)))

  ;; put the dish on a free burner; the chef's hands are free again
  (:action start-cooking
    :parameters (?c - chef ?d - dish ?b - burner ?l - location)
    :precondition (and (chef-at ?c ?l) (burner-at ?b ?l) (burner-free ?b)
                       (carrying ?c ?d) (prepped ?d))
    :effect (and (on-burner ?d ?b) (hands-free ?c)
                 (not (carrying ?c ?d)) (not (burner-free ?b))
                 (increase (total-cost) (stove-cost ?c))))

  ;; take a clean plate from where it is (shelf at the pass, or the sink)
  (:action take-plate
    :parameters (?c - chef ?p - plate ?l - location)
    :precondition (and (chef-at ?c ?l) (plate-at ?p ?l) (clean ?p) (hands-free ?c))
    :effect (and (carrying-plate ?c ?p)
                 (not (plate-at ?p ?l)) (not (hands-free ?c))
                 (increase (total-cost) (plating-cost ?c))))

  ;; take the dish off the burner (it is done) onto the plate; frees the burner
  (:action plate-dish
    :parameters (?c - chef ?d - dish ?p - plate ?b - burner ?l - location)
    :precondition (and (chef-at ?c ?l) (burner-at ?b ?l) (on-burner ?d ?b)
                       (carrying-plate ?c ?p) (clean ?p))
    :effect (and (on-plate ?d ?p) (burner-free ?b)
                 (not (on-burner ?d ?b)) (not (clean ?p))
                 (increase (total-cost) (plating-cost ?c))))

  ;; hand the plated dish over at the pass
  (:action serve
    :parameters (?c - chef ?d - dish ?p - plate ?l - location)
    :precondition (and (chef-at ?c ?l) (pass ?l)
                       (carrying-plate ?c ?p) (on-plate ?d ?p))
    :effect (and (served ?d) (hands-free ?c)
                 (not (carrying-plate ?c ?p)) (not (on-plate ?d ?p))
                 (increase (total-cost) (plating-cost ?c))))

  ;; wash a dirty plate at the sink so it can be used again
  (:action wash-plate
    :parameters (?c - chef ?p - plate ?l - location)
    :precondition (and (chef-at ?c ?l) (sink ?l) (plate-at ?p ?l)
                       (dirty ?p) (hands-free ?c))
    :effect (and (clean ?p) (not (dirty ?p))
                 (increase (total-cost) 1)))
)
