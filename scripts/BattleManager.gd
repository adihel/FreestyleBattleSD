extends Node2D
class_name BattleManager

# --- CONFIGURACIÓN DE LA BATALLA ---
@export var bpm: float = 90.0
@export var mic_sensitivity: float = 0.04
@export var public_bar_max: float = 100.0

enum GameMode { ONE_VS_ONE, FOUR_BY_FOUR }
enum ThemeType { FREE, RANDOM_WORD }

@export var current_mode: GameMode = GameMode.FOUR_BY_FOUR
@export var current_theme_type: ThemeType = ThemeType.RANDOM_WORD

# --- REFERENCIAS A LAS ANIMACIONES ---
@onready var player_anim: AnimationPlayer = $Stage/Player/AnimationPlayer if has_node("Stage/Player/AnimationPlayer") else null
@onready var rival_anim: AnimationPlayer = $Stage/Rival/AnimationPlayer if has_node("Stage/Rival/AnimationPlayer") else null

# --- VARIABLES DE ESTADO ---
var public_dominance: float = 50.0
var time_per_beat: float = 0.0
var beat_timer: float = 0.0
var hit_window_size: float = 0.12
var is_in_hit_window: bool = false
var has_hit_this_beat: bool = false
var rival_attack_ready: bool = false
var beat_processed: bool = false

var beats_in_current_turn: int = 0
var current_turn: String = "PLAYER"
var active_word: String = ""

var words_database: Array[String] = [
	"TECNOLOGÍA", "EVOLUCIÓN", "CÓDIGO", "CALLE", "SISTEMA",
	"FUTURO", "MEMORIA", "CONEXIÓN", "PANTALLA", "UNIVERSO"
]

# Nodos UI y Audio
var beat_player: AudioStreamPlayer
var mic_effect: AudioEffectCapture

@onready var player_name_label: Label = $CanvasLayer/Control/PlayerName if has_node("CanvasLayer/Control/PlayerName") else null
@onready var rival_name_label: Label = $CanvasLayer/Control/RivalName if has_node("CanvasLayer/Control/RivalName") else null
@onready var player_hp_bar: ProgressBar = $CanvasLayer/Control/PlayerHP if has_node("CanvasLayer/Control/PlayerHP") else null
@onready var rival_hp_bar: ProgressBar = $CanvasLayer/Control/RivalHP if has_node("CanvasLayer/Control/RivalHP") else null
@onready var turn_label: Label = $CanvasLayer/Control/CenterBox/TurnLabel if has_node("CanvasLayer/Control/CenterBox/TurnLabel") else null
@onready var theme_label: Label = $CanvasLayer/Control/CenterBox/WordLabel if has_node("CanvasLayer/Control/CenterBox/WordLabel") else null

func _ready() -> void:
	initialize_timing()
	setup_audio_player()
	setup_microphone()

	if player_name_label and player_name_label.text.is_empty():
		player_name_label.text = "MC PLAYER"
	if rival_name_label and rival_name_label.text.is_empty():
		rival_name_label.text = "RIVAL MC"

	if player_hp_bar:
		player_hp_bar.max_value = public_bar_max
		player_hp_bar.value = public_dominance
	if rival_hp_bar:
		rival_hp_bar.max_value = public_bar_max
		rival_hp_bar.value = public_bar_max - public_dominance

	if current_theme_type == ThemeType.RANDOM_WORD:
		pick_new_word()
	elif theme_label:
		theme_label.text = "TEMÁTICA: LIBRE 🔥"

	if turn_label:
		turn_label.text = "TURNO: " + current_turn

func initialize_timing() -> void:
	if bpm <= 0.0:
		bpm = 90.0
	time_per_beat = 60.0 / bpm

func setup_audio_player() -> void:
	if beat_player == null:
		beat_player = AudioStreamPlayer.new()
		add_child(beat_player)

func setup_microphone() -> void:
	var bus_index = AudioServer.get_bus_index("Record")
	if bus_index == -1:
		bus_index = AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(bus_index, "Record")

	if AudioServer.get_bus_effect_count(bus_index) == 0:
		AudioServer.add_bus_effect(bus_index, AudioEffectCapture.new(), 0)

	mic_effect = AudioServer.get_bus_effect(bus_index, 0) as AudioEffectCapture

func _process(delta: float) -> void:
	if time_per_beat <= 0.0:
		initialize_timing()

	beat_timer += delta
	var current_beat_time = fmod(beat_timer, time_per_beat)
	var beat_end = time_per_beat - hit_window_size
	is_in_hit_window = current_beat_time < hit_window_size or current_beat_time > beat_end

	if current_beat_time < 0.08:
		if not beat_processed:
			beat_processed = true
			has_hit_this_beat = false
			on_beat_tick()
	else:
		beat_processed = false

	if current_turn == "PLAYER":
		var mic_volume = get_mic_volume()
		if mic_volume > mic_sensitivity and not has_hit_this_beat:
			evaluate_voice_input()
	elif current_turn == "RIVAL":
		if rival_attack_ready and current_beat_time > time_per_beat * 0.55:
			rival_attack_ready = false
			trigger_rival_attack()

	if player_hp_bar:
		player_hp_bar.value = lerp(player_hp_bar.value, public_dominance, delta * 5.0)
	if rival_hp_bar:
		rival_hp_bar.value = lerp(rival_hp_bar.value, public_bar_max - public_dominance, delta * 5.0)

func get_mic_volume() -> float:
	if mic_effect and mic_effect.get_frames_available() > 0:
		var buffer = mic_effect.get_buffer(mic_effect.get_frames_available())
		var max_vol: float = 0.0
		for sample in buffer:
			var val = abs(sample.x)
			if val > max_vol:
				max_vol = val
		return max_vol
	return 0.0

func evaluate_voice_input() -> void:
	has_hit_this_beat = true

	if is_in_hit_window:
		public_dominance = clamp(public_dominance + 5.0, 0.0, public_bar_max)
		if player_anim and player_anim.has_animation("attack"):
			player_anim.play("attack")
	else:
		public_dominance = clamp(public_dominance - 1.5, 0.0, public_bar_max)

func trigger_rival_attack() -> void:
	if current_turn != "RIVAL":
		return

	var dmg = randf_range(4.0, 11.0)
	public_dominance = clamp(public_dominance - dmg, 0.0, public_bar_max)

	if rival_anim and rival_anim.has_animation("attack"):
		rival_anim.play("attack")

func on_beat_tick() -> void:
	beats_in_current_turn += 1
	if current_mode == GameMode.FOUR_BY_FOUR and beats_in_current_turn >= 4:
		switch_turn()

func switch_turn() -> void:
	beats_in_current_turn = 0
	current_turn = "RIVAL" if current_turn == "PLAYER" else "PLAYER"
	rival_attack_ready = current_turn == "RIVAL"

	if current_theme_type == ThemeType.RANDOM_WORD:
		pick_new_word()

	if turn_label:
		turn_label.text = "TURNO: " + current_turn

func pick_new_word() -> void:
	active_word = words_database.pick_random()
	if theme_label:
		theme_label.text = "PALABRA: " + active_word
