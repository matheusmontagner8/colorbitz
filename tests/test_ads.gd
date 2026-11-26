## Anúncio com recompensa: configuração do AdMob, limites dos prêmios e o fluxo
## do autoload Ads (simulado no PC). Criado por IA Claude em 2026-11-26.
extends "res://tests/test_case.gd"

const Progress = preload("res://scripts/progress.gd")
const Daily = preload("res://scripts/daily.gd")
const Board = preload("res://scripts/board.gd")
const GameSession = preload("res://scripts/game_session.gd")
const AdsScript = preload("res://scripts/ads.gd")

## Blocos de teste do Google começam assim; o real é da conta do Colorbitz.
const GOOGLE_TEST_PUBLISHER := "ca-app-pub-3940256099942544"


func test_admob_ids() -> void:
	assert_true(AdsScript.APP_ID.begins_with("ca-app-pub-") and "~" in AdsScript.APP_ID, "ID do app tem ~")
	assert_true(AdsScript.REWARDED_ID.begins_with("ca-app-pub-") and "/" in AdsScript.REWARDED_ID, "ID do bloco tem /")
	assert_eq(AdsScript.APP_ID.get_slice("~", 0), AdsScript.REWARDED_ID.get_slice("/", 0), "mesma conta")
	assert_false(AdsScript.REWARDED_ID.begins_with(GOOGLE_TEST_PUBLISHER), "release usa o bloco real")


func test_plugin_manifest_uses_app_id() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load("res://addons/AdmobPlugin/android_export.cfg"), OK)
	assert_true(cfg.get_value("General", "is_real"), "manifesto com o ID real")
	assert_eq(cfg.get_value("Release", "app_id"), AdsScript.APP_ID)
	assert_eq(cfg.get_value("Debug", "app_id"), AdsScript.APP_ID)
	var plugins: PackedStringArray = ProjectSettings.get_setting("editor_plugins/enabled", PackedStringArray())
	assert_true("res://addons/AdmobPlugin/plugin.cfg" in plugins, "plugin ligado (senão o export não leva o AdMob)")


func test_ad_powers_daily_limit() -> void:
	var p := Progress.new()
	assert_eq(p.ad_powers_left(10), Progress.AD_POWERS_PER_DAY)
	for i in Progress.AD_POWERS_PER_DAY:
		assert_true(p.claim_ad_power(10, "hammer" if i % 2 == 0 else "swap"))
	assert_eq(p.ad_powers_left(10), 0)
	assert_false(p.claim_ad_power(10, "hammer"), "acabou o limite de hoje")
	assert_eq(p.power_count("hammer"), Progress.POWER_START + 2)
	assert_eq(p.power_count("swap"), Progress.POWER_START + 1)
	assert_eq(p.ad_powers_left(11), Progress.AD_POWERS_PER_DAY, "no dia seguinte renova")
	assert_eq(p.ad_powers_left(9), 0, "relógio voltado para trás não ganha")
	assert_false(p.claim_ad_power(11, "bomba"), "só poderes que existem")


func test_ad_powers_saved() -> void:
	var p := Progress.new()
	p.claim_ad_power(20, "swap")
	p.claim_ad_power(20, "swap")
	var q := Progress.new()
	q.from_dict(JSON.parse_string(JSON.stringify(p.to_dict())))
	assert_eq(q.ad_powers_left(20), Progress.AD_POWERS_PER_DAY - 2, "fechar o app não renova o limite")
	assert_eq(q.power_count("swap"), Progress.POWER_START + 2)
	q.from_dict({"ads": {"day": 20, "powers": 99}})
	assert_eq(q.ad_powers_left(20), 0, "valor estranho fica limitado")


func test_merge_rewards() -> void:
	var total := Daily.merge_rewards({"hammer": 1}, {"hammer": 1, "swap": 2})
	assert_eq(total, {"hammer": 2, "swap": 2})
	assert_eq(Daily.merge_rewards({}, {}), {})


func _session(rows: Array, moves: int) -> GameSession:
	var b := Board.new()
	b.load_rows(rows)
	var s := GameSession.new()
	s.setup(b, moves, {"type": "score", "target": 99999})
	return s


func test_can_continue_only_when_out_of_moves() -> void:
	var s := _session(["1122", "3344"], 1)
	assert_false(s.can_continue(), "ainda jogando")
	s.tap(0, 0)
	assert_eq(s.status, GameSession.Status.LOST)
	assert_true(s.can_continue(), "acabaram as jogadas e ainda há grupos")
	s.add_moves(5)
	assert_eq(s.status, GameSession.Status.PLAYING)
	assert_eq(s.moves_left, 5)


func test_cannot_continue_without_groups() -> void:
	var s := _session(["12", "21"], 3)
	s.status = GameSession.Status.LOST  # embaralhar foi impossível
	assert_false(s.can_continue(), "sem grupos, mais jogadas não ajudam")


func test_mode_choice() -> void:
	assert_eq(AdsScript.pick_mode(true, false, true), AdsScript.Mode.PLUGIN, "celular com o plugin")
	assert_eq(AdsScript.pick_mode(false, true, false), AdsScript.Mode.SIMULATED, "PC, versão de teste")
	assert_eq(AdsScript.pick_mode(false, false, false), AdsScript.Mode.OFF, "PC, release: sem anúncio")
	assert_eq(AdsScript.pick_mode(false, true, true), AdsScript.Mode.OFF, "celular sem plugin: sem anúncio")


func test_simulated_ad_gives_reward() -> void:
	var ads = AdsScript.new()
	assert_false(ads.is_ready(), "começa sem anúncio")
	ads.start_simulated()
	ads.instant = true
	var got := [0]
	assert_true(ads.is_ready())
	assert_true(ads.show_rewarded(func(): got[0] += 1))
	assert_eq(got[0], 1, "assistiu até o fim: ganha")
	ads.simulate_skip = true
	assert_true(ads.show_rewarded(func(): got[0] += 1))
	assert_eq(got[0], 1, "fechou antes do fim: não ganha")
	assert_true(ads.is_ready(), "já tem outro pronto")
	ads.free()
