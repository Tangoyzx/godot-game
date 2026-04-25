extends Label
class_name ScoreUI

## 积分显示 UI
## 功能：监听积分变化并更新显示


func _ready() -> void:
	GameState.score_changed.connect(_on_score_changed)
	_update_text(GameState.score)


func _on_score_changed(new_score: int) -> void:
	_update_text(new_score)


func _update_text(score: int) -> void:
	text = "积分: %d" % score
