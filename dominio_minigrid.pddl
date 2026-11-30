;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; DOMINIO: MiniGrid-Lava
;;; Asignatura: Planificación Automática (MIARFID - UPV)
;;; Práctica 1 - Apartado a)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Definimos el dominio completo dentro de este paréntesis
(define (domain minigrid-lava)
  (:requirements :strips :typing)

  ; Definimos las clases
  (:types
    ; El guión indica que agent, cell, etc. son subtipos de object. Aunque no haría falta declararlo.
    agent cell direction color - object
  )

  (:predicates
    (at-agent ?a - agent ?c - cell)
    (facing ?a - agent ?d - direction)

    ; Mano del agente (máximo 1 llave sostenida a la vez)
    (agent-holding ?a - agent ?col - color)
    ; Aqui no hay variable llave porque no tiene ninguna en mano
    (agent-hand-empty ?a - agent)

    ; Libre de agentes
    (clear ?c - cell)
    ; La celda es físicamente transitable (no pared, no lava, no llave en el suelo)
    (passable ?c - cell)
    ; La relación tiene que ser definida bidireccionalmente en el problema
    (next-cell ?from - cell ?to - cell ?dir - direction)

    ;; ¿Se puede girar con un solo giro de 90 grados?
    (can-turn ?d1 - direction ?d2 - direction)

    (key-at ?c - cell ?col - color)

    (door-at ?c - cell ?col - color)
    (door-open ?c - cell)
    (door-closed ?c - cell)
    (door-locked ?c - cell)
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; Giro del Agente
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action turn
    :parameters (?a - agent ?d_from - direction ?d_to - direction)
    :precondition (and
      (facing ?a ?d_from)
      (can-turn ?d_from ?d_to)
    )
    :effect (and
      (not (facing ?a ?d_from))
      (facing ?a ?d_to)
    )
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; Movimiento
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action move
    :parameters (?a - agent ?from - cell ?to - cell ?dir - direction)
    :precondition (and
      (at-agent ?a ?from)
      (facing ?a ?dir)
      (next-cell ?from ?to ?dir)
      (passable ?to)
      (clear ?to)
    )
    :effect (and
      (not (at-agent ?a ?from))
      (at-agent ?a ?to)
      (clear ?from)
      (not (clear ?to))
    )
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; 3. Recoger Llave
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action pick-key
    :parameters (?a - agent ?from - cell ?key-cell - cell ?dir - direction ?col - color)
    :precondition (and
      (at-agent ?a ?from)
      (facing ?a ?dir)
      (next-cell ?from ?key-cell ?dir)
      (key-at ?key-cell ?col)
      (agent-hand-empty ?a)
    )
    :effect (and
      (not (key-at ?key-cell ?col))
      (not (agent-hand-empty ?a))
      (agent-holding ?a ?col)
      (passable ?key-cell)
    )
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; 4. Soltar Llave
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action drop-key
    :parameters (?a - agent ?from - cell ?target-cell - cell ?dir - direction ?col - color)
    :precondition (and
      (at-agent ?a ?from)
      (facing ?a ?dir)
      (next-cell ?from ?target-cell ?dir)
      (agent-holding ?a ?col)
      (passable ?target-cell)
    )
    :effect (and
      (not (agent-holding ?a ?col))
      (agent-hand-empty ?a)
      (key-at ?target-cell ?col)
      (not (passable ?target-cell))
    )
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; 5. Desbloquear y Abrir Puerta con Llave
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action unlock-door
    :parameters (?a - agent ?from - cell ?door-cell - cell ?dir - direction ?col - color)
    :precondition (and
      (at-agent ?a ?from)
      (facing ?a ?dir)
      (next-cell ?from ?door-cell ?dir)
      ; Aqui se comprueba tambien su color
      (door-at ?door-cell ?col)
      (door-locked ?door-cell)
      (agent-holding ?a ?col)
    )
    :effect (and
      (not (door-locked ?door-cell))
      (door-open ?door-cell)
      (passable ?door-cell)
    )
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; 6. Abrir Puerta sin Cerrojo (Open Door)
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action open-door
    :parameters (?a - agent ?from - cell ?door-cell - cell ?dir - direction ?col - color)
    :precondition (and
      (at-agent ?a ?from)
      (facing ?a ?dir)
      (next-cell ?from ?door-cell ?dir)
      (door-at ?door-cell ?col)
      (door-closed ?door-cell)
    )
    :effect (and
      (not (door-closed ?door-cell))
      (door-open ?door-cell)
      (passable ?door-cell)
    )
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; 7. Cerrar Puerta sin Llave
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action close-door
    :parameters (?a - agent ?from - cell ?door-cell - cell ?dir - direction ?col - color)
    :precondition (and
      (at-agent ?a ?from)
      (facing ?a ?dir)
      (next-cell ?from ?door-cell ?dir)
      (door-at ?door-cell ?col)
      (door-open ?door-cell)
      (clear ?door-cell)
    )
    :effect (and
      (not (door-open ?door-cell))
      (door-closed ?door-cell)
      (not (passable ?door-cell))
    )
  )

  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  ;; 8. Cerrar Puerta con Llave
  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  (:action lock-door
    :parameters (?a - agent ?from - cell ?door-cell - cell ?dir - direction ?col - color)
    :precondition (and
      (at-agent ?a ?from)
      (facing ?a ?dir)
      (next-cell ?from ?door-cell ?dir)
      (door-at ?door-cell ?col)
      (door-closed ?door-cell)
      (agent-holding ?a ?col)
      (clear ?door-cell)
    )
    :effect (and
      (not (door-closed ?door-cell))
      (door-locked ?door-cell)
    )
  )
)
