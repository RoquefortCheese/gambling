extends CharacterBody3D
class_name Player

const sensitivity := 0.005
const speed := 8.
const jumpspeed := 16.
const gravity := 20.

var pan: Vector2

func underwater(cam: bool = false):
	return ($Camera3D.global_position if cam else position).y <= -0.5

func create():
	spincam()

func _process(delta: float) -> void:
	pancam(delta)
	updatehud()

func _physics_process(delta: float) -> void:
	moveabout(delta)
	physics(delta)
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			pan -= Vector2(event.relative.y, event.relative.x) * sensitivity
			pan.x = clamp(pan.x, -PI * 0.5, PI * 0.5)

func spincam() -> void:
	$Camera3D.rotation.y = randf() * TAU
	pan = Util.xy($Camera3D.rotation)

func pancam(delta: float) -> void:
	var curspin: Vector2 = Util.xy($Camera3D.rotation)
	curspin += (pan - curspin) * 2 ** (delta * -64)
	$Camera3D.rotation = Vector3(curspin.x, curspin.y, 0)

func updatehud() -> void:
	$HUD.material.set_shader_parameter("underwater", underwater(true))
	$HUD.material.set_shader_parameter("point", position)

func moveabout(delta: float) -> void:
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
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jumpspeed
	if Input.is_action_pressed("jump") and underwater():
		velocity.y += 40 * delta
	

func physics(delta: float) -> void:
	if underwater():
		velocity *= 2 ** (delta * -7)
	if not is_on_floor():
		velocity.y -= gravity * delta
