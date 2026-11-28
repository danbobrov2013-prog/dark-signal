extends Node3D

func _ready() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 1.5, 4.0)
	cam.current = true
	add_child(cam)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35.0, 25.0, 0.0)
	add_child(light)

	var box_mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.2, 1.2, 1.2)
	box_mi.mesh = box
	add_child(box_mi)

	var layer := CanvasLayer.new()
	add_child(layer)
	var lbl := Label.new()
	lbl.text = "TEST OK - NO CRASH"
	lbl.position = Vector2(30, 30)
	lbl.add_theme_font_size_override("font_size", 28)
	layer.add_child(lbl)
