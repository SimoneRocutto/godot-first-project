extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collected_sound: AudioStreamPlayer2D = $CollectedSound
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

signal collected


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_body_entered(_body: Node2D) -> void:
	collected_sound.play()
	animated_sprite_2d.animation = "collected"
	collected.emit()
	# Aka run this only when it's safe to do so (we're done with the collision)
	call_deferred("_disable_collision")

func _disable_collision() -> void:
	collision_shape_2d.disabled = true
	

func _on_animated_sprite_2d_animation_looped() -> void:
	if animated_sprite_2d.animation == "collected":
		# Makes the biggie cali sound finish
		await get_tree().create_timer(2.5).timeout 
		queue_free()
