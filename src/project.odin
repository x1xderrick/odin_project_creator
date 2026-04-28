package odin_project_creator

import "core:fmt"
import "core:os"
import "core:strings"

// Create a new project with the project name being last directory in path given
create_project_new :: proc(path : string) {
	builder, builder_err := strings.builder_make()
	if builder_err != nil {
		fmt.eprintfln("Failed to create string builder: {:v}", builder_err)
		return
	}

	project_root, cleaned_err := os.clean_path(path, context.allocator)
	if cleaned_err != nil {
		fmt.eprintfln("Error cleaning path: {:v} - {:v}", path, cleaned_err)
		return
	}

	abs_path, abs_err := os.get_absolute_path(project_root, context.allocator)
	if abs_err != nil {
		fmt.eprintfln("Failed to get absolute path from: {:v}", project_root)
		return
	}

	project_name := os.base(project_root)
	// // NOTE: This doesn't exactly work. Example `>` tries to redirect output
	if strings.contains_any(project_name, "<>:\"/\\|?*") {
		fmt.eprintln("Error: Invalid character in project name")
		return
	}

	res, _ := strings.split(project_root, os.Path_Separator_String)
	for dir in res {
		strings.write_string(&builder, dir)
		strings.write_string(&builder, os.Path_Separator_String)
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
	src_dir_path, src_dir_path_err := os.join_path({project_root, "src"}, context.allocator)
	if src_dir_path_err != nil {
		fmt.eprintfln("Error creating the src path: %v", src_dir_path_err)
		return
	}

	src_dir_err := os.make_directory(src_dir_path)
	if src_dir_err != nil {
		fmt.eprintfln("Error creating the src directory: %v", src_dir_err)
		return
	}

	main_source, build_source := template_read(project_name)
	defer delete(main_source)
	defer delete(build_source)

	main_str, main_str_err := os.join_path({project_root, "src", "main.odin"}, context.allocator)
	if main_str_err != nil {
		fmt.eprintfln("Error creating the main src path: %v", main_str_err)
		return
	}

	main_write_err := os.write_entire_file(main_str, main_source)
	if main_write_err != nil {
		fmt.eprintln("Failed to write to main.odin")
		return
	}

	build_str, build_str_err := os.join_path({project_root, "build.cmd"}, context.allocator)
	if build_str_err != nil {
		fmt.eprintln("Failed to create build str path")
		return
	}

	build_write_err := os.write_entire_file(build_str, build_source)
	if build_write_err != nil {
		fmt.eprintln("Failed to write to build.cmd")
		return
	}
}

// Create a new project in the current directory using directory name as the project name
create_project_init :: proc() {
	current_dir, current_dir_err := os.get_working_directory(context.allocator)
	if current_dir_err != nil {
		fmt.eprintln("Failled to get current working directory")
		return
	}

	project_name := os.base(current_dir)

	src_dir_err := os.make_directory("src")
	if src_dir_err != nil {
		fmt.eprintfln("Error creating the src directory: %v", src_dir_err)
		return
	}

	main_source, build_source := template_read(project_name)
	defer delete(main_source)
	defer delete(build_source)

	project_str, project_str_err := os.join_path({current_dir, "src", "main.odin"}, context.allocator)
	if project_str_err != nil {
		fmt.eprintln("Failed to create project string")
		return
	}

	main_write_err := os.write_entire_file(project_str, main_source)
	if main_write_err != nil {
		fmt.eprintln("Failed to write to main.odin")
		return
	}

	build_str, build_str_err := os.join_path({current_dir, "build.cmd"}, context.allocator)
	if build_str_err != nil {
		fmt.eprintln("Failed to create to build string")
		return
	}

	build_write_success := os.write_entire_file(build_str, build_source)
	if build_write_success != nil {
		fmt.eprintln("Failed to write to build.cmd")
		return
	}
}