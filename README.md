# Spatial Hash 2D

![Spatial hash cells with a highlighted radius and 300 moving dots](docs/preview.png)

**Godot 4.3 · GDScript · [MIT](LICENSE) · Micky**  ·  [简体中文](README.zh-CN.md)

Find nearby points without spawning a physics body for every object. The grid maps each cell to the first point in a linked list, then checks exact distances only in the cells covered by the query.

## Try the demo

1. Clone this repository and import its `project.godot`, or copy [`addons/spatial_hash_2d/`](addons/spatial_hash_2d/) into an existing project's `addons/` directory.
2. Open [`addons/spatial_hash_2d/demo.tscn`](addons/spatial_hash_2d/demo.tscn) and press **F6**. The demo draws everything in code.

Move over the **300 dots**. Tinted cells show the search bounds and gold dots mark exact hits. Press **Space** or click **Pause** to freeze motion while you inspect neighbors. The sample project targets **60 FPS** and shows the engine reading during playback. Performance depends on your device and point density.

The [core script](addons/spatial_hash_2d/spatial_hash.gd) works on its own. To add an **Open Demo** shortcut to **Project → Tools**, enable **Spatial Hash 2D** under **Project → Project Settings → Plugins**.

## Query across a cell boundary

Attach this script to a **Node**. The first two points occupy different 64 px cells but are only 8 px apart. The output is `[1]` and a push of `(-0.5, 0)`.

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

Call `rebuild(points)` once per simulation step. It copies the positions, so you can update your own array without changing the queries for that step. Choose the cell size when constructing the grid. Negative coordinates use floor division.

`query_into(center, radius, hits, skip)` clears and reuses a typed index array. The radius includes its edge and `skip` defaults to −1. Multiply `separation(index, radius)` by your acceleration and frame time before adding it to velocity. The vector length is capped at 1. Dense clusters increase the work per query.

## Starter vs Full Pro Starter Kit

| | Starter · MIT | [ChronoSwarm · Full Pro Starter Kit](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit) |
| --- | --- | --- |
| Scope | Neighbor queries and separation | Playable bullet-heaven survival |
| Included | 300 points on one Control | Horde survivor game project |
| Price | Free | **[$9.99 on itch.io](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit)** |

Use the grid for your own simulation. For a playable horde survivor project, start with **[ChronoSwarm — Godot 4 Bullet-Heaven & Horde Survivor Starter Kit](https://lsk12345.itch.io/chronoswarm-godot4-survivor-kit)**.

The MIT license covers the files in this repository. The separate kit has its own terms on itch.io.

[More from Micky](https://lsk12345.itch.io)
