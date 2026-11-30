extends Control
signal navigate(app: String, target: String)
signal call_requested(contact: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
const Data = preload("res://scripts/phone/phone_data.gd")
var model
var thread_id := ""
var messages: VBoxContainer
var options: VBoxContainer
var scroll: ScrollContainer
var hint: Label
var message_count := -1
var choice_key := ""
func configure(value, target: String = "") -> void:
 model=value
 thread_id=target

func _ready() -> void:
 var column := UI.column(self,14,10)
 var thread: Dictionary = model.state.threads[thread_id]
 var header := UI.header(column,thread.title,func(): navigate.emit("messages",""))
 if model.can_call(thread.contact): header.add_child(UI.icon_button("calls",func(): call_requested.emit(thread.contact),"Позвонить"))
 hint=UI.label("",17,UI.MUTED)
 column.add_child(hint)
 scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 column.add_child(scroll)
 messages=VBoxContainer.new()
 messages.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 messages.add_theme_constant_override("separation",12)
 scroll.add_child(messages)
 options=VBoxContainer.new()
 options.add_theme_constant_override("separation",8)
 column.add_child(options)
 refresh()

func refresh() -> void:
 if not is_instance_valid(messages): return
 var thread: Dictionary = model.state.threads[thread_id]
 hint.text="Нет связи · история доступна" if not model.online() else "Сообщение отправляется…" if thread.waiting else thread.subtitle
 if message_count != thread.messages.size():
  var old_scroll: int = scroll.scroll_vertical
  var stick: bool = message_count<0 or scroll.get_v_scroll_bar().max_value-scroll.scroll_vertical-scroll.size.y<55
  UI.clear(messages)
  for message: Dictionary in thread.messages: add_message(message)
  message_count=thread.messages.size()
  restore_scroll.call_deferred(old_scroll,stick)
 else:
  for row: Node in messages.get_children():
   if row.has_meta("delivery_label"):
    var message_id: String = row.get_meta("message_id")
    for message: Dictionary in thread.messages:
     if message.id == message_id: row.get_meta("delivery_label").text=stamp(message)
 var available: Array = model.choices(thread_id)
 var key := JSON.stringify([available,thread.waiting,model.online()])
 if key != choice_key:
  choice_key=key
  UI.clear(options)
  for option: Dictionary in available:
   var button := UI.primary(option.text,func(): model.choose(thread_id,option.id),Color(model.profile().accent))
   button.add_theme_font_size_override("font_size",21)
   options.add_child(button)
  if thread.waiting: options.add_child(UI.label("Доставим, когда появится связь" if not model.online() else "Ожидаем ответ…",17,UI.MUTED,true))
  elif available.is_empty(): options.add_child(UI.label("История переписки" if thread.done else "",17,UI.MUTED))

func stamp(message: Dictionary) -> String:
 return message.time + ("  ◷" if message.delivery == "pending" else "  ✓✓" if message.sender == "self" else "")

func add_message(message: Dictionary) -> void:
 var row := HBoxContainer.new()
 row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 messages.add_child(row)
 var own: bool = message.sender == "self"
 var spacer := Control.new()
 spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 if own: row.add_child(spacer)
 var bubble := PanelContainer.new()
 bubble.custom_minimum_size.x=292
 var color := Color(model.profile().accent).lerp(Color.WHITE,0.72) if own else Color.WHITE
 bubble.add_theme_stylebox_override("panel",UI.style(color,17,13))
 row.add_child(bubble)
 if not own: row.add_child(spacer)
 var stack := VBoxContainer.new()
 stack.add_theme_constant_override("separation",7)
 bubble.add_child(stack)
 if not own: stack.add_child(UI.label(message.author,16,Color(model.profile().accent).darkened(0.4)))
 stack.add_child(UI.label(message.body,22,UI.INK,true))
 if message.image=="walk_photo":
  for index: int in range(2):
   var photo = preload("res://scripts/phone/ui/photo_attachment.gd").new()
   photo.photo_index=index
   photo.framing=Vector2(float(model.state.flags.get("walk_camera_x",.5)),float(model.state.flags.get("walk_camera_y",.5)))
   photo.zoom=float(model.state.flags.get("walk_camera_zoom",1))
   stack.add_child(photo)
 if message.image == "meme":
  var picture := TextureRect.new()
  picture.texture=load(Data.MEME)
  picture.custom_minimum_size=Vector2(256,186)
  picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  stack.add_child(picture)
 var time := UI.label(stamp(message),14,UI.MUTED)
 time.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 stack.add_child(time)
 row.set_meta("delivery_label",time)
 row.set_meta("message_id",message.id)

func restore_scroll(previous: int, stick: bool) -> void:
 if is_instance_valid(scroll): scroll.scroll_vertical=int(scroll.get_v_scroll_bar().max_value) if stick else previous
