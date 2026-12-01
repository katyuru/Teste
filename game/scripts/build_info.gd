class_name BuildInfo
extends RefCounted
## Informações de versão mostradas no canto da tela.
## COMMIT e DATE são preenchidos automaticamente na publicação (.github/workflows/web.yml).

const VERSION := "0.0.1"
const COMMIT := "dev"
const DATE := "local"


static func label() -> String:
	return "v%s · %s · %s" % [VERSION, COMMIT, DATE]
