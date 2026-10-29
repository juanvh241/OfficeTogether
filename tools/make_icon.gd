extends SceneTree
## Genera los PNG del ícono (16, 32, 48, 64, 128, 256 px) en assets/icon/ a partir del SVG:
##   godot --headless --script tools/make_icon.gd
## Después tools/make_ico.ps1 los junta en icon.ico.

func _init() -> void:
	var svg: String = FileAccess.get_file_as_string("res://assets/icon/icon.svg")
	for size in [16, 32, 48, 64, 128, 256]:
		var img := Image.new()
		var err: int = img.load_svg_from_string(svg, float(size) / 256.0)
		print("svg ", size, " -> ", err, " ", img.get_size())
		img.save_png("res://assets/icon/icon_%d.png" % size)
	quit()
