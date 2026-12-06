extends Node


func _ready() -> void:
	var resource: DialogueResource = load("res://data/dialog/prolog.dialogue") as DialogueResource
	print("[DUMP] resource=", resource)
	if resource == null:
		get_tree().quit()
		return
	var keys: Array = resource.lines.keys()
	keys.sort()
	for key: Variant in keys:
		var line: Dictionary = resource.lines[key]
		print("[DUMP] key='", key, "' id='", line.get("id", ""),
			"' next='", line.get("next_id", ""),
			"' char='", line.get("character", ""),
			"' type=", line.get("type", ""),
			"' text='", String(line.get("text", "")).substr(0, 70), "'")
	get_tree().quit()