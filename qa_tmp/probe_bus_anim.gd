extends Node
func _ready() -> void:
	DisplayServer.window_set_size(Vector2i(640, 360))
	var p: Node2D = (load("res://scenes/levels/lvl_prolog.tscn") as PackedScene).instantiate() as Node2D
	p.set_script(null)
	add_child(p)
	var anim: AnimatedSprite2D = p.get_node("Bus/Sprite") as AnimatedSprite2D
	print("[ANIM] playing=", anim.is_playing(), " anim=", anim.animation, " speed=", anim.sprite_frames.get_animation_speed("idle"), " loop=", anim.sprite_frames.get_animation_loop("idle"))
	for i: int in 8:
		print("[ANIM] t=", i, " frame=", anim.frame)
		await get_tree().create_timer(0.15).timeout
	get_tree().quit()
