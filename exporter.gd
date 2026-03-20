extends Node

enum Format {JPG, PNG, WEBP}

func create_image(image: Image, rect: Rect2i) -> Image:
	var image_rect: Rect2i = Rect2i(0, 0, image.get_width(), image.get_height())
	rect = rect.intersection(image_rect)
	return image.get_region(rect)

func export_rects_from_image(image: Image, rects: Array[Rect2], path: String, dir_name: String = "", format: int = Format.JPG, packed: bool = false) -> void:
	if !image || rects.size() == 0 || !path.is_absolute_path() || dir_name.is_empty() || !Format.values().has(format): return
	if packed: _packed_export(image, rects, path, dir_name, format)
	else: _dir_export(image, rects, path, dir_name, format)

func _dir_export(image: Image, rects: Array[Rect2], path: String, dir_name: String = "", format: int = Format.JPG) -> void:
	var full_path: String = _get_normal_name_on_dir(path, dir_name)
	var counter: int = 1
	if !DirAccess.dir_exists_absolute(full_path): DirAccess.make_dir_recursive_absolute(full_path)
	for rect in rects:
		var created_image: Image = create_image(image, rect)
		match format:
			Format.PNG:
				created_image.save_png(full_path + "/" + str(counter) + ".png")
			Format.WEBP:
				created_image.save_webp(full_path + "/" + str(counter) + ".webp", false, 1.0)
			_:
				created_image.save_jpg(full_path + "/" + str(counter) + ".jpg", 1.0)
		counter += 1

func _packed_export(image: Image, rects: Array[Rect2], path: String, file_name: String = "", format: int = Format.JPG) -> void:
	if !DirAccess.dir_exists_absolute(path): DirAccess.make_dir_recursive_absolute(path)
	var zip: ZIPPacker = ZIPPacker.new()
	var use_name: String = _get_normal_name_on_packed(path, file_name)
	var counter: int = 1
	zip.open(use_name)
	for rect in rects:
		var created_image: Image = create_image(image, rect)
		match format:
			Format.PNG: 
				zip.start_file(str(counter) + ".png")
				zip.write_file(image.save_png_to_buffer())
			Format.WEBP: 
				zip.start_file(str(counter) + ".webp")
				zip.write_file(image.save_webp_to_buffer(false, 1.0))
			_: 
				zip.start_file(str(counter) + ".jpg")
				image.save_jpg_to_buffer(1.0)
		zip.close_file()
		counter += 1
	zip.close()

func _get_normal_name_on_dir(path: String, name: String) -> String:
	var current_arr: PackedStringArray = [path + "/" + name]
	var current: String = "".join(current_arr)
	if !DirAccess.dir_exists_absolute(current): return current
	current_arr.insert(1, "_")
	current_arr.insert(2, "")
	var i: int = 1
	while DirAccess.dir_exists_absolute(current):
		current_arr[2] = str(i)
		current = "".join(current_arr)
		i += 1
	return current

func _get_normal_name_on_packed(path: String, name: String) -> String:
	var clear_name: String = name.substr(0, name.length() - name.get_extension().length())
	var current_arr: PackedStringArray = [path + "/" + clear_name, ".zip"]
	var current: String = "".join(current_arr)
	if !FileAccess.file_exists(current): return current
	current_arr.insert(1, "_")
	current_arr.insert(2, "")
	var i: int = 1
	while FileAccess.file_exists(current):
		current_arr[2] = str(i)
		current = "".join(current_arr)
		i += 1
	return current
