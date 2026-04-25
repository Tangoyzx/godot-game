extends Area2D

## 道具基类
## 提供：碰撞检测、收集触发、自销毁

signal collected()


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_on_collect(body)


func _on_collect(collector: Node) -> void:
	collected.emit()
	queue_free()
