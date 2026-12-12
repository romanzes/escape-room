class_name Loc
## Minimal EN/RU string table. Language is chosen on the pre-game select screen.

static var language := "en"

const STRINGS := {
	"door_locked": {"en": "The door is locked.", "ru": "Дверь заперта."},
	"settings": {"en": "Settings", "ru": "Настройки"},
}


static func text(key: String) -> String:
	return STRINGS[key][language]
