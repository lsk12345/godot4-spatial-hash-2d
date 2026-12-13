@tool
extends EditorPlugin

const MENU := "Micky · Spatial Hash 2D · Open Demo"
const SCENE := "res://addons/spatial_hash_2d/demo.tscn"


func _enter_tree() -> void:
	add_tool_menu_item(MENU, _open_demo)


func _exit_tree() -> void:
	remove_tool_menu_item(MENU)


func _open_demo() -> void:
	EditorInterface.open_scene_from_path(SCENE)
