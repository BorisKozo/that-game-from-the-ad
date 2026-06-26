extends Node2D

const RADIUS_PER_RANK := 18.0
const COLORS := [
	Color(0.95, 0.35, 0.35), # rank 1
	Color(0.95, 0.6, 0.3),   # rank 2
	Color(0.95, 0.85, 0.3),  # rank 3
	Color(0.65, 0.9, 0.35),  # rank 4
	Color(0.35, 0.85, 0.6),  # rank 5
	Color(0.35, 0.7, 0.95),  # rank 6
	Color(0.55, 0.45, 0.9),  # rank 7
	Color(0.9, 0.4, 0.8),    # rank 8
]

# Mirrors item.gd's TEXTURE_PATHS so the preview looks like the actual ball
# that will be dropped, not a generic placeholder.
const TEXTURE_PATHS := [
	"res://assets/ping_pong.png",
	"res://assets/golf.png",
	"res://assets/tennis.png",
	"res://assets/cannon.png",
	"res://assets/bowling.png",
	"res://assets/basketball.png",
	"res://assets/beachball.png",
	"res://assets/physio.png",
]

var rank: int = 1
var _has_texture: bool = false

@onready var _sprite: Sprite2D = $Sprite

func set_rank(p_rank: int) -> void:
	rank = p_rank
	var index := clampi(rank - 1, 0, TEXTURE_PATHS.size() - 1)
	var texture_path: String = TEXTURE_PATHS[index]
	_has_texture = texture_path != "" and ResourceLoader.exists(texture_path)
	if _has_texture:
		var texture: Texture2D = load(texture_path)
		_sprite.texture = texture
		var diameter := rank * RADIUS_PER_RANK * 2.0
		var tex_size: Vector2 = texture.get_size()
		_sprite.scale = Vector2(diameter / tex_size.x, diameter / tex_size.y)
		_sprite.visible = true
	else:
		_sprite.visible = false
	queue_redraw()

func _draw() -> void:
	if _has_texture:
		return
	var radius := rank * RADIUS_PER_RANK
	var color: Color = COLORS[clampi(rank - 1, 0, COLORS.size() - 1)]
	draw_circle(Vector2.ZERO, radius, color)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, color.darkened(0.3), 3.0)
