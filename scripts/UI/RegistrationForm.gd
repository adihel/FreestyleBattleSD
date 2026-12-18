extends Control
class_name RegistrationForm

# Referencias a la UI
@onready var aka_input: LineEdit = $VBoxContainer/AkaInput
@onready var avatar_preview: TextureRect = $VBoxContainer/AvatarPreview
@onready var confirm_button: Button = $VBoxContainer/ConfirmButton

# Datos del usuario creados en el registro
var selected_avatar_index: int = 0
var avatar_list: Array[String] = [
	"res://assets/sprites/avatars/mc_sd_1.png",
	"res://assets/sprites/avatars/mc_sd_2.png",
	"res://assets/sprites/avatars/mc_sd_3.png"
]

func _ready() -> void:
	confirm_button.pressed.connect(_on_confirm_pressed)
	update_avatar_preview()

func _on_next_avatar_pressed() -> void:
	selected_avatar_index = (selected_avatar_index + 1) % avatar_list.size()
	update_avatar_preview()

func update_avatar_preview() -> void:
	# Carga dinámicamente el sprite del avatar seleccionado
	if ResourceLoader.exists(avatar_list[selected_avatar_index]):
		avatar_preview.texture = load(avatar_list[selected_avatar_index])

func _on_confirm_pressed() -> void:
	var aka_name = aka_input.text.strip_edges()
	
	if aka_name.is_empty():
		aka_name = "MC Anonimo"
		
	# Guardar datos del perfil de forma local
	var profile_data = {
		"aka": aka_name,
		"avatar_id": selected_avatar_index,
		"coins": 100,
		"rep_points": 0
	}
	
	save_user_profile(profile_data)
	
	# Transición al Main Dashboard
	get_tree().change_scene_to_file("res://scenes/UI/MainDashboard.tscn")

func save_user_profile(data: Dictionary) -> void:
	var file = FileAccess.open("user://player_profile.dat", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()
