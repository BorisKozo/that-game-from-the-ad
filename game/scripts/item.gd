extends RigidBody2D

# Rank -> real-world ball reference (user-defined, 2026-06-25):
# 1 - Ping Pong ball (standard)
# 2 - Golf ball (standard)
# 3 - Tennis ball (6.75 cm diameter)
# 4 - Cannon ball (9 cm diameter, made of iron)
# 5 - Bowling ball (15 cm diameter)
# 6 - Basketball (NBA standard size 6, 23 cm diameter)
# 7 - Beach ball (inflated, 45 cm diameter)
# 8 - Physio ball (large, 80 cm diameter)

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

# Mass in kg per rank. Compressed from real-world values (sqrt curve, anchored at
# ping pong = 0.05kg) to keep the physics solver stable -- a straight proportional
# scale keeps the same ~1100x mass ratio between lightest/heaviest, which causes
# jitter, so the spread between ranks is narrowed here instead.
const MASS_PER_RANK := [0.05, 0.21, 0.23, 1.67, 2.51, 0.75, 0.37, 1.05]
# Approximate friction coefficient per rank (surface material grip).
const FRICTION_PER_RANK := [0.1, 0.2, 0.6, 0.15, 0.2, 0.5, 0.1, 0.4]
# Approximate restitution/bounciness per rank.
const BOUNCE_PER_RANK := [0.5, 0.6, 0.7, 0.1, 0.1, 0.6, 0.3, 0.3]

# Per-rank sprite texture path. Empty string means no art yet -> falls back to
# a procedurally drawn circle for that rank.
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

signal request_merge(item_a: Node, item_b: Node)

var rank: int = 1
var merging: bool = false
var _has_texture: bool = false

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
@onready var _sprite: Sprite2D = $Sprite

func setup(p_rank: int) -> void:
	rank = p_rank
	var radius := rank * RADIUS_PER_RANK
	var diameter := radius * 2.0
	var shape := CircleShape2D.new()
	shape.radius = radius
	_collision_shape.shape = shape

	var index := clampi(rank - 1, 0, MASS_PER_RANK.size() - 1)
	mass = MASS_PER_RANK[index]
	var material := PhysicsMaterial.new()
	material.friction = FRICTION_PER_RANK[index]
	material.bounce = BOUNCE_PER_RANK[index]
	physics_material_override = material

	var texture_path: String = TEXTURE_PATHS[index]
	_has_texture = texture_path != "" and ResourceLoader.exists(texture_path)
	if _has_texture:
		var texture: Texture2D = load(texture_path)
		_sprite.texture = texture
		var tex_size: Vector2 = texture.get_size()
		_sprite.scale = Vector2(diameter / tex_size.x, diameter / tex_size.y)
		_sprite.visible = true
	else:
		_sprite.visible = false

	queue_redraw()

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _draw() -> void:
	if _has_texture:
		return
	var radius := rank * RADIUS_PER_RANK
	var color: Color = COLORS[clampi(rank - 1, 0, COLORS.size() - 1)]
	draw_circle(Vector2.ZERO, radius, color)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, color.darkened(0.3), 3.0)

func _on_body_entered(body: Node) -> void:
	if merging or not (body is RigidBody2D):
		return
	if not body.has_method("setup"):
		return
	if body.merging or body.rank != rank:
		return
	merging = true
	body.merging = true
	request_merge.emit(self, body)
