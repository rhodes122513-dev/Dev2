extends Node2D
class_name CP437Terminal
## CP437 Terminal Renderer - Draws characters using a CP437 bitmap font

const FONT_CHARS_X := 16  # Characters per row in font atlas
const FONT_CHARS_Y := 16  # Characters per column in font atlas

@export var char_width := 16
@export var char_height := 16
@export var screen_chars_x := 100
@export var screen_chars_y := 38

var font_texture: Texture2D
var char_buffer: Array = []  # 2D array of {char, fg_color, bg_color}
var dirty := true

# Precomputed UV coordinates for each character
var char_uvs: Array[Rect2] = []

func _ready():
	# Load the CP437 font texture
	font_texture = load("res://assets/fonts/cp437_16x16.png")
	if font_texture:
		# Precompute UV coordinates for all 256 characters
		var tex_w := font_texture.get_width()
		var tex_h := font_texture.get_height()
		var cw := tex_w / FONT_CHARS_X
		var ch := tex_h / FONT_CHARS_Y
		
		for i in range(256):
			var cx := i % FONT_CHARS_X
			var cy := i / FONT_CHARS_X
			char_uvs.append(Rect2(cx * cw, cy * ch, cw, ch))
	
	# Initialize character buffer
	clear()

func clear(bg_color: Color = Color.BLACK):
	char_buffer.clear()
	for y in range(screen_chars_y):
		var row := []
		for x in range(screen_chars_x):
			row.append({"char": 32, "fg": Color.WHITE, "bg": bg_color})  # Space
		char_buffer.append(row)
	dirty = true

func set_char(x: int, y: int, char_code: int, fg_color: Color = Color.WHITE, bg_color: Color = Color.BLACK):
	if x < 0 or x >= screen_chars_x or y < 0 or y >= screen_chars_y:
		return
	char_buffer[y][x] = {"char": char_code, "fg": fg_color, "bg": bg_color}
	dirty = true

func get_char(x: int, y: int) -> Dictionary:
	if x < 0 or x >= screen_chars_x or y < 0 or y >= screen_chars_y:
		return {"char": 32, "fg": Color.WHITE, "bg": Color.BLACK}
	return char_buffer[y][x]

func print_string(x: int, y: int, text: String, fg_color: Color = Color.WHITE, bg_color: Color = Color.BLACK):
	for i in range(text.length()):
		if x + i >= screen_chars_x:
			break
		var char_code := text.unicode_at(i)
		# Map extended ASCII/Unicode to CP437 range
		if char_code > 255:
			char_code = ord('?')
		set_char(x + i, y, char_code, fg_color, bg_color)

func print_int(x: int, y: int, value: int, fg_color: Color = Color.WHITE, bg_color: Color = Color.BLACK):
	print_string(x, y, str(value), fg_color, bg_color)

func draw_box(x: int, y: int, w: int, h: int, fg_color: Color = Color.WHITE, bg_color: Color = Color.BLACK, double_line: bool = true):
	if double_line:
		# Double line box
		set_char(x, y, GameData.CP437_DULCORNER, fg_color, bg_color)
		set_char(x + w - 1, y, GameData.CP437_DURCORNER, fg_color, bg_color)
		set_char(x, y + h - 1, GameData.CP437_DLLCORNER, fg_color, bg_color)
		set_char(x + w - 1, y + h - 1, GameData.CP437_DLRCORNER, fg_color, bg_color)
		for i in range(1, w - 1):
			set_char(x + i, y, GameData.CP437_DHLINE, fg_color, bg_color)
			set_char(x + i, y + h - 1, GameData.CP437_DHLINE, fg_color, bg_color)
		for i in range(1, h - 1):
			set_char(x, y + i, GameData.CP437_DVLINE, fg_color, bg_color)
			set_char(x + w - 1, y + i, GameData.CP437_DVLINE, fg_color, bg_color)
	else:
		# Single line box
		set_char(x, y, GameData.CP437_ULCORNER, fg_color, bg_color)
		set_char(x + w - 1, y, GameData.CP437_URCORNER, fg_color, bg_color)
		set_char(x, y + h - 1, GameData.CP437_LLCORNER, fg_color, bg_color)
		set_char(x + w - 1, y + h - 1, GameData.CP437_LRCORNER, fg_color, bg_color)
		for i in range(1, w - 1):
			set_char(x + i, y, GameData.CP437_HLINE, fg_color, bg_color)
			set_char(x + i, y + h - 1, GameData.CP437_HLINE, fg_color, bg_color)
		for i in range(1, h - 1):
			set_char(x, y + i, GameData.CP437_VLINE, fg_color, bg_color)
			set_char(x + w - 1, y + i, GameData.CP437_VLINE, fg_color, bg_color)

func fill_rect(x: int, y: int, w: int, h: int, char_code: int, fg_color: Color = Color.WHITE, bg_color: Color = Color.BLACK):
	for dy in range(h):
		for dx in range(w):
			set_char(x + dx, y + dy, char_code, fg_color, bg_color)

func draw_hline(x: int, y: int, length: int, fg_color: Color = Color.WHITE, bg_color: Color = Color.BLACK, double_line: bool = false):
	var char_code := GameData.CP437_DHLINE if double_line else GameData.CP437_HLINE
	for i in range(length):
		set_char(x + i, y, char_code, fg_color, bg_color)

func draw_vline(x: int, y: int, length: int, fg_color: Color = Color.WHITE, bg_color: Color = Color.BLACK, double_line: bool = false):
	var char_code := GameData.CP437_DVLINE if double_line else GameData.CP437_VLINE
	for i in range(length):
		set_char(x, y + i, char_code, fg_color, bg_color)

func _draw():
	if not font_texture:
		return
	
	for y in range(screen_chars_y):
		for x in range(screen_chars_x):
			var cell := char_buffer[y][x]
			var pos := Vector2(x * char_width, y * char_height)
			var char_code: int = cell.char
			var fg: Color = cell.fg
			var bg: Color = cell.bg
			
			# Draw background
			if bg.a > 0:
				draw_rect(Rect2(pos, Vector2(char_width, char_height)), bg)
			
			# Draw character
			if char_code >= 0 and char_code < 256 and char_code != 32:
				var src_rect := char_uvs[char_code]
				draw_texture_rect_region(font_texture, Rect2(pos, Vector2(char_width, char_height)), src_rect, fg)

func _process(_delta):
	if dirty:
		queue_redraw()
		dirty = false
