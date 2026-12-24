extends Control
## Nhà kính: tường gỗ treo 4 biểu tượng mini game, sàn đá, 3 kệ gỗ. Các ô chậu (pot_slot)
## là con của node này và được xếp lên kệ mỗi khi kích thước thay đổi.

const ROWS := 3
const COLS := 5
const WALL := 0.16        # phần tường phía trên (tỉ lệ chiều cao)
const PLANK_H := 18.0

var slots: Array = []
var window_rects: Array = []   # vùng chạm của 4 biểu tượng mini game (biểu tượng + tên)

signal window_tapped(index: int)

const WINDOW_TITLES := ["Phòng thủ", "Ghép hoa", "Cờ caro", "TOEIC 600"]
const GAME_ICONS := [
	preload("res://art/minigame/icon_phong_thu.png"),
	preload("res://art/minigame/icon_ghep_hoa.png"),
	preload("res://art/minigame/icon_caro.png"),
	preload("res://art/minigame/icon_toeic.png"),
]
const FONT := preload("res://fonts/Lora-700.ttf")
var _press := Vector2.ZERO
var _pressed_idx := -1


func _icon_at(p: Vector2) -> int:
	for i in window_rects.size():
		if window_rects[i].grow(6).has_point(p):
			return i
	return -1


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press = event.position
			_pressed_idx = _icon_at(event.position)
			if _pressed_idx >= 0:
				queue_redraw()
		else:
			var was := _pressed_idx
			_pressed_idx = -1
			if was >= 0:
				queue_redraw()
			if event.position.distance_to(_press) < 24:
				var i := _icon_at(event.position)
				if i >= 0:
					window_tapped.emit(i)
					accept_event()
	elif event is InputEventMouseMotion and _pressed_idx >= 0 and event.position.distance_to(_press) >= 24:
		_pressed_idx = -1
		queue_redraw()


func add_slot(slot: Control) -> void:
	slots.append(slot)
	add_child(slot)
	_layout()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout()


func _shelf_area() -> Rect2:
	var top := size.y * WALL
	return Rect2(Vector2(28, top), Vector2(size.x - 56, size.y - top - 10))


func _row_height() -> float:
	return _shelf_area().size.y / ROWS


func _plank_y(r: int) -> float:
	var a := _shelf_area()
	return a.position.y + _row_height() * (r + 1) - PLANK_H - 6


func _layout() -> void:
	var a := _shelf_area()
	var cw := a.size.x / COLS
	var rh := _row_height()
	for i in slots.size():
		var r := i / COLS
		var c := i % COLS
		var s: Control = slots[i]
		s.position = Vector2(a.position.x + c * cw + 6, _plank_y(r) - rh + 22)
		s.size = Vector2(cw - 12, rh - 18)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var wall_h := h * WALL + 24
	# Sàn đá xếp chéo
	draw_rect(Rect2(0, 0, w, h), Color("8f9ea6"))
	var tile := 64.0
	var line := Color("7d8b93")
	var x := -h
	while x < w + h:
		draw_line(Vector2(x, wall_h), Vector2(x + (h - wall_h), h), line, 2.0)
		draw_line(Vector2(x, h), Vector2(x + (h - wall_h), wall_h), line, 2.0)
		x += tile
	# Tường gỗ
	draw_rect(Rect2(0, 0, w, wall_h), Color("7b5536"))
	var px := 0.0
	while px < w:
		draw_line(Vector2(px, 0), Vector2(px, wall_h), Color("6a472c"), 2.0)
		px += 46.0
	# 4 biểu tượng mini game treo trên tường
	window_rects.clear()
	var icon_s: float = clampf(wall_h - 22.0, 48.0, 110.0)
	var left := 26.0   # chừa chỗ cho dây leo ở mép trái
	var slot_w := (w - left - 8.0) / 4.0
	# cùng một kiểu cho cả 4: tính theo tên dài nhất
	var fs := 17 if slot_w >= 250.0 else 15
	var plate_w := 0.0
	for t in WINDOW_TITLES:
		plate_w = maxf(plate_w, FONT.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 18.0)
	var side := true
	if icon_s + 8.0 + plate_w > slot_w - 10.0:
		icon_s = maxf(56.0, slot_w - 18.0 - plate_w)
		side = icon_s + 8.0 + plate_w <= slot_w - 10.0
	for i in 4:
		window_rects.append(_draw_game_icon(i, Rect2(left + slot_w * i, 0, slot_w, wall_h - 10), icon_s, fs, side))
	draw_rect(Rect2(0, wall_h - 10, w, 10), Color("5a3b23"))
	# Kệ gỗ
	var a := _shelf_area()
	for rr in ROWS:
		var y := _plank_y(rr)
		# chân kệ
		for lx in [a.position.x + 10, a.position.x + a.size.x / 2 - 6, a.position.x + a.size.x - 22]:
			draw_rect(Rect2(lx, y + PLANK_H, 12, _row_height() * 0.28), Color("6e4527"))
		# bóng đổ
		draw_rect(Rect2(a.position.x + 6, y + PLANK_H, a.size.x - 12, 10), Color(0, 0, 0, 0.18))
		# mặt kệ
		draw_rect(Rect2(a.position.x, y, a.size.x, PLANK_H), Color("b47d47"))
		draw_rect(Rect2(a.position.x, y, a.size.x, 5), Color("d29e66"))
		draw_rect(Rect2(a.position.x, y + PLANK_H - 4, a.size.x, 4), Color("8a5a30"))
		# đế lót dưới mỗi chậu
		var cw := a.size.x / COLS
		for c in COLS:
			var cx := a.position.x + cw * (c + 0.5)
			_ellipse(Vector2(cx, y + 4), cw * 0.36, 7.0, Color("9fb4c2"))
			_ellipse(Vector2(cx, y + 3), cw * 0.33, 5.0, Color("c3d4de"))


## Vẽ một biểu tượng mini game (ảnh + biển tên) giữa ô slot; trả về vùng chạm.
func _draw_game_icon(i: int, slot: Rect2, s: float, fs: int, side: bool) -> Rect2:
	var text: String = WINDOW_TITLES[i]
	var tw := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var plate := Vector2(tw + 18.0, 28.0)
	var gap := 8.0
	var total := s + gap + plate.x   # side: tên bên cạnh ảnh; không thì tên đè dưới ảnh
	var origin: Vector2
	if side:
		origin = Vector2(slot.position.x + (slot.size.x - total) / 2.0, slot.position.y + (slot.size.y - s) / 2.0 + 2.0)
	else:
		origin = Vector2(slot.get_center().x - s / 2.0, slot.position.y + 6.0)
	var pressed := _pressed_idx == i
	var k := 0.92 if pressed else 1.0
	var icon_rect := Rect2(origin + Vector2(s, s) * (1.0 - k) / 2.0, Vector2(s, s) * k)
	# bóng đổ mềm phía dưới
	_ellipse(Vector2(icon_rect.get_center().x, icon_rect.end.y - 2.0), s * 0.42, 6.0, Color(0, 0, 0, 0.22))
	draw_texture_rect(GAME_ICONS[i], icon_rect, false, Color(0.88, 0.88, 0.88) if pressed else Color.WHITE)
	# biển tên bằng gỗ
	var pp: Vector2
	if side:
		pp = Vector2(origin.x + s + gap, origin.y + (s - plate.y) / 2.0)
	else:
		pp = Vector2(slot.get_center().x - plate.x / 2.0, origin.y + s - plate.y * 0.6)
	var b := Rect2(pp, plate)
	draw_rect(b.grow(2), Color("3e2714"))
	draw_rect(b, Color("c98a4a"))
	draw_rect(Rect2(b.position, Vector2(plate.x, 5)), Color(1, 1, 1, 0.18))
	draw_string(FONT, Vector2(b.position.x + 9, b.position.y + 20), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("fff4dc"))
	return icon_rect.merge(b)


func _ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var t := TAU * i / 24.0
		pts.append(center + Vector2(cos(t) * rx, sin(t) * ry))
	draw_colored_polygon(pts, col)
