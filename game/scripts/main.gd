extends Node2D

const ItemScene := preload("res://scenes/item.tscn")
const RADIUS_PER_RANK := 18.0
const CONTAINER_LEFT := 60.0
const CONTAINER_RIGHT := 660.0
const SPAWN_Y := 160.0
const SPAWN_WEIGHTS := [60, 25, 10, 5] # ranks 1-4

var score := 0
var next_rank := 1
var is_game_over := false
var pending_drop_item: Node = null

@onready var preview: Node2D = $Preview
@onready var danger_zone: Area2D = $DangerZone
@onready var items_container: Node2D = $Items
@onready var score_label: Label = $UI/ScoreLabel
@onready var game_over_panel: Control = $UI/GameOverPanel
@onready var final_score_label: Label = $UI/GameOverPanel/CenterContainer/VBoxContainer/FinalScoreLabel
@onready var restart_button: Button = $UI/GameOverPanel/CenterContainer/VBoxContainer/RestartButton

func _ready() -> void:
	randomize()
	danger_zone.game_over.connect(_on_danger_zone_game_over)
	restart_button.pressed.connect(_on_restart_pressed)
	next_rank = _roll_next_rank()
	preview.set_rank(next_rank)
	_update_score_label()

func _process(_delta: float) -> void:
	if is_game_over:
		return
	var radius := next_rank * RADIUS_PER_RANK
	var mx: float = clamp(get_global_mouse_position().x, CONTAINER_LEFT + radius, CONTAINER_RIGHT - radius)
	preview.position = Vector2(mx, SPAWN_Y)

func _unhandled_input(event: InputEvent) -> void:
	if is_game_over:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_try_drop()

func _try_drop() -> void:
	if is_instance_valid(pending_drop_item) and pending_drop_item.global_position.y <= danger_zone.global_position.y:
		return
	pending_drop_item = _spawn_item(next_rank, preview.position)
	next_rank = _roll_next_rank()
	preview.set_rank(next_rank)

func _roll_next_rank() -> int:
	var total := 0
	for w in SPAWN_WEIGHTS:
		total += w
	var roll := randi() % total
	var acc := 0
	for i in SPAWN_WEIGHTS.size():
		acc += SPAWN_WEIGHTS[i]
		if roll < acc:
			return i + 1
	return 1

func _spawn_item(rank: int, pos: Vector2) -> Node:
	var item := ItemScene.instantiate()
	items_container.add_child(item)
	item.setup(rank)
	item.global_position = pos
	# Tiny, imperceptible horizontal nudge so two items dropped at the exact
	# same X don't land in a perfectly symmetric stack and bounce forever.
	var bias_sign: float = 1.0 if randf() < 0.5 else -1.0
	item.linear_velocity.x += bias_sign * 0.5
	item.request_merge.connect(_on_item_merge_request)
	return item

func _on_item_merge_request(item_a: Node, item_b: Node) -> void:
	if not is_instance_valid(item_a) or not is_instance_valid(item_b):
		return
	var rank: int = item_a.rank
	var pos: Vector2 = (item_a.global_position + item_b.global_position) / 2.0
	item_a.queue_free()
	item_b.queue_free()
	if rank >= 8:
		score += 800
	else:
		score += (rank + 1) * 10
		_spawn_item(rank + 1, pos)
	_update_score_label()

func _update_score_label() -> void:
	score_label.text = "Score: %d" % score

func _on_danger_zone_game_over() -> void:
	if is_game_over:
		return
	is_game_over = true
	get_tree().paused = true
	final_score_label.text = "Score: %d" % score
	game_over_panel.visible = true

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
