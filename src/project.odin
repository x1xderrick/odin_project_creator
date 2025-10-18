package odin_project_creator

import "core:fmt"
import "core:path/filepath"
import "core:os"
import "core:strings"

// Create a new project with the project name being last directory in path given
create_project_new :: proc(path : string) {
	builder, builder_err := strings.builder_make()
	if builder_err != nil {
		fmt.eprintfln("Failed to create string builder: {:v}", builder_err)
		return
	}

	project_root, cleaned_err := filepath.clean(path)
	if cleaned_err != nil {
		fmt.eprintfln("Error cleaning path: {:v} - {:v}", path, cleaned_err)
		return
	}

	abs_path, abs_result := filepath.abs(project_root)
	if !abs_result {
		fmt.eprintfln("Failed to get absolute path from: {:v}", project_root)
		return
	}

	project_name := filepath.base(project_root)
	// // NOTE: This doesn't exactly work. Example `>` tries to redirect output
	if strings.contains_any(project_name, "<>:\"/\\|?*") {
		fmt.eprintln("Error: Invalid character in project name")
		return
	}

	res, _ := strings.split(project_root, filepath.SEPARATOR_STRING)
	for dir in res {
		strings.write_string(&builder, dir)
		strings.write_string(&builder, filepath.SEPARATOR_STRING)
		if os.is_dir(strings.to_string(builder)) {
			continue
		} else {
			mkdir_err := os.make_directory(strings.to_string(builder))
			if mkdir_err != nil {
				fmt.eprintfln("Error creating directory: {:v} - {:v}", dir, mkdir_err)
				return
			}
		}
	}
	src_dir_path := filepath.join({project_root, "src"})
	src_dir_err := os.make_directory(src_dir_path)
	if src_dir_err != nil {
		fmt.eprintfln("Error creating the src directory: %v", src_dir_err)
		return
	}

	main_source, build_source := template_read(project_name)
	defer delete(main_source)
	defer delete(build_source)

	main_write_success := os.write_entire_file(filepath.join({project_root, "src", "main.odin"}), transmute([]byte)main_source)
	if !main_write_success {
		fmt.eprintln("Failed to write to main.odin")
		return
	}

	build_write_success := os.write_entire_file(filepath.join({project_root, "build.cmd"}), transmute([]byte)build_source)
	if !build_write_success {
		fmt.eprintln("Failed to write to main.odin")
		return
	}
}

// Create a new project in the current directory using directory name as the project name
create_project_init :: proc() {
	current_dir := os.get_current_directory()
	project_name := filepath.base(current_dir)

	src_dir_err := os.make_directory("src")
	if src_dir_err != nil {
		fmt.eprintfln("Error creating the src directory: %v", src_dir_err)
		return
	}

	main_source, build_source := template_read(project_name)
	defer delete(main_source)
	defer delete(build_source)

	main_write_success := os.write_entire_file(filepath.join({current_dir, "src", "main.odin"}), transmute([]byte)main_source)
	if !main_write_success {
		fmt.eprintln("Failed to write to main.odin")
		return
	}

	build_write_success := os.write_entire_file(filepath.join({current_dir, "build.cmd"}), transmute([]byte)build_source)
	if !build_write_success {
		fmt.eprintln("Failed to write to main.odin")
		return
	}
}