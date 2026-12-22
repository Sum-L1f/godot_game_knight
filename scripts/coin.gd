extends Area2D

@onready var game_manager: Node = %GameManager
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var collected=false
func _on_body_entered(body: Node2D) -> void:
	if collected:
		return
	collected=true
	set_deferred("monitorable",false)
	set_deferred("monitoring",false)
	game_manager.add_point()
	animation_player.play("pickup")
	await animation_player.animation_finished
	queue_free()
