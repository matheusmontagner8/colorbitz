## Autoload "Ads": anúncio com recompensa do AdMob (plugin em addons/AdmobPlugin).
## Criado por IA Claude em 2026-11-26.
##
## - No celular usa o plugin. Versões de teste (debug) mostram os anúncios de
##   teste do Google; só a versão de release (AAB da Play) usa o bloco real.
##   Nunca clique nos anúncios reais do próprio app (o AdMob bloqueia a conta).
## - No PC (versões de teste) o anúncio é simulado, para testar as telas.
## - Antes de iniciar, pede o consentimento (UMP) quando a lei exige (Europa).
##
## Quem usa só precisa de [method is_ready] e [method show_rewarded]; o prêmio
## é entregue depois que o anúncio fecha, e só se a pessoa assistiu até o fim.
extends Node

signal availability_changed(available: bool)

const APP_ID := "ca-app-pub-2912683485717606~4376583379"
const REWARDED_ID := "ca-app-pub-2912683485717606/8806782977"
const PLUGIN_SINGLETON := "AdmobPlugin"
## Espera (s) antes de tentar carregar de novo depois de uma falha (sem internet...).
const RETRY_SECONDS := [10.0, 30.0, 60.0, 120.0, 300.0]
const SIMULATED_TIME := 1.2

enum Mode { OFF, PLUGIN, SIMULATED }

var mode := Mode.OFF
## Testes: o anúncio simulado termina na hora, sem tela.
var instant := false
## Testes: o anúncio simulado é fechado antes do fim (sem prêmio).
var simulate_skip := false
var _admob: Node
var _available := false
var _showing := false
var _earned := false
var _on_reward := Callable()
var _sdk_started := false
var _retry := 0
var _consent_required := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	match pick_mode(Engine.has_singleton(PLUGIN_SINGLETON), OS.is_debug_build(), OS.has_feature("mobile")):
		Mode.PLUGIN:
			_start_plugin()
		Mode.SIMULATED:
			start_simulated()


## Plugin no celular; simulação só em versões de teste no PC; senão, sem anúncios.
static func pick_mode(has_plugin: bool, debug: bool, mobile: bool) -> Mode:
	if has_plugin:
		return Mode.PLUGIN
	if debug and not mobile:
		return Mode.SIMULATED
	return Mode.OFF


func start_simulated() -> void:
	mode = Mode.SIMULATED
	_set_available(true)


## Este aparelho/versão tem anúncios (o plugin ou a simulação do PC).
func enabled() -> bool:
	return mode != Mode.OFF


## Há um anúncio carregado e pronto para mostrar.
func is_ready() -> bool:
	return _available and not _showing


## A pessoa está na Europa (ou onde a lei pede consentimento) e pode rever a escolha.
func consent_required() -> bool:
	return _consent_required


## Mostra o anúncio. [param on_reward] é chamado quando ele fecha, se a pessoa
## ganhou o prêmio. Retorna false se não havia anúncio pronto.
func show_rewarded(on_reward: Callable) -> bool:
	if not is_ready():
		return false
	_showing = true
	_earned = false
	_on_reward = on_reward
	_set_available(false)
	if mode == Mode.PLUGIN:
		_admob.show_rewarded_ad()
	else:
		_simulate()
	return true


## Mostra de novo o formulário de consentimento (opção "Privacidade dos anúncios").
func change_consent() -> void:
	if mode == Mode.PLUGIN:
		_admob.reset_consent_info()
		_admob.update_consent_info()


# --- Plugin --------------------------------------------------------------------

func _start_plugin() -> void:
	mode = Mode.PLUGIN
	_admob = load("res://addons/AdmobPlugin/Admob.gd").new()
	_admob.is_real = not OS.is_debug_build()
	_admob.android_debug_application_id = APP_ID
	_admob.android_real_application_id = APP_ID
	_admob.android_real_rewarded_id = REWARDED_ID
	add_child(_admob)
	_admob.consent_info_updated.connect(_on_consent_info_updated)
	_admob.consent_info_update_failed.connect(func(_e): _start_sdk())
	_admob.consent_form_loaded.connect(func(): _admob.show_consent_form())
	_admob.consent_form_failed_to_load.connect(func(_e): _start_sdk())
	_admob.consent_form_dismissed.connect(func(_e): _start_sdk())
	_admob.initialization_completed.connect(func(_s): _load())
	_admob.rewarded_ad_loaded.connect(func(_a, _r):
		_retry = 0
		_set_available(true))
	_admob.rewarded_ad_failed_to_load.connect(func(_a, _e): _schedule_retry())
	_admob.rewarded_ad_user_earned_reward.connect(func(_a, _r): _earned = true)
	_admob.rewarded_ad_dismissed_full_screen_content.connect(func(_a): _finish_show())
	_admob.rewarded_ad_failed_to_show_full_screen_content.connect(func(_a, _e): _finish_show())
	_admob.update_consent_info()


func _on_consent_info_updated() -> void:
	var consent = _admob.get_consent_status()
	var status: String = consent.to_status_string() if consent else ""
	_consent_required = status in ["REQUIRED", "OBTAINED"]
	if status == "REQUIRED" and _admob.is_consent_form_available():
		_admob.load_consent_form()  # ao carregar, mostra; ao fechar, inicia
	else:
		_start_sdk()


func _start_sdk() -> void:
	if _sdk_started:
		return
	_sdk_started = true
	_admob.initialize()


func _load() -> void:
	if mode == Mode.PLUGIN and not _available and not _showing:
		_admob.load_rewarded_ad()


func _schedule_retry() -> void:
	_set_available(false)
	var wait: float = RETRY_SECONDS[mini(_retry, RETRY_SECONDS.size() - 1)]
	_retry += 1
	get_tree().create_timer(wait).timeout.connect(_load)


# --- Comum ---------------------------------------------------------------------

func _finish_show() -> void:
	if not _showing:
		return
	_showing = false
	var callback := _on_reward
	_on_reward = Callable()
	var earned := _earned
	_earned = false
	if earned and callback.is_valid():
		callback.call()
	if mode == Mode.PLUGIN:
		_load()  # já deixa o próximo carregado
	else:
		_set_available(true)


func _set_available(value: bool) -> void:
	if value != _available:
		_available = value
		availability_changed.emit(value)


## PC: uma tela escura "Anúncio de teste" por um instante, depois o prêmio.
func _simulate() -> void:
	_earned = not simulate_skip
	if instant:
		_finish_show()
		return
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.92)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var label := Label.new()
	label.text = tr("Anúncio de teste")
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 48)
	bg.add_child(label)
	await get_tree().create_timer(SIMULATED_TIME).timeout
	layer.queue_free()
	_finish_show()
