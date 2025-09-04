const std = @import("std");
const c = @import("c");
const gl = @import("gl.zig");
const glfw = @import("glfw.zig");

pub fn framebufferSizeCallback(_: ?*c.GLFWwindow, width: c_int, height: c_int) callconv(.c) void {
    std.debug.print("width, height: {}, {}", .{ width, height });
    c.glViewport(0, 0, width, height);
}

pub fn errorCallback(e: c_int, desc: [*c]const u8) callconv(.c) void {
    std.debug.print("Error {}, {s}", .{ e, desc });
}

pub fn main() !void {
    var allocator: std.heap.GeneralPurposeAllocator(.{}) = .init;
    const gpa = allocator.allocator();
    _ = gpa;

    _ = c.glfwSetErrorCallback(errorCallback);

    if (c.glfwInit() != 1) {
        std.debug.print("bruh", .{});
        return;
    }

    c.glfwWindowHint(c.GLFW_CONTEXT_VERSION_MAJOR, 3);
    c.glfwWindowHint(c.GLFW_CONTEXT_VERSION_MINOR, 3);
    c.glfwWindowHint(c.GLFW_OPENGL_PROFILE, c.GLFW_OPENGL_CORE_PROFILE);
    c.glfwWindowHint(c.GLFW_OPENGL_FORWARD_COMPAT, c.GL_TRUE);

    const size = .{ .width = 640, .height = 480 };

    const window = c.glfwCreateWindow(size.width, size.height, "OpenGL Triangle", null, null) orelse {
        c.glfwTerminate();
        return;
    };

    c.glfwMakeContextCurrent(window);
    _ = c.glfwSetFramebufferSizeCallback(window, framebufferSizeCallback);

    if (c.gladLoadGL() != 1) {
        std.debug.print("Error loading glad?", .{});
        return;
    }

    const s = glfw.getWindowContentScale(window);
    c.glViewport(0, 0, size.width * @as(i32, @intFromFloat(s.xscale)), size.height * @as(i32, @intFromFloat(s.yscale)));

    const fragmentShader = gl.Shader.create(.Fragment, @embedFile("shaders/shader.frag"), "fragment shader");
    fragmentShader.compile() catch {
        std.debug.print("Error compiling fragment shader, exiting", .{});
        return;
    };

    const vertexShader = gl.Shader.create(
        .Vertex,
        @embedFile("shaders/shader.vert"),
        "vertex shader",
    );
    vertexShader.compile() catch {
        std.debug.print("Error compiling vertex shader, exiting", .{});
        return;
    };

    const shaderProgram = gl.ShaderProgram.create();
    shaderProgram.attachShader(vertexShader);
    shaderProgram.attachShader(fragmentShader);
    shaderProgram.link();
    shaderProgram.use();

    fragmentShader.delete();
    vertexShader.delete();

    // zig fmt: skip
    const vertices = [_]f32{
        // positions     // colors
         0.5, -0.5, 0.0, 1.0, 0.0, 0.0,   // bottom right
        -0.5, -0.5, 0.0, 0.0, 1.0, 0.0,   // bottom left
         0.0,  0.5, 0.0, 0.0, 0.0, 1.0    // top
    };

    var vbo: u32 = undefined;
    var vao: u32 = undefined;
    c.glGenBuffers(1, &vbo);
    c.glGenVertexArrays(1, &vao);
    c.glBindVertexArray(vao);

    c.glBindBuffer(c.GL_ARRAY_BUFFER, vbo);
    c.glBufferData(c.GL_ARRAY_BUFFER, @sizeOf(@TypeOf(vertices)), &vertices, c.GL_STATIC_DRAW);

    gl.vertexAttribPointer(0, .three, .float32, false, 6 * @sizeOf(f32), 0);
    c.glEnableVertexAttribArray(0);

    gl.vertexAttribPointer(1, .three, .float32, false, 6 * @sizeOf(f32), 3 * @sizeOf(f32));
    c.glEnableVertexAttribArray(1);

    while (!gl.windowShouldClose(window)) {
        gl.clear(c.GL_COLOR_BUFFER_BIT);
        c.glClearColor(0.2, 0.3, 0.3, 1.0);

        shaderProgram.use();
        c.glBindVertexArray(vao);
        c.glDrawArrays(c.GL_TRIANGLES, 0, 3);

        c.glfwSwapBuffers(window);
        c.glfwPollEvents();
    }
}
