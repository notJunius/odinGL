package renderer

import "core:fmt"
import gl "vendor:OpenGL"
import "vendor:glfw"


GL_VERSION_MAJOR :: 4
GL_VERSION_MINOR :: 4

// ----------------------------------------

main :: proc() {
	glfw.Init()
	defer glfw.Terminate()


	// window shii -----------------------------------------------------------
	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 4)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 4)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

	window := glfw.CreateWindow(800, 600, "learnOpenGL", nil, nil)
	if window == nil {
		fmt.println("Failed to create GLFW window")
		glfw.Terminate()
	}
	glfw.MakeContextCurrent(window)
	gl.load_up_to(GL_VERSION_MAJOR, GL_VERSION_MINOR, proc(p: rawptr, name: cstring) {
		(^rawptr)(p)^ = glfw.GetProcAddress(name)
	})
	glfw.SetFramebufferSizeCallback(window, framebuffer_size_callback)
	// ------------------------------------------------------------------

	vertices := [?]f32 {
		// positions         // colors
		0.5,
		-0.5,
		0.0,
		1.0,
		0.0,
		0.0, // bottom right
		-0.5,
		-0.5,
		0.0,
		0.0,
		1.0,
		0.0, // bottom left
		0.0,
		0.5,
		0.0,
		0.0,
		0.0,
		1.0, // top
	}

	first_shader := make_shader(
		"./shaders/firstVertexShader.txt",
		"./shaders/firstFragmentShader.txt",
	)


	VAO: u32
	gl.GenVertexArrays(1, &VAO)
	gl.BindVertexArray(VAO)

	VBO: u32
	gl.GenBuffers(1, &VBO)
	gl.BindBuffer(gl.ARRAY_BUFFER, VBO)
	gl.BufferData(gl.ARRAY_BUFFER, size_of(vertices), &vertices, gl.STATIC_DRAW)
	//position attribute
	gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 6 * size_of(f32), cast(uintptr)0)
	gl.EnableVertexAttribArray(0)
	// color attribute
	gl.VertexAttribPointer(
		1,
		3,
		gl.FLOAT,
		gl.FALSE,
		6 * size_of(f32),
		cast(uintptr)(3 * size_of(f32)),
	)
	gl.EnableVertexAttribArray(1)


	for !glfw.WindowShouldClose(window) {
		process_input(window)


		gl.ClearColor(0.2, 0.3, 0.3, 1.0)
		gl.Clear(gl.COLOR_BUFFER_BIT)

		use_shader(first_shader)
		gl.BindVertexArray(VAO)
		gl.DrawArrays(gl.TRIANGLES, 0, 3)


		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}


framebuffer_size_callback :: proc "c" (window: glfw.WindowHandle, width, height: i32) {
	gl.Viewport(0, 0, width, height)
}

process_input :: proc(window: glfw.WindowHandle) {
	if glfw.GetKey(window, glfw.KEY_ESCAPE) == glfw.PRESS {
		glfw.SetWindowShouldClose(window, true)
	}
}

