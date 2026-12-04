class_name DialogPortraitLibrary
extends Resource
## dialog_portrait_library — peta potret dialog (ekspresi per karakter).
##
## Menyimpan pemetaan "<Karakter>/<ekspresi>" -> `Texture2D`. Dipakai oleh
## `ui_dialogue_balloon.gd` untuk memilih potret pembicara dari tag dialog
## `[#portrait=<ekspresi>]`.
##
## Cara menambah potret karakter baru: lihat docs/DIALOG_PORTRAITS.md.

## Ekspresi cadangan bila baris dialog tidak menyebut ekspresi (tag kosong).
@export var default_expression: String = "flat"

## Peta "<Karakter>/<ekspresi>" (mis. "Disa/happy") ke tekstur potret.
@export var portraits: Dictionary = {}


## Ambil tekstur potret untuk `character` dengan `expression` tertentu.
##
## Jatuh balik ke `default_expression` karakter tersebut; `null` bila karakter
## tidak punya potret sama sekali.
func get_portrait(character: String, expression: String = "") -> Texture2D:
	var character_key: String = character.strip_edges()
	if character_key.is_empty():
		return null
	var expression_key: String = expression.strip_edges().to_lower()
	if expression_key.is_empty():
		expression_key = default_expression
	var texture: Texture2D = _lookup(character_key, expression_key)
	if texture == null:
		texture = _lookup(character_key, default_expression)
	return texture


func _lookup(character: String, expression: String) -> Texture2D:
	var value: Variant = portraits.get("%s/%s" % [character, expression])
	if value is Texture2D:
		return value as Texture2D
	# Dukung juga nilai berupa path string (untuk pemetaan dari JSON).
	if value is String and not (value as String).is_empty():
		if ResourceLoader.exists(value as String):
			return load(value as String) as Texture2D
	return null
