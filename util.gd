extends Node
class_name Util

static func posheight(pos: Vector2, height: float = 0) -> Vector3:
	return Vector3(pos.x, height, pos.y)

static func flatten(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)

static func xy(point: Vector3) -> Vector2:
	return Vector2(point.x, point.y)

static func randv2(pm: bool, scale: float = 1) -> Vector2:
	var output := Vector2(randf(), randf())
	if pm:
		output = output * 2 - Vector2.ONE
	output *= scale
	return output


static func randv3(pm: bool, scale: float = 1) -> Vector3:
	var output := Vector3(randf(), randf(), randf())
	if pm:
		output = output * 2 - Vector3.ONE
	output *= scale
	return output
