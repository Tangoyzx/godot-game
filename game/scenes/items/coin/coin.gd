extends Area2D

## 金币道具
## 功能：收集后增加积分

@export var score_value: int = 100
@export var coin_radius: float = 12.0
@export var coin_color: Color = Color(1, 0.84, 0, 1)


func _ready() -> void:
	print("金币已就绪，检测玩家...")
	body_entered.connect(_on_body_entered)


func _draw() -> void:
	# 绘制圆形金币
	draw_circle(Vector2.ZERO, coin_radius, coin_color)


func _on_body_entered(body: Node) -> void:
	print("检测到碰撞: ", body.name)
	if body.name == "Player":
		print("玩家收集金币！")
		queue_free()
		if GameState:
			print("GameState 存在，加分: ", score_value)
			GameState.add_score(score_value)
