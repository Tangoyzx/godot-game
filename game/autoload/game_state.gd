extends Node

## 游戏全局状态管理
## 负责：积分、道具收集等跨场景数据
## 已注册为 Autoload，全局可直接使用 GameState

signal score_changed(new_score: int)

var score: int = 0:
	set(value):
		score = value
		score_changed.emit(score)


func add_score(amount: int) -> void:
	score += amount


func reset() -> void:
	score = 0
