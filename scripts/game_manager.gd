extends CanvasLayer
var score=0
@onready var score_label: Label = $ScoreLabel
signal double_jump
const DOUBLE_JUMP_SCORE=8
var double_jump_unlocked=false
func _ready():
	score_label.position=Vector2(20,20)

func add_point():
	score+=1
	score_label.text="You collected "+str(score)+" coins."
	if not double_jump_unlocked and score >=DOUBLE_JUMP_SCORE:
		double_jump_unlocked=true
		double_jump.emit()
