# Spatial Hash 2D

![空间哈希网格中的 300 个圆点和高亮的圆形查询范围](docs/preview.png)

**Godot 4.3 · GDScript · [MIT](LICENSE) · Micky**  ·  [English](README.md)

查找邻近点时，无需为每个对象创建物理节点。网格按单元格保存链表头索引，只对查询范围内的候选点做精确距离判断。

## 运行演示

1. 克隆本仓库并导入 `project.godot`，或把 [`addons/spatial_hash_2d/`](addons/spatial_hash_2d/) 复制到已有项目的 `addons/` 目录。
2. 打开 [`addons/spatial_hash_2d/demo.tscn`](addons/spatial_hash_2d/demo.tscn)，按 **F6** 运行。所有画面均由代码绘制。

在 **300 个圆点**上移动指针。浅色方格表示查询覆盖区域，金色圆点表示半径内的结果。按 **空格** 或点击 **Pause** 可暂停运动，暂停后仍能查询。示例工程的目标是 **60 FPS**，运行时显示引擎读数，实际表现会随设备和点密度变化。

[核心脚本](addons/spatial_hash_2d/spatial_hash.gd) 可以独立使用。如需在「项目 → 工具」菜单增加 **Open Demo** 快捷入口，可在「项目 → 项目设置 → 插件」中启用 **Spatial Hash 2D**。

## 跨单元格查询

把脚本挂到 **Node** 上。前两个点位于不同的 64 像素格内，间距只有 8 像素。输出索引为 `[1]`，分离向量为 `(-0.5, 0)`。

```gdscript
extends Node

const Spatial := preload("res://addons/spatial_hash_2d/spatial_hash.gd")
var grid := Spatial.new(64.0)
var hits: Array[int] = []


func _ready() -> void:
	var points := PackedVector2Array([Vector2(60, 8), Vector2(68, 8), Vector2(220, 8)])
	grid.rebuild(points)
	grid.query_into(points[0], 16.0, hits, 0)
	print(hits)
	print(grid.separation(0, 16.0))
```

每个模拟步调用一次 `rebuild(points)`。它会复制坐标，在本轮查询中更新原数组也不会影响结果。构造网格时可以设置格子边长，负坐标向下取整。

`query_into(center, radius, hits, skip)` 清空并复用整型索引数组，包含半径边界，默认排除索引为 −1。将 `separation(index, radius)` 的结果乘以加速度与帧间隔，再加到速度上。分离向量长度上限为 1，点越集中，局部查询开销越高。

## Starter 与 Full Pro Starter Kit 对比

| | Starter · MIT | [ChronoSwarm · Full Pro Starter Kit](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit) |
| --- | --- | --- |
| 功能 | 邻近点查询和局部分离 | 可玩的弹幕生存玩法 |
| 内容 | 单个 Control 绘制 300 个圆点 | 包含群体生存玩法的游戏工程 |
| 价格 | 免费 | **[itch.io · $9.99](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit)** |

自建群体模拟可以直接使用网格。需要可玩的弹幕生存工程，可查看 **[ChronoSwarm — Godot 4 Bullet-Heaven & Horde Survivor Starter Kit](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit)**。

本仓库中的文件按 MIT 许可发布。另售工程的许可条款以其 itch.io 页面为准。

[浏览 Micky 的其他作品](https://lsk12345.itch.io)
