# 项目结构约定（方式 A：按功能组织）

本项目采用 **按功能组织（feature-based）** 的目录结构，即每个游戏对象/场景独占一个文件夹，该对象专属的脚本、子资源与场景文件 **放在一起**。这是 Godot 社区和官方文档普遍推荐的做法。

> 对比的方式 B（"所有脚本单独放 `scripts/`"）在本项目**不采用**。

---

## 一、核心原则

1. **场景是第一公民**：`.tscn` 在哪，它专属的 `.gd / .tres / 音效 / 子场景` 就在哪。
2. **只被一个场景用的东西 → 跟场景放一起**；**被多个场景共用的东西 → 抽到顶层专用目录**。
3. **一个功能 = 一个文件夹**：删除/移动/重命名一个功能，只操作一个文件夹。
4. **文件与节点命名**：
   - 文件/文件夹：`snake_case`（例：`player.gd`、`slime_ai.gd`、`level_01.tscn`）
   - 节点名：`PascalCase`（例：`Player`、`TileMapLayer`、`CollisionShape2D`）
   - 类名（`class_name`）：`PascalCase`（例：`class_name HealthComponent`）

---

## 二、当前目录结构（现状）

```
godot-game/
├── docs/                              # 项目文档（本文件所在）
└── game/                              # Godot 工程根
    ├── project.godot                  # 项目配置
    ├── icon.svg
    ├── README.md                      # 运行说明、操作按键
    ├── autoload/                      # 全局单例脚本
    │   └── game_state.gd              # GameState（积分管理）
    ├── assets/                        # 美术/音频原始资源
    │   ├── player.png
    │   └── tiles.png
    ├── resources/                     # 跨场景复用的 .tres 资源
    │   └── tileset.tres
    └── scenes/                        # 场景 + 场景私有脚本
        ├── main.tscn
        ├── main.gd                    # 主场景私有脚本
        ├── player/
        │   ├── player.tscn
        │   └── player.gd              # 玩家私有脚本
        ├── items/                     # 道具系统
        │   ├── base_item.gd           # 道具基类
        │   ├── base_item.tscn
        │   └── coin/                  # 金币道具
        │       ├── coin.gd
        │       └── coin.tscn
        └── ui/                        # UI 系统
            ├── score_ui.gd            # 积分显示 UI
            └── score_ui.tscn
```

---

## 三、目录职责速查

| 目录 | 放什么 | 判断标准 |
|---|---|---|
| `game/scenes/<feature>/` | 场景 `.tscn` + 它专属的 `.gd / .tres / 子场景` | "只被这个场景用" |
| `game/assets/` | PNG、JPG、WAV、OGG 等**原始美术/音频** | 二进制资产 |
| `game/resources/` | 跨场景共享的 `.tres`（TileSet、主题、数据表） | 被 ≥ 2 个场景引用 |
| `game/autoload/` | **全局单例**脚本（GameState、EventBus、AudioBus） | 需在 Project Settings → Autoload 注册 |
| `game/components/` *(待建)* | 可挂载的**可复用组件脚本**（HealthComponent、HurtboxComponent） | 被多个对象 `add_child` 使用 |
| `game/systems/` *(待建)* | 跨场景的**系统类**（SaveSystem、InputBuffer、StateMachine 基类） | 无对应场景，但有业务逻辑 |
| `game/addons/` *(待建)* | 第三方插件 | Godot AssetLib 下载的插件 |
| `docs/` | 项目文档 | 所有非代码说明 |

> *(待建)* 的目录**按需创建**，不要提前建空目录。

---

## 四、扩展示例

### 新增一个游戏对象（敌人）

```
game/scenes/enemies/slime/
├── slime.tscn
├── slime.gd
├── slime_ai.gd                # 只 slime 用
└── hurt_effect.tscn           # 只 slime 用的受击特效
```

### 新增一个关卡

```
game/scenes/levels/
├── level_01.tscn
├── level_02.tscn
└── level_base.gd              # 若多关卡共用逻辑，放这一层
```

### 提取一个可复用组件（玩家和敌人都要血量）

```
game/components/
├── health_component.tscn
└── health_component.gd
```

使用时：在 `player.tscn` 和 `slime.tscn` 里 **实例化** `health_component.tscn` 作为子节点，而不是复制代码。

### 全局存档 / 事件总线

```
game/autoload/
├── game_state.gd              # class_name GameState
└── event_bus.gd               # class_name EventBus
```

建好后在 **Project → Project Settings → Autoload** 里注册，取名 `GameState`、`EventBus`，全局代码里可直接用。

---

## 五、决策流程（新加文件时对照）

```
需要新建一个脚本/资源？
│
├─ 它是否只服务于某一个场景？
│    ├─ 是 → 放到那个场景的文件夹里
│    └─ 否 ↓
│
├─ 它是否需要"挂载到多个场景节点"上？（组件化）
│    └─ 是 → game/components/<name>/
│
├─ 它是否是"跨场景的系统/服务"？
│    └─ 是 → game/systems/<name>/
│
├─ 它是否需要全局访问（单例）？
│    └─ 是 → game/autoload/ + 在 Project Settings 注册
│
└─ 它是否是共享的数据资源（.tres）？
     └─ 是 → game/resources/
```

---

## 六、不做的事（反例）

- **不要**建 `game/scripts/` 把所有 `.gd` 集中存放
- **不要**在 `game/scenes/` 根目录堆散文件（除 `main.tscn` 这类总入口外）
- **不要**在 `game/assets/` 里放 `.gd` 脚本或 `.tres` 资源
- **不要**用一个 "Utils.gd" 当万能工具箱，按职责拆分到 `systems/`
- **不要**提前建空目录占位

---

## 七、版本控制注意

- `game/.godot/`（已在 `.gitignore` 中）**不要**提交：是编辑器自动生成的缓存
- `*.import` 文件（Godot 资源元数据）**需要**提交
- `.tres / .tscn` 是文本，可正常走 code review；其中 `tile_map_data` 是 base64 二进制，diff 不可读，属正常现象

---

## 修订记录

| 日期 | 变更 |
|---|---|
| 2026-04-25 | 新增：道具系统（BaseItem + Coin）、积分系统（GameState + ScoreUI） |
| 2026-04-22 | 初版：确立方式 A，记录当前结构与扩展规则 |
