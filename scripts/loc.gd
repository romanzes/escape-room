class_name Loc
## Minimal EN/RU string table. Language is chosen on the pre-game select screen.

static var language := "en"

const STRINGS := {
	"door_locked": {"en": "The door is locked.", "ru": "Дверь заперта."},
	"door_open": {"en": "The door is open.", "ru": "Дверь открыта."},
	"settings": {"en": "Settings", "ru": "Настройки"},
	"start_game": {"en": "Start Game", "ru": "Начать игру"},
	"back": {"en": "Back", "ru": "Назад"},
}


static func text(key: String) -> String:
	return STRINGS[key][language]
