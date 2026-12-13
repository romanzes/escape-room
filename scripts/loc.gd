class_name Loc
## Minimal EN/RU string table. Language is chosen on the pre-game select screen.

static var language := "en"

const SAVE_PATH := "user://settings.cfg"


## Restores a previously chosen language; false on first launch (no save yet).
static func load_language() -> bool:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return false
	var choice: String = cf.get_value("language", "choice", "")
	if choice != "en" and choice != "ru":
		return false
	language = choice
	return true


static func save_language() -> void:
	var cf := ConfigFile.new()
	cf.set_value("language", "choice", language)
	cf.save(SAVE_PATH)

const STRINGS := {
	"door_locked": {"en": "The door is locked.", "ru": "Дверь заперта."},
	"door_open": {"en": "The door is open.", "ru": "Дверь открыта."},
	"settings": {"en": "Settings", "ru": "Настройки"},
	"start_game": {"en": "Start Game", "ru": "Начать игру"},
	"back": {"en": "Back", "ru": "Назад"},
}


static func text(key: String) -> String:
	return STRINGS[key][language]
