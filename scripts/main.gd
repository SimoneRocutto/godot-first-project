extends Node2D
@onready var score_label: Label = $HUD/ScorePanel/ScoreLabel
@onready var fade: ColorRect = $HUD/Fade
@onready var background_music: AudioStreamPlayer2D = $BackgroundMusic

var score: int = 0
var safe_score: int = 0
var level: int = 1
var current_level_root: Node = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
	await _load_level(level, false, true)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
# ---------------------------
# LEVEL MANAGEMENT
# ---------------------------
func _load_level(level_number: int, reset_score: bool = false, first_load: bool = false) -> void:
	if !first_load:
		await _fade(1.0)

	if reset_score:
		set_score(safe_score)
	
	safe_score = score
	
	if current_level_root:
		current_level_root.queue_free()
	# Change level
	var level_path = "res://scenes/levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	await _fade(0.0)
	
func _setup_level(level_root) -> void:
	# Connect exit
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)

	# Connect apples
	var apples = level_root.get_node_or_null("Apples")
	if apples:
		for apple in apples.get_children():
			apple.collected.connect(increase_score)

	# Connect maria
	var maria = level_root.get_node_or_null("Maria")
	print(maria)
	if maria:
		maria.collected.connect(win)

	# Connect enemies
	var enemies = level_root.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.player_died.connect(_on_player_died)

# ---------------------------
# SIGNAL HANDLERS
# ---------------------------
func _on_player_died(body) -> void:
	body.die()
	await _load_level(level, true)
	
func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level += 1
		body.can_move = false
		print(level)
		await _load_level(level)

func increase_score() -> void:
	set_score(score + 1)
	
func set_score(new_score) -> void:
	score = new_score
	score_label.text = "SCORE: %s" % score
	
# ---------------------------
# FADE
# ---------------------------
func _fade(to_alpha: float) -> void:
	# Tween allows transitioning between two states
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 1.5)
	await tween.finished
	
# WIN

func win(body) -> void:
	background_music.stop()
	body.can_move = false
	
