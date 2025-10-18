package odin_project_creator

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "base:runtime"

template_read :: proc(project_name : string) -> (src_str, build_str: string) {
	app_data_path := os.get_env("APPDATA")

	src_joined, src_joined_err := filepath.join({app_data_path, "Op/templates/main.template"})
	if src_joined_err != nil {
		fmt.eprintfln("Failed to join src template")
		return "SRC_TEMPLATE_FAILED", "SRC_TEMPLATE_FAILED"
	}
	build_joined, build_joined_err := filepath.join({app_data_path, "Op/templates/build.template"})
	if build_joined_err != nil {
		fmt.eprintfln("Failed to join build template")
		return "BUILD_TEMPLATE_FAILED", "BUILD_TEMPLATE_FAILED"
	}

	src_cleaned, src_cleaned_err := filepath.clean(src_joined)
	if src_cleaned_err != nil {
		fmt.eprintfln("Failed to clean src template")
		return "SRC_CLEAN_TEMPLATE_FAILED", "SRC_CLEAN_TEMPLATE_FAILED"
	}

	build_cleaned, build_cleaned_err := filepath.clean(build_joined)
	if build_cleaned_err != nil {
		fmt.eprintfln("Failed to clean build template")
		return "BUILD_CLEAN_TEMPLATE_FAILED", "BUILD_CLEAN_TEMPLATE_FAILED"
	}

	src_fd , src_open_err := os.open(src_cleaned)
	if src_open_err != nil {
		fmt.printfln("%v", src_open_err)
		return "SRC_OPEN_FAILED", "SRC_OPEN_FAILED"
	}
	defer os.close(src_fd)

	build_fd , build_open_err := os.open(build_cleaned)
	if build_open_err != nil {
		fmt.printfln("%v", build_open_err)
		return "BUILD_OPEN_FAILED", "BUILD_OPEN_FAILED"
	}
	defer os.close(build_fd)




	src_data, src_success := os.read_entire_file(src_fd)
	if !src_success {
		fmt.println("SRC_READ_FAILED")
		return "SRC_READ_FAILED", "SRC_READ_FAILED"
	}
	defer delete(src_data)

	build_data, build_success := os.read_entire_file(build_fd)
	if !build_success {
		fmt.println("BUILD_READ_FAILED")
		return "BUILD_READ_FAILED", "BUILD_READ_FAILED"
	}
	defer delete(build_data)

	return fmt.aprintf(string(src_data), project_name, project_name), fmt.aprintf(string(build_data), project_name)
}