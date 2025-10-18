package odin_project_creator

import "core:os"

main :: proc() {
	// Get args from cli
	args := os.args

	if len(args) <= 1 {
		usage_print(args[0])
		return
	}

	switch args[1] {
	case "--help":
		help_menu_print()
	case "-i":
		fallthrough
	case "--init":
		if len(args) > 2 {
			usage_print(args[0])
			return
		}
		create_project_init()
	case "-n":
		fallthrough
	case "--new":
		if len(args) < 3 {
			usage_print(args[0])
			return
		}
		create_project_new(args[2])
	case "-v":
		fallthrough
	case "--version":
		version_print()
	case:
		usage_print(args[0])
	}
}