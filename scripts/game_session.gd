## Estado de uma partida (uma fase): pontuação, jogadas, meta e estrelas.
## Também é lógica pura, sem interface.
extends RefCounted

enum Status { PLAYING, WON, LOST }

## Fração de jogadas que sobram para ganhar 2 e 3 estrelas.
const DEFAULT_STAR_THRESHOLDS := [0.20, 0.40]
## Bônus de fim de fase: cada jogada que sobrou estoura um bloco e vale isto.
const END_BONUS_POINTS := 100
## [method shortfall]: parte da meta sem ícone (pontos ou blocos).
const NO_ICON := -1

const Board = preload("res://scripts/board.gd")

var board  # board.gd
var score := 0
var max_moves := 0
var moves_left := 0
## Metas:
##   {"type": "score", "target": int}                pontos
##   {"type": "color", "color": int, "count": int}   estourar N blocos de uma cor
##   {"type": "colors", "targets": {"0": 6, "3": 6}} várias cores ao mesmo tempo
##   {"type": "clear", "max_left": int}              sobrar no máximo N blocos
##   {"type": "drop", "count": int}                  levar N joias até o fundo
##   {"type": "ice", "count": int}                   quebrar N gelos (grosso só conta ao soltar o bloco)
##   {"type": "bomb", "count": int}                  criar N bombas com grupos grandes
var goal: Dictionary = {}
var removed_by_color: Dictionary = {}
var gems_collected := 0
var bombs_created := 0
## Blocos no início da fase (para a meta "clear").
var initial_blocks := 0
## Gelos no início da fase (para a meta "ice").
var initial_ice := 0
var status: Status = Status.PLAYING
var star_thresholds: Array = DEFAULT_STAR_THRESHOLDS.duplicate()
## Pontos ganhos no bônus de fim de fase (já somados em score).
var end_bonus := 0
## Poderes usados nesta partida (para "vencer sem poderes").
var powers_spent := 0
## Estatísticas acumuladas desde o último [method take_stats] (para as
## conquistas): blocks, bombs_created, bombs_exploded, gems, ice, stones,
## powers, best_group, wins, wins_no_power.
var stats: Dictionary = {}


func setup(p_board, p_max_moves: int, p_goal: Dictionary) -> void:
	board = p_board
	max_moves = p_max_moves
	moves_left = p_max_moves
	goal = p_goal
	score = 0
	removed_by_color = {}
	gems_collected = 0
	bombs_created = 0
	initial_blocks = board.count_blocks()
	initial_ice = board.count_ice()
	end_bonus = 0
	powers_spent = 0
	stats = {}
	status = Status.PLAYING
	_update_status()


## Toque do jogador. Toques inválidos retornam {} e não gastam jogada.
## Toques válidos retornam o resultado de board.tap() com "status" adicionado.
func tap(x: int, y: int) -> Dictionary:
	if status != Status.PLAYING:
		return {}
	var result: Dictionary = board.tap(x, y)
	if result.is_empty():
		return result
	moves_left -= 1
	return _apply(result)


## Poder "Martelo": destrói um bloco. Não gasta jogada.
func use_hammer(x: int, y: int) -> Dictionary:
	if status != Status.PLAYING:
		return {}
	var result: Dictionary = board.smash(x, y)
	if result.is_empty():
		return result
	result["power"] = "hammer"
	_spend_power()
	return _apply(result)


## Poder "Troca": troca dois blocos de lugar. Não gasta jogada.
func use_swap(a: Vector2i, b: Vector2i) -> bool:
	if status != Status.PLAYING or not board.swap(a, b):
		return false
	_spend_power()
	_update_status()
	return true


func _spend_power() -> void:
	powers_spent += 1
	_count("powers", 1)


## Entrega as estatísticas acumuladas e zera o acumulador.
func take_stats() -> Dictionary:
	var s := stats
	stats = {}
	return s


func _count(key: String, n: int) -> void:
	if n > 0:
		stats[key] = int(stats.get(key, 0)) + n


func _apply(result: Dictionary) -> Dictionary:
	score += int(result.points)
	var colors: Dictionary = result.removed_colors
	for color in colors:
		removed_by_color[int(color)] = int(removed_by_color.get(int(color), 0)) + int(colors[color])
	gems_collected += result.get("gems", []).size()
	_count("blocks", int(result.size))
	_count("gems", result.get("gems", []).size())
	_count("ice", result.get("iced", []).size())
	_count("stones", int(result.get("stones", 0)))
	_count("bombs_exploded", result.get("exploded", []).size())
	if result.get("bomb") != null:
		bombs_created += 1
		_count("bombs_created", 1)
	if not result.has("power") and result.get("exploded", []).is_empty():
		stats["best_group"] = maxi(int(stats.get("best_group", 0)), int(result.size))
	var was_playing := status == Status.PLAYING
	_update_status()
	if was_playing and status == Status.WON:
		_count("wins", 1)
		_count("wins_no_power", 1 if powers_spent == 0 else 0)
	result["status"] = status
	return result


func goal_type() -> String:
	return String(goal.get("type", "score"))


## Valor atual em direção à meta (sempre comparável com [method goal_target]).
func goal_progress() -> int:
	match goal_type():
		"color":
			return removed_of(int(goal.get("color", 0)))
		"colors":
			var total := 0
			var targets := color_targets()
			for c in targets:
				total += mini(removed_of(c), targets[c])
			return total
		"clear":
			return initial_blocks - board.count_blocks()
		"drop":
			return gems_collected
		"ice":
			return initial_ice - board.count_ice()
		"bomb":
			return bombs_created
	return score


func goal_target() -> int:
	match goal_type():
		"color":
			return int(goal.get("count", 0))
		"colors":
			var total := 0
			for n in color_targets().values():
				total += n
			return total
		"clear":
			return maxi(0, initial_blocks - int(goal.get("max_left", 0)))
		"drop", "ice", "bomb":
			return int(goal.get("count", 0))
	return int(goal.get("target", 0))


func removed_of(color: int) -> int:
	return int(removed_by_color.get(color, 0))


## Meta "colors": cor (int) -> quantidade. O JSON traz chaves como texto.
func color_targets() -> Dictionary:
	var result := {}
	var targets = goal.get("targets", {})
	for key in targets:
		result[int(key)] = int(targets[key])
	return result


func is_goal_met() -> bool:
	return goal_progress() >= goal_target()


## Quanto faltou para a meta (para a tela de derrota):
## {"fraction": 0..1 da meta cumprida, "parts": [{"icon": int, "missing": int}]}.
## icon é a cor do bloco, Board.GEM para joias, Board.BOMB para bombas, ou
## NO_ICON (pontos / blocos da meta "clear" / gelos).
func shortfall() -> Dictionary:
	var parts := []
	match goal_type():
		"color":
			var color := int(goal.get("color", 0))
			parts.append({"icon": color, "missing": int(goal.get("count", 0)) - removed_of(color)})
		"colors":
			var targets := color_targets()
			for c in targets:
				parts.append({"icon": c, "missing": targets[c] - removed_of(c)})
		"drop":
			parts.append({"icon": Board.GEM, "missing": int(goal.get("count", 0)) - gems_collected})
		"bomb":
			parts.append({"icon": Board.BOMB, "missing": goal_target() - bombs_created})
		"clear":
			parts.append({"icon": NO_ICON, "missing": board.count_blocks() - int(goal.get("max_left", 0))})
		_:  # pontos e gelos
			parts.append({"icon": NO_ICON, "missing": goal_target() - goal_progress()})
	parts = parts.filter(func(part): return part.missing > 0)
	var fraction := clampf(float(goal_progress()) / maxf(goal_target(), 1.0), 0.0, 1.0)
	return {"type": goal_type(), "fraction": fraction, "parts": parts}


## Estrelas conforme jogadas que sobraram (0 se não venceu).
func stars() -> int:
	if status != Status.WON:
		return 0
	var frac := float(moves_left) / float(max(max_moves, 1))
	if frac >= float(star_thresholds[1]):
		return 3
	if frac >= float(star_thresholds[0]):
		return 2
	return 1


## Sem nenhum grupo nem bomba, mas ainda com jogadas: a partida NÃO acaba
## (decisão de design). A interface deixa o jogador usar um poder ou chama
## [method shuffle].
func is_stuck() -> bool:
	return status == Status.PLAYING and not board.has_moves()


## Embaralha o tabuleiro travado (grátis). Se for impossível criar uma
## jogada (ex.: só sobraram blocos de cores diferentes), a fase é perdida.
func shuffle(rng: RandomNumberGenerator) -> bool:
	if not is_stuck():
		return false
	if board.shuffle(rng):
		return true
	status = Status.LOST
	return false


## Bônus de vitória: para cada jogada que sobrou, estoura um bloco aleatório
## (sem gravidade, só visual) e soma END_BONUS_POINTS. Não altera moves_left,
## então as estrelas continuam as mesmas. Retorna as células estouradas.
func play_end_bonus(rng: RandomNumberGenerator) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if status != Status.WON or end_bonus > 0:
		return cells
	for y in board.height:
		for x in board.width:
			var c: int = board.get_cell(x, y)
			if c >= 0 and c != board.GEM:
				cells.append(Vector2i(x, y))
	for i in range(cells.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := cells[i]
		cells[i] = cells[j]
		cells[j] = tmp
	cells = cells.slice(0, mini(moves_left, cells.size()))
	for p in cells:
		board.clear_cell(p.x, p.y)
	end_bonus = cells.size() * END_BONUS_POINTS
	score += end_bonus
	return cells


## Perdeu só por falta de jogadas (ainda há grupos no tabuleiro): dá para
## continuar com [method add_moves] (anúncio com recompensa).
func can_continue() -> bool:
	return status == Status.LOST and moves_left <= 0 and board.has_moves()


## Jogadas extras (ex.: anúncio recompensado). Reabre a partida se ela
## tiver sido perdida só por falta de jogadas.
func add_moves(n: int) -> void:
	moves_left += n
	if status == Status.LOST and moves_left > 0 and board.has_moves():
		status = Status.PLAYING


func _update_status() -> void:
	if is_goal_met():
		status = Status.WON
	elif moves_left <= 0:
		status = Status.LOST
