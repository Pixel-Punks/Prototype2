extends Control
## Scene for displaying opening logos, placards, or other images before a game.

## Defines the path to the next scene.
@export_file("*.tscn") var next_scene_path : String
## The list of images to show in the opening sequence.
@export var images : Array[Texture2D]
## The background color
@export var background_color : Color = Color("#34064f")
@export_category("Animations")
## The time for the image to fade in
@export var fade_in_time : float = 0.5
## The time for the image to fade out
@export var fade_out_time : float = 0.5
## The time to keep an image visible after fade-in and before fade-out.
@export var visible_time : float = 1.6
@export_category("Transitions")
## Delay before first image showing
@export var start_delay : float = 0.5
## Delay after last image fading
@export var end_delay : float = 0.5

var tween : Tween
var next_image_index : int = 0

func _load_next_scene() -> void:
	if !next_scene_path.is_empty() && ResourceLoader.exists(next_scene_path) :
		get_tree().change_scene_to_file(next_scene_path)
	get_tree().quit()
	

func _add_textures_to_container(textures: Array[Texture2D]) -> void:
	for texture in textures:
		var texture_rect : TextureRect = TextureRect.new()
		texture_rect.texture = texture
		texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_rect.modulate.a = 0.0
		$ImagesContainer.call_deferred("add_child", texture_rect)

func _show_next_image() -> void:
	_hide_previous_image()
	if next_image_index >= $ImagesContainer.get_child_count():
		_transition_out()
		return
	var texture_rect = $ImagesContainer.get_child(next_image_index)
	tween = create_tween()
	tween.tween_property(texture_rect, "modulate:a", 1.0, fade_in_time)
	await tween.finished
	next_image_index += 1
	_wait_and_fade_out(texture_rect)

func _hide_previous_image() -> void:
	if tween && tween.is_running():
		tween.stop()
	if $ImagesContainer.get_child_count() == 0:
		return
	var current_image = $ImagesContainer.get_child(next_image_index - 1)
	if current_image:
		current_image.modulate.a = 0.0

func _wait_and_fade_out(texture_rect : TextureRect) -> void:
	await get_tree().create_timer(visible_time, false).timeout
	tween = create_tween()
	tween.tween_property(texture_rect, "modulate:a", 0.0, fade_out_time)
	await tween.finished
	_show_next_image.call_deferred()

func _transition_in() -> void:
	await get_tree().create_timer(start_delay).timeout
	if next_image_index == 0:
		_show_next_image()

func _transition_out() -> void:
	await get_tree().create_timer(end_delay).timeout
	_load_next_scene()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RenderingServer.set_default_clear_color(background_color)
	_add_textures_to_container(images)
	_transition_in()
