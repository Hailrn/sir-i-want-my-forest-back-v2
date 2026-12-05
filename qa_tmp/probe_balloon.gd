extends Node
## Probe: tiap potret Disa harus punya garis bawah SAMA (rata dengan border).

const SHOTS := {
	"flat": "res://assets/Disa/portrait_flat.png",
	"happy": "res://assets/Disa/portrait_happy.png",
	"angry": "res://assets/Disa/portrait_angy.png",
	"confused": "res://assets/Disa/portrait_confuse.png",
}

func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	_run.call_deferred()


func _run() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.12, 0.15)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := CanvasLayer.new(); l.layer = -1; add_child(l); l.add_child(bg)

	var b: CanvasLayer = (load("res://scenes/ui/ui_dialogue_balloon.tscn") as PackedScene).instantiate() as CanvasLayer
	add_child(b)
	await get_tree().process_frame
	b.show()
	b.get_node("Balloon").show()
	b.get_node("Balloon/Panel/TextBox/VBox/CharacterLabel").text = "Disa"
	await get_tree().process_frame

	var panel: Control = b.get_node("Balloon/Panel")
	var pv: TextureRect = b.get_node("Balloon/Panel/PortraitFrame/Portrait")
	print("[BORDER] panel=", panel.get_global_rect())
	for key: String in SHOTS:
		b.portrait = load(SHOTS[key])
		await get_tree().process_frame
		await get_tree().process_frame
		var gr: Rect2 = pv.get_global_rect()
		print("[PORTRAIT] ", key, " ctrl=", gr, " bottom=", gr.end.y, " (panel_top=", panel.get_global_rect().position.y, ")")
	await get_tree().create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://qa_tmp/shot_balloon.png")
	print("[SHOT] done")
	get_tree().quit()
