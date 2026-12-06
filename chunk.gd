extends Node3D
class_name Chunk

const cardinals: Array[Vector3] = [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]
const bases: Dictionary[Vector3, Basis] = {
	Vector3.UP: Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK),
	Vector3.DOWN: Basis(Vector3.LEFT, Vector3.DOWN, Vector3.BACK),
	Vector3.RIGHT: Basis(Vector3.FORWARD, Vector3.RIGHT, Vector3.DOWN),
	Vector3.LEFT: Basis(Vector3.BACK, Vector3.LEFT, Vector3.DOWN),
	Vector3.FORWARD: Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN),
	Vector3.BACK: Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)
}
@export var face: PlaneMesh

@export var materials: Dictionary[World.Vox, Material]

var tile: Vector2

func create(tilein: Vector2) -> void:
	tile = tilein
	displace()
	materialize()
	hydrate()

func displace() -> void:
	position += Util.posheight(tile)

func materialize() -> void:
	var surfacetools: Dictionary[World.Vox, SurfaceTool]
	for voxtype in World.Vox.values():
		if voxtype != World.Vox.AIR:
			var st := SurfaceTool.new()
			surfacetools[voxtype] = st
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in World.chunksize:
		for z in World.chunksize:
			for y in range(World.minheight, World.maxheight):
				var point := Vector3(x, y, z) + position
				var voxtype: World.Vox = Global.world.getvox(point)
				if voxtype != World.Vox.AIR:
					for cardinal in cardinals:
						var nvox: World.Vox = Global.world.getvox(point + cardinal)
						if nvox == World.Vox.AIR:
							var st := surfacetools[voxtype]
							var fbasis := bases[cardinal]
							var forigin := point - position + Vector3.ONE * 0.5 + cardinal * 0.5
							st.append_from(face, 0, Transform3D(fbasis, forigin))
	for voxtype in surfacetools:
		var st := surfacetools[voxtype]
		st.set_material(materials[voxtype])
		var meshinst := MeshInstance3D.new()
		$Terrain.add_child(meshinst)
		meshinst.mesh = st.commit()
		if meshinst.mesh.get_surface_count():
			meshinst.create_trimesh_collision()

func hydrate() -> void:
	$Water.mesh.size = Vector2.ONE * World.chunksize
	$Water.position += Util.posheight(Vector2.ONE * World.chunksize * 0.5)
	$Water.mesh.subdivide_width = World.chunksize - 2
	$Water.mesh.subdivide_depth = World.chunksize - 2
