extends CanvasLayer

@export var player_path: NodePath = NodePath("../Player")

@onready var label: Label = $Label
var player: Node

func _ready() -> void:
	player = get_node_or_null(player_path)

func _process(_delta: float) -> void:
	if player == null:
		return
	if not player.has_method("get_shadow_label") or not player.has_method("get_power_label"):
		return
	label.text = player.get_shadow_label() + "\nPower: " + player.get_power_label()
