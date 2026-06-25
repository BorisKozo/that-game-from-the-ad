extends Node2D

const RADIUS_PER_RANK := 18.0

var rank: int = 1

func set_rank(p_rank: int) -> void:
	rank = p_rank
	queue_redraw()

func _draw() -> void:
	var radius := rank * RADIUS_PER_RANK
	draw_circle(Vector2.ZERO, radius, Color(1, 1, 1, 0.35))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(1, 1, 1, 0.8), 2.0)
