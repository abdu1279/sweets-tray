class_name AppRoot
extends Control

# Top-level scene router managing Splash -> MainMenu <-> GameScreen / JourneyScreen / DailyScreen / MajlisScreen + global SettingsOverlay.

var _splash: SplashScreen
var _main_menu: MainMenu
var _game_screen: GameScreen
var _journey_screen: JourneyScreen
var _daily_screen: DailyScreen
var _majlis_screen: MajlisScreen
var _settings_overlay: SettingsOverlay

var _active_screen: Control = null

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_main_menu = MainMenu.new()
	_main_menu.visible = false
	_main_menu.play_pressed.connect(_on_play_pressed)
	_main_menu.continue_pressed.connect(_on_continue_pressed)
	_main_menu.journey_pressed.connect(func(): _show_screen(_journey_screen))
	_main_menu.daily_pressed.connect(func(): _show_screen(_daily_screen))
	_main_menu.majlis_pressed.connect(func(): _show_screen(_majlis_screen))
	_main_menu.settings_pressed.connect(_open_settings)
	add_child(_main_menu)

	_game_screen = GameScreen.new()
	_game_screen.visible = false
	_game_screen.request_home.connect(func(): _show_screen(_main_menu))
	_game_screen.request_open_settings.connect(_open_settings)
	_game_screen.request_next_journey_level.connect(func(lvl: int):
		_start_game("journey", lvl)
	)
	add_child(_game_screen)

	_journey_screen = JourneyScreen.new()
	_journey_screen.visible = false
	_journey_screen.back_pressed.connect(func(): _show_screen(_main_menu))
	_journey_screen.level_selected.connect(func(lvl: int): _start_game("journey", lvl))
	add_child(_journey_screen)

	_daily_screen = DailyScreen.new()
	_daily_screen.visible = false
	_daily_screen.back_pressed.connect(func(): _show_screen(_main_menu))
	_daily_screen.play_daily_pressed.connect(func(dk: String): _start_game("daily", 1, dk))
	add_child(_daily_screen)

	_majlis_screen = MajlisScreen.new()
	_majlis_screen.visible = false
	_majlis_screen.back_pressed.connect(func(): _show_screen(_main_menu))
	add_child(_majlis_screen)

	_splash = SplashScreen.new()
	_splash.splash_completed.connect(func():
		_splash.visible = false
		_show_screen(_main_menu)
	)
	add_child(_splash)

	_settings_overlay = SettingsOverlay.new()
	_settings_overlay.visible = false
	_settings_overlay.tutorial_requested.connect(func():
		_start_game("tutorial")
	)
	add_child(_settings_overlay)

	_active_screen = _splash

func _show_screen(target: Control) -> void:
	for sc in [_splash, _main_menu, _game_screen, _journey_screen, _daily_screen, _majlis_screen]:
		sc.visible = (sc == target)
	_active_screen = target
	if target.has_method("refresh"):
		target.refresh()
	if not GameState.is_reduced_motion():
		target.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(target, "modulate:a", 1.0, 0.18)

func _on_play_pressed() -> void:
	if not GameState.is_tutorial_done():
		_start_game("tutorial")
	else:
		GameState.save.clear_active_classic_round()
		_start_game("classic")

func _on_continue_pressed() -> void:
	_start_game("continue")

func _start_game(p_mode: String, journey_lvl: int = 1, daily_date: String = "") -> void:
	_show_screen(_game_screen)
	_game_screen.start_session(p_mode, journey_lvl, daily_date)

func _open_settings() -> void:
	_settings_overlay.refresh()
	_settings_overlay.visible = true

func _notification(what: int) -> void:
	# Android hardware Back button support
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _settings_overlay.visible:
			_settings_overlay.visible = false
		elif _active_screen == _game_screen:
			_game_screen._on_pause_pressed()
		elif _active_screen != _main_menu and _active_screen != _splash:
			_show_screen(_main_menu)
