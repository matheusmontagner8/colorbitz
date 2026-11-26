## Botão "assistir anúncio": ícone de play à esquerda e borda dourada.
## Some sozinho quando não há anúncio pronto (veja o autoload Ads).
## Criado por IA Claude em 2026-11-26.
extends Button

const GOLD := Color("#FFD54A")
const ICON_SIZE := 40

## Esconder enquanto não houver anúncio (false = quem usa decide).
var auto_hide := true

static var _icon: ImageTexture


func _init(label: String = "") -> void:
	text = label
	custom_minimum_size = Vector2(440, 100)
	add_theme_font_size_override("font_size", 30)
	add_theme_color_override("font_color", GOLD)
	add_theme_color_override("font_hover_color", GOLD.lightened(0.3))
	add_theme_constant_override("h_separation", 14)
	icon = play_icon()


func _ready() -> void:
	for state in ["normal", "hover", "pressed"]:
		var sb := get_theme_stylebox(state) as StyleBoxFlat
		if sb:
			var gold := sb.duplicate() as StyleBoxFlat
			gold.border_color = GOLD if state != "pressed" else GOLD.darkened(0.2)
			gold.shadow_color = Color(GOLD, 0.35)
			add_theme_stylebox_override(state, gold)
	Ads.availability_changed.connect(func(_a): _refresh())
	_refresh()


func _refresh() -> void:
	if auto_hide:
		visible = Ads.is_ready()


## Triângulo de "play" dentro de um círculo, desenhado uma vez e reaproveitado.
static func play_icon() -> ImageTexture:
	if _icon:
		return _icon
	var n := ICON_SIZE
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c := Vector2(n, n) / 2.0
	var tri := PackedVector2Array([c + Vector2(-6, -10), c + Vector2(-6, 10), c + Vector2(11, 0)])
	for y in n:
		for x in n:
			var p := Vector2(x + 0.5, y + 0.5)
			var d := p.distance_to(c)
			if Geometry2D.is_point_in_polygon(p, tri):
				img.set_pixel(x, y, GOLD)
			elif d <= n / 2.0 - 1.0 and d >= n / 2.0 - 4.5:
				img.set_pixel(x, y, GOLD)
	_icon = ImageTexture.create_from_image(img)
	return _icon
