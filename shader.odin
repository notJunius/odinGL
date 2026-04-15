package renderer

import "core:fmt"
import "core:os"
import "core:strings"
import gl "vendor:OpenGL"

Shader :: struct {
	ID: u32,
}

make_shader :: proc(vertex_path, fragment_path: string) -> Shader {
	shader: Shader
	vertex_code: cstring
	fragment_code: cstring


	if vertex_data, ok := os.read_entire_file(vertex_path, context.allocator); ok == nil {
		vertex_code = strings.clone_to_cstring(string(vertex_data))
	} else {
		fmt.println("Failed reading vertex_path. Error: %v", ok)
	}

	if fragment_data, ok := os.read_entire_file(fragment_path, context.allocator); ok == nil {
		fragment_code = strings.clone_to_cstring(string(fragment_data))
	} else {
		fmt.println("Failed reading fragment_path. Error: %v", ok)
	}

	vertex, fragment: u32
	success: i32
	vertex = gl.CreateShader(gl.VERTEX_SHADER)
	gl.ShaderSource(vertex, 1, &vertex_code, nil)
	gl.CompileShader(vertex)
	gl.GetShaderiv(vertex, gl.COMPILE_STATUS, &success)
	if success == 0 {
		fmt.println("ERROR::SHADER::VERTEX::COMPILATION_FAILED")
	}
	fragment = gl.CreateShader(gl.FRAGMENT_SHADER)
	gl.ShaderSource(fragment, 1, &fragment_code, nil)
	gl.CompileShader(fragment)
	gl.GetShaderiv(fragment, gl.COMPILE_STATUS, &success)
	if success == 0 {
		fmt.println("ERROR::SHADER::FRAGMENT::COMPILATION_FAILED")
	}

	shader.ID = gl.CreateProgram()
	gl.AttachShader(shader.ID, vertex)
	gl.AttachShader(shader.ID, fragment)
	gl.LinkProgram(shader.ID)
	gl.GetShaderiv(shader.ID, gl.LINK_STATUS, &success)
	if success == 0 {
		fmt.println("ERROR::SHADER::PROGRAM::LINKING_FAILED")
	}
	gl.DeleteShader(vertex)
	gl.DeleteShader(fragment)


	return shader
}

use_shader :: proc(shader: Shader) {
	gl.UseProgram(shader.ID)
}

set_shader_bool :: proc(shader: Shader) {}
set_shader_int :: proc(shader: Shader) {}
set_shader_float :: proc(shader: Shader) {}

