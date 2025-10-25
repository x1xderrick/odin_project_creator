package odin_project_creator

import "core:fmt"

@(private = "file")
OPC_VERSION :: "v0.3.1"

IS_RELEASE :: #config(RELEASE, false)

version_print :: proc() {
	when IS_RELEASE {
		build_type := "RELEASE"
	} else {
		build_type := "DEBUG"
	}
	fmt.printfln("Version: %s-%s", OPC_VERSION, build_type)
}
