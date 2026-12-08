extends Node3D

## Recolors Kenney Nature Kit materials to fit Level 8's muted greybox palette.

const PALETTE := {
	"leafsGreen": Color(0.30, 0.48, 0.22),
	"grass": Color(0.30, 0.48, 0.22),
	"woodBark": Color(0.34, 0.24, 0.15),
	"wood": Color(0.48, 0.33, 0.21),
	"woodDark": Color(0.36, 0.25, 0.16),
	"dirtDark": Color(0.36, 0.26, 0.18),
	"dirt": Color(0.56, 0.40, 0.25),
	"colorRed": Color(0.68, 0.22, 0.18),
	"colorYellow": Color(0.78, 0.55, 0.18),
}

func _ready() -> void:
	_apply_palette(self)

func _apply_palette(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		var mesh_instance := node as MeshInstance3D
		for surface_index in mesh_instance.mesh.get_surface_count():
			var source := mesh_instance.mesh.surface_get_material(surface_index)
			if source is StandardMaterial3D and PALETTE.has(source.resource_name):
				var material := source.duplicate() as StandardMaterial3D
				material.albedo_color = PALETTE[source.resource_name]
				mesh_instance.set_surface_override_material(surface_index, material)
	for child in node.get_children():
		_apply_palette(child)
