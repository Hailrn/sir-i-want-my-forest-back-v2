extends CanvasLayer
## ui_dialogue_balloon — balon dialog (Sprint 1, Prompt 03).
##
## Memakai komponen bawaan Dialogue Manager (`DialogueLabel`,
## `DialogueResponsesMenu`) alih-alih sistem dialog sendiri. Menampilkan potret
## pembicara (placeholder bila `portrait` kosong), nama pembicara, teks, tombol
## lanjut, dan daftar pilihan.
##
## Sinyal global: memancarkan `SignalBus.dialog_started` saat dialog mulai dan
## `SignalBus.dialog_ended` saat balon ditutup.

## Slot potret pembicara. Placeholder dipakai bila kosong (AGENTS.md §2).
@export var portrait: Texture2D:
	set(value):
		portrait = value
		_update_portrait()

## Aksi untuk melanjutkan dialog.
@export var next_action: StringName = &"ui_accept"
## Aksi untuk melewati animasi ketik teks.
@export var skip_action: StringName = &"ui_cancel"

@onready var balloon: Control = %Balloon
@onready var portrait_rect: TextureRect = %Portrait
@onready var portrait_placeholder: ColorRect = %PortraitPlaceholder
@onready var character_label: Label = %CharacterLabel
@onready var dialogue_label: DialogueLabel = %DialogueLabel
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu
@onready var continue_button: Button = %ContinueButton

var dialogue_resource: DialogueResource
var start_from_cue: String = ""
var temporary_game_states: Array = []
var is_waiting_for_input: bool = false

var _closed: bool = false

var dialogue_line: DialogueLine:
	set(value):
		if value:
			dialogue_line = value
			apply_dialogue_line()
		else:
			_close_balloon()
	get:
		return dialogue_line


func _ready() -> void:
	balloon.hide()
	_update_portrait()
	if responses_menu.next_action.is_empty():
		responses_menu.next_action = next_action
	continue_button.pressed.connect(_on_continue_pressed)
	responses_menu.response_selected.connect(_on_response_selected)


## Mulai dialog dari `with_dialogue_resource` (opsional) atau resource scene ini.
func start(with_dialogue_resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []) -> void:
	temporary_game_states = [self] + extra_game_states
	if is_instance_valid(with_dialogue_resource):
		dialogue_resource = with_dialogue_resource
	if not cue.is_empty():
		start_from_cue = cue
	show()
	SignalBus.dialog_started.emit()
	dialogue_line = await dialogue_resource.get_next_dialogue_line(start_from_cue, temporary_game_states)


## Terapkan [DialogueLine] ke tampilan balon.
func apply_dialogue_line() -> void:
	is_waiting_for_input = false
	balloon.show()
	character_label.visible = not dialogue_line.character.is_empty()
	character_label.text = dialogue_line.character
	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line
	responses_menu.hide()
	responses_menu.responses = dialogue_line.responses
	continue_button.hide()

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		dialogue_label.type_out()
		await dialogue_label.finished_typing

	if dialogue_line.responses.size() > 0:
		responses_menu.show()
		responses_menu.focus_first_item()
	else:
		is_waiting_for_input = true
		continue_button.show()


## Lanjut ke baris berikutnya.
func next(next_id: String) -> void:
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


func _close_balloon() -> void:
	if _closed:
		return
	_closed = true
	SignalBus.dialog_ended.emit()
	if owner == null:
		queue_free()
	else:
		hide()


func _update_portrait() -> void:
	if not is_node_ready():
		return
	portrait_rect.texture = portrait
	portrait_rect.visible = portrait != null
	portrait_placeholder.visible = portrait == null


func _unhandled_input(event: InputEvent) -> void:
	if not balloon.visible:
		return
	if dialogue_label.is_typing:
		var clicked: bool = event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT
		if event.is_action_pressed(skip_action) or clicked:
			get_viewport().set_input_as_handled()
			dialogue_label.skip_typing()
		return
	if is_waiting_for_input and event.is_action_pressed(next_action):
		get_viewport().set_input_as_handled()
		next(dialogue_line.next_id)


func _on_continue_pressed() -> void:
	if is_waiting_for_input:
		next(dialogue_line.next_id)


func _on_response_selected(response: DialogueResponse) -> void:
	next(response.next_id)
