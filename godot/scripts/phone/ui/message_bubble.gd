extends HBoxContainer
## Message presentation only: delivery and branching belong to PhoneState.
const UI = preload("res://scripts/phone/ui/ui.gd")
const Data = preload("res://scripts/phone/phone_data.gd")
var model
var message: Dictionary
var delivery_stamp: String


func configure(value, item: Dictionary, stamp: String) -> void:
	model = value
	message = item
	delivery_stamp = stamp


func _ready() -> void:
	var own: bool = message.sender == "self"
	var accent = Color(model.profile().accent)
	$Before.visible = own
	$After.visible = not own
	$Bubble.add_theme_stylebox_override("panel", UI.style(accent.lerp(Color.WHITE, 0.72) if own else Color.WHITE, 17, 13))
	%Author.visible = not own
	%Author.text = message.author
	%Author.add_theme_color_override("font_color", accent.darkened(0.4))
	%Body.text = message.body
	%Attachments.visible = message.image in ["walk_photo", "meme"]
	if message.image == "walk_photo":
		for index: int in range(2):
			var photo = preload("res://scripts/phone/ui/photo_attachment.gd").new()
			photo.photo_index = index
			photo.framing = Vector2(float(model.state.flags.get("walk_camera_x", 0.5)), float(model.state.flags.get("walk_camera_y", 0.5)))
			photo.zoom = float(model.state.flags.get("walk_camera_zoom", 1))
			%Attachments.add_child(photo)
	elif message.image == "meme":
		var picture = TextureRect.new()
		picture.texture = load(Data.MEME)
		picture.custom_minimum_size = Vector2(256, 186)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		%Attachments.add_child(picture)
	%Stamp.text = delivery_stamp
	set_meta("delivery_label", %Stamp)
	set_meta("message_id", message.id)
