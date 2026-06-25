extends Area2D

const OVERLAP_LIMIT_SECONDS := 1.5

signal game_over

var _overlap_started_at: Dictionary = {}

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if not body.has_method("setup"):
		return
	_overlap_started_at[body.get_instance_id()] = Time.get_ticks_msec() / 1000.0

func _on_body_exited(body: Node) -> void:
	_overlap_started_at.erase(body.get_instance_id())

func _physics_process(_delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	for started_at in _overlap_started_at.values():
		if now - started_at >= OVERLAP_LIMIT_SECONDS:
			game_over.emit()
			return

func reset() -> void:
	_overlap_started_at.clear()
