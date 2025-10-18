package odin_project_creator

import "core:fmt"

@(private="file")
OPC_VERSION :: `v0.3.0`

version_print :: proc() {
	fmt.printfln("Version: %s", OPC_VERSION)
}