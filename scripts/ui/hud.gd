extends Control
## HUD: vidas, escudo, ultimate, estágio, arma, pontuação e chefe.

@onready var _lives_bar: ProgressBar = get_node_or_null("StatusPanel/Margin/VBox/HealthBar") as ProgressBar
@onready var _lives_label: Label = get_node_or_null("StatusPanel/Margin/VBox/HealthLabel") as Label
@onready var _shield_bar: ProgressBar = get_node_or_null("StatusPanel/Margin/VBox/ShieldBar") as ProgressBar
@onready var _shield_label: Label = get_node_or_null("StatusPanel/Margin/VBox/ShieldLabel") as Label
@onready var _ultimate_bar: ProgressBar = get_node_or_null("StatusPanel/Margin/VBox/UltimateBar") as ProgressBar
@onready var _ultimate_label: Label = get_node_or_null("StatusPanel/Margin/VBox/UltimateLabel") as Label
@onready var _stage_label: Label = get_node_or_null("StagePanel/Margin/StageLabel") as Label
@onready var _weapon_label: Label = get_node_or_null("InfoPanel/Margin/VBox/WeaponLabel") as Label
@onready var _score_label: Label = get_node_or_null("InfoPanel/Margin/VBox/ScoreLabel") as Label
@onready var _boss_panel: PanelContainer = get_node_or_null("BossPanel") as PanelContainer
@onready var _boss_name_label: Label = get_node_or_null("BossPanel/Margin/VBox/Header/BossNameLabel") as Label
@onready var _boss_value_label: Label = get_node_or_null("BossPanel/Margin/VBox/Header/BossValueLabel") as Label
@onready var _boss_bar: ProgressBar = get_node_or_null("BossPanel/Margin/VBox/BossBar") as ProgressBar
@onready var _banner: CenterContainer = get_node_or_null("Banner") as CenterContainer
@onready var _banner_label: Label = get_node_or_null("Banner/BannerLabel") as Label

var _banner_tween: Tween
var _ultimate_name: String = "Pulso Solar"


func set_lives(current: int, maximum: int) -> void:
	var safe_max := maxi(maximum, 1)
	var safe_current := clampi(current, 0, safe_max)
	if is_instance_valid(_lives_bar):
		_lives_bar.max_value = float(safe_max)
		_lives_bar.value = float(safe_current)
	if is_instance_valid(_lives_label):
		_lives_label.text = "VIDAS  %d / %d" % [safe_current, safe_max]


func set_shield(current: int, maximum: int) -> void:
	var safe_max := maxi(maximum, 1)
	var safe_current := clampi(current, 0, safe_max)
	if is_instance_valid(_shield_bar):
		_shield_bar.max_value = float(safe_max)
		_shield_bar.value = float(safe_current)
	if is_instance_valid(_shield_label):
		_shield_label.text = "ESCUDO  %d / %d" % [safe_current, safe_max]


func set_ultimate(ultimate_name: String, remaining: float, maximum: float) -> void:
	_ultimate_name = ultimate_name
	update_ultimate(remaining, maximum)


func update_ultimate(remaining: float, maximum: float) -> void:
	var safe_max := maxf(maximum, 1.0)
	var safe_remaining := clampf(remaining, 0.0, safe_max)
	if is_instance_valid(_ultimate_bar):
		_ultimate_bar.max_value = safe_max
		_ultimate_bar.value = safe_max - safe_remaining
	if is_instance_valid(_ultimate_label):
		var suffix := "PRONTA" if safe_remaining <= 0.0 else "%ds" % ceili(safe_remaining)
		_ultimate_label.text = "ULTIMATE  %s — %s" % [_ultimate_name, suffix]


func set_stage(stage_number: int, stage_name: String) -> void:
	if not is_instance_valid(_stage_label):
		return
	if stage_name.is_empty():
		_stage_label.text = "ESTÁGIO %d" % stage_number
	else:
		_stage_label.text = "ESTÁGIO %d — %s" % [stage_number, stage_name]


func set_weapon(display_name: String) -> void:
	if not is_instance_valid(_weapon_label):
		return
	var shown_name := display_name if not display_name.is_empty() else "—"
	_weapon_label.text = "ARMA  %s" % shown_name


func set_score(score: int) -> void:
	if is_instance_valid(_score_label):
		_score_label.text = "PONTOS  %d" % maxi(score, 0)


func show_banner(text: String, seconds: float = 2.0) -> void:
	if not is_inside_tree():
		return
	if not is_instance_valid(_banner) or not is_instance_valid(_banner_label):
		return
	_banner_label.text = text
	_banner_label.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_banner.visible = true
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner_label, "modulate:a", 1.0, 0.18)
	_banner_tween.tween_interval(clampf(seconds, 0.1, 10.0))
	_banner_tween.tween_property(_banner_label, "modulate:a", 0.0, 0.35)
	_banner_tween.tween_callback(_hide_banner)


func show_boss(boss_name: String, maximum: float) -> void:
	var safe_max := maxf(maximum, 1.0)
	if is_instance_valid(_boss_panel):
		_boss_panel.visible = true
	if is_instance_valid(_boss_name_label):
		if boss_name.is_empty():
			_boss_name_label.text = "CHEFE"
		else:
			_boss_name_label.text = "CHEFE — %s" % boss_name
	update_boss(safe_max, safe_max)


func update_boss(current: float, maximum: float) -> void:
	var safe_max := maxf(maximum, 1.0)
	var safe_current := clampf(current, 0.0, safe_max)
	if is_instance_valid(_boss_bar):
		_boss_bar.max_value = safe_max
		_boss_bar.value = safe_current
	if is_instance_valid(_boss_value_label):
		_boss_value_label.text = "%d%%" % roundi((safe_current / safe_max) * 100.0)


func hide_boss() -> void:
	if is_instance_valid(_boss_panel):
		_boss_panel.visible = false


func _hide_banner() -> void:
	if is_instance_valid(_banner):
		_banner.visible = false
	if is_instance_valid(_banner_label):
		_banner_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
