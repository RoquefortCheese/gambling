extends Node
class_name World

var chunkscene := load("res://chunk.tscn")

enum Vox {AIR, STONE}

enum NoiseType {HEIGHT, REGHEIGHT, HEIGHTPOW, CAVES, CAVEDISP, CAVEPOW}
@export var noise: Dictionary[NoiseType, FastNoiseLite]

const chunksize := 8
const minheight := -20
const maxheight := 40

var chunks: Dictionary[Vector2, Chunk]
var voxels: Dictionary[Vector3, Vox]

func getvox(point: Vector3) -> Vox:
	if point in voxels:
		return voxels[point]
	var flatpoint := Util.flatten(point)
	var efheight := point.y / (maxheight - minheight)
	efheight += noise[NoiseType.REGHEIGHT].get_noise_2dv(flatpoint) * 0.3
	efheight *= 2 ** noise[NoiseType.HEIGHTPOW].get_noise_2dv(flatpoint)
	var heightqual := noise[NoiseType.HEIGHT].get_noise_2dv(flatpoint) ** 3 - efheight
	var cavequal := noise[NoiseType.CAVES].get_noise_3dv(point) * 0.5
	cavequal += noise[NoiseType.CAVEDISP].get_noise_3dv(point) * 0.5
	var finalqual := heightqual + cavequal * 2 ** noise[NoiseType.CAVEPOW].get_noise_3dv(point)
	var output := Vox.STONE if finalqual >= 0 else Vox.AIR
	voxels[point] = output
	return output
	

func loadchunk(tile: Vector2) -> bool:
	if tile in chunks:
		return false
	var chunk: Chunk = chunkscene.instantiate()
	$Chunks.add_child(chunk)
	chunks[tile] = chunk
	chunk.create(tile)
	return true

func create() -> void:
	setupnoise()
	for x in 20:
		for y in 20:
			loadchunk(Vector2(x, y) * chunksize)

func setupnoise():
	for noiseobj in noise.values():
		noiseobj.seed = randi()
		noiseobj.offset = Util.randv3(1000)
