extends CanvasLayer

signal upgrade_selected(upgrade_id: String)
signal restart_requested

@onready var hp_bar: ProgressBar = $Interface/HpBar
@onready var hp_label: Label = $Interface/HpLabel
@onready var xp_bar: ProgressBar = $Interface/XpBar
@onready var xp_label: Label = $Interface/XpLabel
@onready var level_label: Label = $Interface/LevelLabel
@onready var time_label: Label = $Interface/TimePanel/TimeLabel
@onready var upgrade_panel: Control = $Interface/UpgradePanel
@onready var game_over_panel: Control = $Interface/GameOverPanel
@onready var upgrade_titles: Array[Label] = [
	$Interface/UpgradePanel/Cards/CardsRow/Card1/CardLayout/Title,
	$Interface/UpgradePanel/Cards/CardsRow/Card2/CardLayout/Title,
	$Interface/UpgradePanel/Cards/CardsRow/Card3/CardLayout/Title,
]
@onready var upgrade_descriptions: Array[Label] = [
	$Interface/UpgradePanel/Cards/CardsRow/Card1/CardLayout/Description,
	$Interface/UpgradePanel/Cards/CardsRow/Card2/CardLayout/Description,
	$Interface/UpgradePanel/Cards/CardsRow/Card3/CardLayout/Description,
]
@onready var upgrade_icons: Array[TextureRect] = [
	$Interface/UpgradePanel/Cards/CardsRow/Card1/CardLayout/Icon,
	$Interface/UpgradePanel/Cards/CardsRow/Card2/CardLayout/Icon,
	$Interface/UpgradePanel/Cards/CardsRow/Card3/CardLayout/Icon,
]

var _upgrade_options: Array[Dictionary] = []

const UPGRADE_ICONS: Dictionary = {
	"speed": preload("res://assets/tiny_dungeon/player.png"),
	"fire_rate": preload("res://assets/tiny_dungeon/ui_dagger.png"),
	"damage": preload("res://assets/tiny_dungeon/ui_axe.png"),
}


func _ready() -> void:
	upgrade_panel.hide()
	game_over_panel.hide()
	for index in range(3):
		var button := $Interface/UpgradePanel/Cards/CardsRow.get_child(index) as Button
		button.pressed.connect(_select_upgrade.bind(index))


func bind_player(player: CharacterBody2D) -> void:
	player.health_changed.connect(update_health)
	player.experience_changed.connect(update_experience)
	player.level_changed.connect(update_level)
	update_health(player.hp, player.maximum_hp)
	update_experience(player.experience, player.experience_to_next_level)
	update_level(player.level)


func update_health(current_hp: int, maximum_hp: int) -> void:
	hp_bar.max_value = maximum_hp
	hp_bar.value = current_hp
	hp_label.text = "HP  %d / %d" % [current_hp, maximum_hp]


func update_experience(current_xp: int, required_xp: int) -> void:
	xp_bar.max_value = required_xp
	xp_bar.value = current_xp
	xp_label.text = "XP  %d / %d" % [current_xp, required_xp]


func update_level(new_level: int) -> void:
	level_label.text = "ÚROVEŇ %d" % new_level


func update_time(elapsed_time: float) -> void:
	var total_seconds := floori(elapsed_time)
	var minutes := floori(elapsed_time / 60.0)
	time_label.text = "%02d:%02d" % [minutes, total_seconds % 60]


func show_upgrade_options(options: Array[Dictionary]) -> void:
	_upgrade_options = options
	for index in range(3):
		upgrade_titles[index].text = options[index].title
		upgrade_icons[index].texture = UPGRADE_ICONS[options[index].id]
		upgrade_descriptions[index].text = options[index].description
	upgrade_panel.show()


func hide_upgrade_options() -> void:
	upgrade_panel.hide()
	_upgrade_options.clear()


func show_game_over() -> void:
	hide_upgrade_options()
	game_over_panel.show()


func _select_upgrade(index: int) -> void:
	if upgrade_panel.visible and index < _upgrade_options.size():
		upgrade_selected.emit(_upgrade_options[index].id)


func _on_restart_button_pressed() -> void:
	restart_requested.emit()
