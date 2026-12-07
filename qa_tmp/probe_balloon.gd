extends SceneTree
## Probe: render tiap potret Disa dengan/tanpa potret untuk verifikasi layout
## (bbox pixel dibandingkan di Python). Juga cetak rect kontrol & bingkai.

const SHOTS := {
	"flat": "res://assets/Disa/portrait_flat.png",
	"happy": "res://assets/Disa/portrait_happy.png",
	"angry": "res://assets/Disa/portrait_angy.png",
	"confused": "res://assets/Disa/portrait_confuse.png",
}


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	_run.call_deferred()


func _run() -> void:
	var host := Node.new()
	root.add_child(host)

	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.12, 0.15)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := CanvasLayer.new()
	l.layer = -1
	host.add_child(l)
	l.add_child(bg)

	var b: CanvasLayer = (load("res://scenes/ui/ui_dialogue_balloon.tscn") as PackedScene).instantiate() as CanvasLayer
	host.add_child(b)
	await process_frame
	b.show()
	b.get_node("Balloon").show()
	b.get_node("Balloon/Panel/TextBox/VBox/CharacterLabel").text = "Disa"
	b.get_node("Balloon/Panel/TextBox/VBox/DialogueLabel").text = "Contoh teks dialog untuk pemeriksaan tata letak potret."
	await process_frame

	var panel: Control = b.get_node("Balloon/Panel")
	var frame: Control = b.get_node("Balloon/Panel/PortraitFrame")
	var pv: TextureRect = b.get_node("Balloon/Panel/PortraitFrame/Portrait")
	print("[RECT] panel=", panel.get_global_rect(), " frame=", frame.get_global_rect())
	for key: String in SHOTS:
		b.portrait = load(SHOTS[key])
		await process_frame
		await process_frame
		var gr: Rect2 = pv.get_global_rect()
		print("[PORTRAIT] ", key, " ctrl=", gr, " scale=", pv.scale, " min=", pv.get_combined_minimum_size())
		pv.visible = true
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://qa_tmp/shot_%s_on.png" % key)
		pv.visible = false
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://qa_tmp/shot_%s_off.png" % key)
		pv.visible = true
	print("[SHOT] done")
	quit()
