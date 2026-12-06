extends CharacterBody3D
class_name Player

const sensitivity := 0.005
const speed := 8.
const jumpspeed := 20.
const gravity := 16.

var pan: Vector2

func create():
	spincam()

func _process(delta: float) -> void:
	pancam(delta)

func _physics_process(delta: float) -> void:
	moveabout()
	gravitate(delta)
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			pan -= Vector2(event.relative.y, event.relative.x) * sensitivity

func spincam():
	$Camera3D.rotation.y = randf() * TAU
	pan = Util.xy($Camera3D.rotation)

func pancam(delta: float):
	var curspin: Vector2 = Util.xy($Camera3D.rotation)
	curspin += (pan - curspin) * 2 ** (delta * -64)
	$Camera3D.rotation = Vector3(curspin.x, curspin.y, 0)

func moveabout() -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var direction := Vector2.ZERO
	if Input.is_action_pressed("forward"):
		direction += Vector2.UP
	if Input.is_action_pressed("back"):
		direction += Vector2.DOWN
	if Input.is_action_pressed("left"):
		direction += Vector2.LEFT
	if Input.is_action_pressed("right"):
		direction += Vector2.RIGHT
	direction = direction.normalized().rotated(-$Camera3D.rotation.y)
	velocity = Util.posheight(direction * speed, velocity.y)
	if Input.is_action_just_pressed("jump") && is_on_floor():
		velocity.y = jumpspeed

func gravitate(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
