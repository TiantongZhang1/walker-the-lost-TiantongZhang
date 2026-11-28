class_name Target
extends Node2D

## The thing the guard chases. Greybox: a blue rectangle that the scenario
## moves. It has no behaviour of its own on purpose — every exercise is
## about the AGENT, and a target that made its own decisions would make
## every check depend on two trees instead of one.

var health := 5


func take_damage(amount: int) -> void:
	health = maxi(health - amount, 0)
