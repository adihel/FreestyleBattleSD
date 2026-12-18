extends Control
class_name MainDashboard

# --- REFERENCIAS DE LA INTERFAZ ---
@onready var aka_label: Label = $Header/AkaLabel
@onready var coins_label: Label = $Header/CoinsLabel
@onready var rep_label: Label = $Header/RepLabel
@onready var character_sprite: Sprite2D = $CenterStage/CharacterSprite

# Botones de navegación
@onready var battle_1v1_button: Button = $Navigation/Battle1v1Button
@onready var battle_4x4_button: Button = $Navigation/Battle4x4Button
@onready var closet_button: Button = $Navigation/ClosetButton

var player_data: Dictionary = {}

func _ready() -> void:
	load_player_profile()
	update_dashboard_ui()
	
	# Conexión de eventos de botones
	battle_1v1_button.pressed.connect(_on_battle_1v1_pressed)
	battle_4x4_button.pressed.connect(_on_battle_4x4_pressed)
	closet_button.pressed.connect(_on_closet_pressed)

func load_player_profile() -> void:
	# Verifica si existe el archivo de perfil local
	if FileAccess.file_exists("user://player_profile.dat"):
		var file = FileAccess.open("user://player_profile.dat", FileAccess.READ)
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			player_data = json.data
	else:
		# Perfil por defecto en caso de no encontrar datos guardados
		player_data = {
			"aka": "MC Principiante",
			"coins": 50,
			"rep_points": 0,
			"avatar_id": 0
		}

func update_dashboard_ui() -> void:
	if aka_label:
		aka_label.text = "AKA: " + str(player_data.get("aka", "MC Anonimo"))
	if coins_label:
		coins_label.text = "🪙 " + str(player_data.get("coins", 0))
	if rep_label:
		rep_label.text = "🔥 REP: " + str(player_data.get("rep_points", 0))

# --- ACCIONES DE NAVEGACIÓN ---
func _on_battle_1v1_pressed() -> void:
	# Carga la batalla en modo 1v1 Libre
	get_tree().change_scene_to_file("res://node_2d.tscn")

func _on_battle_4x4_pressed() -> void:
	# Carga la batalla en modo 4x4 Temático
	get_tree().change_scene_to_file("res://node_2d.tscn")

func _on_closet_pressed() -> void:
	# Espacio reservado para abrir el armario/personalización SD
	print("Abriendo Armario de Personalización SD...")
