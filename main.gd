extends Node
class_name Main

var worldscene := load("res://world.tscn")

func newworld() -> void:
	Global.world = worldscene.instantiate()
	add_child(Global.world)
	Global.world.create()

func _ready() -> void:
	newworld()
	print("done")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
