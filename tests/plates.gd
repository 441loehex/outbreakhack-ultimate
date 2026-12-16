extends SceneTree

const Plates=preload("res://src/plates.gd")
func _initialize():
	var count=0
	for key in Plates.ART.keys()+preload("res://src/map/art.gd").ART.keys():
		var path="res://assets/plates/"+key+".png"
		var png=Image.new()
		png.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
		var imported=load(path).get_image()
		imported.convert(Image.FORMAT_RGBA8)
		if imported.has_mipmaps() or png.get_size()!=imported.get_size() or png.get_data()!=imported.get_data():
			printerr("Changed pixels in ",key)
			quit(1)
			return
		if key.begins_with("human") or key.begins_with("sick"):
			if imported.get_size()!=Vector2i(960,2100):
				quit(1)
				return
		count+=1
	for body in Plates.WRIST:
		if body.size()!=112:
			quit(1)
			return
		for hand in body:
			if not Rect2i(0,0,120,150).has_point(Vector2i(hand[0],hand[1])):
				quit(1)
				return
	print(count," plates preserved exact RGBA and 672 hand positions checked")
	quit()
