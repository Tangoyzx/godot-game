# 2D 像素平台跳跃原型

基于 Godot 4.6 + GDScript 的横版平台跳跃最小可运行原型（MVP），聚焦**玩家移动**与**TileMap 地形碰撞**。

## 运行

1. 用 Godot 4.6 打开 `game/project.godot`
2. 首次打开时 Godot 会自动导入 `assets/*.png` 并生成 UID
3. 直接按 F5 运行（主场景已配置为 `res://scenes/main.tscn`）

## 操作

| 按键 | 作用 |
|---|---|
| A / ← | 左移 |
| D / → | 右移 |
| Space / J | 跳跃（长按跳更高，松开立即减速上升） |

## 分辨率约定

- **渲染分辨率**：`320 × 180`（视口），窗口默认 `1280 × 720`（4× 整数放大）
- **Tile 尺寸**：`16 × 16`
- 一屏约 `20 × 11` 个瓦片

## 目录结构

```
game/
├── project.godot                # 项目设置（视口、像素过滤、输入映射、物理层）
├── assets/
│   ├── tiles.png                # 4 格图集（16x16 × 4）：泥土/草/石头/单向平台
│   └── player.png               # 12x16 蓝色占位
├── resources/
│   └── tileset.tres             # TileSet 资源，含 1 个 physics_layer 和 one-way 配置
└── scenes/
    ├── main.tscn / main.gd      # 主场景 + 关卡构建脚本
    └── player/
        ├── player.tscn          # CharacterBody2D + Sprite2D + Camera2D
        └── player.gd            # 移动/跳跃控制器
```

## 瓦片图集坐标约定

| atlas_coords | 作用 | 碰撞 |
|---|---|---|
| (0, 0) | 泥土（棕） | 实心方形 |
| (1, 0) | 草顶泥土（草绿顶） | 实心方形 |
| (2, 0) | 石头（深灰） | 实心方形 |
| (3, 0) | 单向平台（黄条） | 一整格 + one_way=true |

在 `main.gd` 中用 `tile_map.set_cell(Vector2i(x, y), 0, atlas)` 来绘制关卡。

## 物理层

| Layer | 名称 | 用途 |
|---|---|---|
| 1 | world | TileMap 瓦片所在层 |
| 2 | player | 玩家所在层（mask = world） |

## 玩家控制器特性（`player.gd`）

- 地面/空中分离的加速与摩擦
- 变高度跳跃（松开跳跃键立即压低上升速度）
- 土狼时间（`coyote_time = 0.08s`）：离开平台后的缓冲跳跃窗口
- 跳跃输入缓冲（`jump_buffer_time = 0.1s`）：提前按跳跃键仍可生效
- 下落重力加成（`fall_gravity_scale = 1.4`）：更扎实的落地手感
- 最大下落速度夹紧

所有数值都是 `@export`，可在 Inspector 里实时调。

## 下一步可扩展方向

- 斜坡瓦片（碰撞多边形改三角形，配合 `floor_max_angle`）
- Terrain 自动贴图（减少手绘负担）
- `Area2D` 拾取物 / 伤害区 / 终点
- 多层 `TileMapLayer`（前/中/后景、装饰层）
- 移动平台 `AnimatableBody2D`
- `Light2D` + `CanvasModulate` 光照
- 替换占位素材为正式美术
