extends Node
class_name World

var chunkscene := load("res://chunk.tscn")
var playerscene := load("res://player.tscn")

enum Vox {AIR, STONE}

enum NoiseType {HEIGHT, REGHEIGHT, HEIGHTPOW, CAVES, CAVEDISP, CAVEPOW, CLIMATE, PH}
@export var noise: Dictionary[NoiseType, FastNoiseLite]

const chunksize := 4
const loadradius := 80
const minheight := -20
const maxheight := 60

var chunks: Dictionary[Vector2, Chunk]
var voxels: Dictionary[Vector3, Vox]

static func signpow(val: float, pow: float) -> float:
	return abs(val) ** pow * sign(val)

static func nm(val: float, minbound: float, maxbound: float) -> float:
	return remap(val, -1, 1, minbound, maxbound)

static func enm(val: float, minbound: float, maxbound: float) -> float:
	return 2 ** remap(val, -1, 1, minbound, maxbound)

func create() -> void:
	setupnoise()
	welcome()

func _process(delta: float) -> void:
	loadarea()
	if Engine.get_frames_drawn() % 60 == 0:
		print(biome(floor(Global.player.position)))

func getvox(point: Vector3) -> Vox:
	if point in voxels:
		return voxels[point]
	if point.y < minheight:
		return Vox.STONE
	if point.y >= maxheight:
		return Vox.AIR
	var flatpoint := Util.flatten(point)
	var efheight := point.y / (maxheight - minheight)
	## efheight = signpow(efheight, 0.5)
	efheight -= noise[NoiseType.REGHEIGHT].get_noise_2dv(flatpoint) * 0.8
	efheight *= 2 ** (noise[NoiseType.HEIGHTPOW].get_noise_2dv(flatpoint) * -2)
	var heightqual := efheight - noise[NoiseType.HEIGHT].get_noise_2dv(flatpoint)
	var cavequal := noise[NoiseType.CAVES].get_noise_3dv(point) * 0.5
	cavequal += noise[NoiseType.CAVEDISP].get_noise_3dv(point) * 0.5
	var finalqual := heightqual + cavequal * 2 ** (noise[NoiseType.CAVEPOW].get_noise_3dv(point) + 0.5)
	finalqual -= (point.y - maxheight) ** -1 + (point.y - minheight) ** -1
	var output := Vox.STONE if finalqual <= 0 else Vox.AIR
	voxels[point] = output
	return output

func biome(point: Vector3) -> String:
	var flatpoint := Util.flatten(point)
	var regheight := noise[NoiseType.REGHEIGHT].get_noise_2dv(flatpoint)
	if regheight <= -0.5:
		return "ocean"
	if regheight >= 0.5:
		return "highlands"
	var cavepow := noise[NoiseType.CAVEPOW].get_noise_3dv(point)
	if cavepow >= 0.5:
		return "farlands"
	var heightpow := noise[NoiseType.HEIGHTPOW].get_noise_2dv(flatpoint)
	if heightpow >= 0.5:
		return "mountains"
	if heightpow <= -0.5:
		return "fields"
	return "standard"

func unloadchunk(tile: Vector2) -> void:
	$Chunks.remove_child(chunks[tile])
	chunks.erase(tile)

func loadchunk(tile: Vector2) -> bool:
	if tile in chunks:
		return false
	var chunk: Chunk = chunkscene.instantiate()
	$Chunks.add_child(chunk)
	chunks[tile] = chunk
	chunk.create(tile)
	return true

func setupnoise() -> void:
	for noiseobj in noise.values():
		noiseobj.seed = randi()
		noiseobj.offset = Util.randv3(true, 1024)

func welcome() -> void:
	Global.player = playerscene.instantiate()
	add_child(Global.player)
	teleport()

func teleport() -> void:
	while true:
		var point = floor(Util.posheight(Util.randv2(true, 8192), maxheight))
		while getvox(point) == Vox.AIR:
			point.y -= 1
		if point.y >= 0:
			Global.player.position = point + Util.posheight(Vector2.ONE * 0.5, 1)
			return

func loadarea():
	var starttime := Time.get_ticks_msec()
	var playerchunk: Vector2 = floor(Util.flatten(Global.player.position) / chunksize) * chunksize
	var loaded := 0
	var unloadable: Array[Vector2]
	for tile in chunks:
		var dist: float = max(abs(playerchunk.x - tile.x), abs(playerchunk.y - tile.y))
		if dist > loadradius:
			unloadable.append(tile)
	while true:
		var candidates: Array[Vector2]
		for radius in loadradius / chunksize + 1:
			for x in range(-radius, radius + 1):
				for z in range(-radius, radius + 1):
					var tile := Vector2(x, z) * chunksize + playerchunk
					if tile not in chunks:
						candidates.append(tile)
			if candidates:
				break
		if not candidates:
			return
		var tile: Vector2 = candidates.pick_random()
		loadchunk(tile)
		if unloadable:
			var unloading: Vector2 = unloadable.pick_random()
			unloadchunk(unloading)
			unloadable.erase(unloading)
		var timespent := Time.get_ticks_msec() - starttime
		loaded += 1
		if timespent + (timespent / loaded) > 8:
			#print(timespent + (timespent / loaded))
			return

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("teleport"):
		teleport()
