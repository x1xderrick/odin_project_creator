package odin_project_creator

import "core:fmt"

help_menu_print :: proc() {
	fmt.println("--- Help Menu ---")
	fmt.println("op.exe [OPTION]")
	fmt.println("op.exe [OPTION] [PATH]\n")
	fmt.println("--help")
	fmt.println("\tOpens this help menu\n")
	fmt.println("-i, --init")
	fmt.println("\tCreates a new project in the current directory. Do NOT pass [PATH] to init")
	fmt.println("\tThe project name will be the same as the current working directory\n")
	fmt.println("-n, --new")
	fmt.println("\tCreates a new project at the given [PATH]")
	fmt.println("\t[PATH] can be an absolute or relative path")
	fmt.println("\tThe project name will be the final directory name in the [PATH]\n")
	fmt.println("-v, --version")
	fmt.println("\tPrints the version number")
	
}

usage_print :: proc(app : string) {
	fmt.eprintfln("{:v} Usage: {:v} [OPTION]", app, app)
	fmt.eprintfln("{:v} Usage: {:v} [OPTION] [PATH]", app, app)
	fmt.eprintln("Use the option --help for help menu")	
}