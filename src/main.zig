const std = @import("std");
const c = @import("c");
const gl = @import("gl.zig");
const glfw = @import("glfw.zig");
const lm = @import("lm.zig");
const Camera = @import("camera.zig");

pub fn getTime32() f32 {
    return @floatCast(c.glfwGetTime());
}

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

const vertices = [_]f32{
    -0.5, -0.5, -0.5,  0.0, 0.0,
     0.5, -0.5, -0.5,  1.0, 0.0,
     0.5,  0.5, -0.5,  1.0, 1.0,
     0.5,  0.5, -0.5,  1.0, 1.0,
    -0.5,  0.5, -0.5,  0.0, 1.0,
    -0.5, -0.5, -0.5,  0.0, 0.0,

    -0.5, -0.5,  0.5,  0.0, 0.0,
     0.5, -0.5,  0.5,  1.0, 0.0,
     0.5,  0.5,  0.5,  1.0, 1.0,
     0.5,  0.5,  0.5,  1.0, 1.0,
    -0.5,  0.5,  0.5,  0.0, 1.0,
    -0.5, -0.5,  0.5,  0.0, 0.0,

    -0.5,  0.5,  0.5,  1.0, 0.0,
    -0.5,  0.5, -0.5,  1.0, 1.0,
    -0.5, -0.5, -0.5,  0.0, 1.0,
    -0.5, -0.5, -0.5,  0.0, 1.0,
    -0.5, -0.5,  0.5,  0.0, 0.0,
    -0.5,  0.5,  0.5,  1.0, 0.0,

     0.5,  0.5,  0.5,  1.0, 0.0,
     0.5,  0.5, -0.5,  1.0, 1.0,
     0.5, -0.5, -0.5,  0.0, 1.0,
     0.5, -0.5, -0.5,  0.0, 1.0,
     0.5, -0.5,  0.5,  0.0, 0.0,
     0.5,  0.5,  0.5,  1.0, 0.0,

    -0.5, -0.5, -0.5,  0.0, 1.0,
     0.5, -0.5, -0.5,  1.0, 1.0,
     0.5, -0.5,  0.5,  1.0, 0.0,
     0.5, -0.5,  0.5,  1.0, 0.0,
    -0.5, -0.5,  0.5,  0.0, 0.0,
    -0.5, -0.5, -0.5,  0.0, 1.0,

    -0.5,  0.5, -0.5,  0.0, 1.0,
     0.5,  0.5, -0.5,  1.0, 1.0,
     0.5,  0.5,  0.5,  1.0, 0.0,
     0.5,  0.5,  0.5,  1.0, 0.0,
    -0.5,  0.5,  0.5,  0.0, 0.0,
    -0.5,  0.5, -0.5,  0.0, 1.0
};

    // const vertices = [_]f32{
    //      // positions      // colors        // texture coords
    //      0.5,  0.5, 0.0,   1.0, 0.0, 0.0,   1.0, 1.0,   // top right
    //      0.5, -0.5, 0.0,   0.0, 1.0, 0.0,   1.0, 0.0,   // bottom right
    //     -0.5, -0.5, 0.0,   0.0, 0.0, 1.0,   0.0, 0.0,   // bottom left
    //     -0.5,  0.5, 0.0,   1.0, 1.0, 0.0,   0.0, 1.0    // top left
    // };

    // const indices = [_]i32{
    //     0, 1, 3, // first triangle
    //     1, 2, 3  // second triangle
    // };

    var vbo: u32 = undefined;
    var vao: u32 = undefined;
    // var ebo: u32 = undefined;

    c.glGenVertexArrays(1, &vao);
    c.glGenBuffers(1, &vbo);
    // c.glGenBuffers(1, &ebo);

    c.glBindVertexArray(vao);

    c.glBindBuffer(c.GL_ARRAY_BUFFER, vbo);
    c.glBufferData(c.GL_ARRAY_BUFFER, @sizeOf(@TypeOf(vertices)), &vertices, c.GL_STATIC_DRAW);

    // c.glBindBuffer(c.GL_ELEMENT_ARRAY_BUFFER, ebo);
    // c.glBufferData(c.GL_ELEMENT_ARRAY_BUFFER, @sizeOf(@TypeOf(indices)), &indices, c.GL_STATIC_DRAW);

    // const stride = 8 * @sizeOf(f32);
    const stride = 5 * @sizeOf(f32);

    gl.vertexAttribPointer(0, .three, .float32, false, stride, 0);
    c.glEnableVertexAttribArray(0);

    gl.vertexAttribPointer(1, .two, .float32, false, stride, 3 * @sizeOf(f32));
    c.glEnableVertexAttribArray(1);

    // gl.vertexAttribPointer(2, .two, .float32, false, stride, 6 * @sizeOf(f32));
    // c.glEnableVertexAttribArray(2);

    var texture1: u32 = undefined;
    c.glGenTextures(1, &texture1);
    c.glBindTexture(c.GL_TEXTURE_2D, texture1);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_S, c.GL_REPEAT);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_T, c.GL_REPEAT);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MIN_FILTER, c.GL_LINEAR_MIPMAP_LINEAR);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MAG_FILTER, c.GL_LINEAR);

    c.stbi_set_flip_vertically_on_load(1);

    var width: i32, var height: i32, var channels: i32 = .{ 0, 0, 0 };
    const container_data = @embedFile("assets/container.jpg");
    const data = c.stbi_load_from_memory(container_data, container_data.len, &width, &height, &channels, 0);
    if (data != null) {
        c.glTexImage2D(c.GL_TEXTURE_2D, 0, c.GL_RGB, width, height, 0, c.GL_RGB, c.GL_UNSIGNED_BYTE, data);
        c.glGenerateMipmap(c.GL_TEXTURE_2D);
    } else {
        std.debug.print("Failed to load container texture", .{});
    }
    defer c.stbi_image_free(data);

    var texture2: u32 = undefined;
    c.glGenTextures(1, &texture2);
    c.glBindTexture(c.GL_TEXTURE_2D, texture2);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_S, c.GL_REPEAT);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_T, c.GL_REPEAT);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MIN_FILTER, c.GL_LINEAR_MIPMAP_LINEAR);
    c.glTexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MAG_FILTER, c.GL_LINEAR);

    const awesomeface = @embedFile("assets/awesomeface.png");
    const awesomeface_data = c.stbi_load_from_memory(awesomeface, awesomeface.len, &width, &height, &channels, 0);
    if (awesomeface_data != null) {
        c.glTexImage2D(c.GL_TEXTURE_2D, 0, c.GL_RGB, width, height, 0, c.GL_RGBA, c.GL_UNSIGNED_BYTE, awesomeface_data);
        c.glGenerateMipmap(c.GL_TEXTURE_2D);
    } else {
        std.debug.print("Failed to load container texture", .{});
    }
    defer c.stbi_image_free(awesomeface_data);

    shaderProgram.use();
    shaderProgram.set("containerTexture", 0);
    shaderProgram.set("awesomefaceTexture", 1);

    var model = lm.Mat4.initIdentity();
    model.rotate(c.glm_rad(-55.0), lm.vec3(1, 0, 0));

    var camera = Camera.init(.{
        .start_pos = lm.vec3(0, 0, 3),
        .target = lm.vec3(0, 0, 0),
    });

    var projection: lm.M4x4 = undefined;
    c.glmc_perspective(
        c.glm_rad(45), size.width / size.height, 0.1, 100.0, &projection);

    shaderProgram.set("model", model.inner);
    shaderProgram.set("view", camera.view.inner);
    shaderProgram.set("projection", projection);

    var previous = getTime32();
    var deltaT = getTime32() - previous;

    c.glEnable(c.GL_DEPTH_TEST);

const cubePositions = [_]lm.V3{
    lm.vec3( 0.0,  0.0,  0.0), 
    lm.vec3( 2.0,  5.0, -15.0), 
    lm.vec3(-1.5, -2.2, -2.5),  
    lm.vec3(-3.8, -2.0, -12.3),  
    lm.vec3( 2.4, -0.4, -3.5),  
    lm.vec3(-1.7,  3.0, -7.5),  
    lm.vec3( 1.3, -2.0, -2.5),  
    lm.vec3( 1.5,  2.0, -2.5), 
    lm.vec3( 1.5,  0.2, -1.5), 
    lm.vec3(-1.3,  1.0, -1.5)  
};

    while (!gl.windowShouldClose(window)) {
        gl.clear(c.GL_COLOR_BUFFER_BIT | c.GL_DEPTH_BUFFER_BIT);
        gl.clearColor(0.2, 0.3, 0.3, 1.0);

        shaderProgram.use();
        c.glActiveTexture(c.GL_TEXTURE0);
        c.glBindTexture(c.GL_TEXTURE_2D, texture1);
        c.glActiveTexture(c.GL_TEXTURE1);
        c.glBindTexture(c.GL_TEXTURE_2D, texture2);

        const radius = 10.0;
        const camX = std.math.sin(getTime32()) * radius;
        const camZ = std.math.cos(getTime32()) * radius;

        camera.set_pos(camX, 0, camZ, true);
        shaderProgram.set("view", camera.view.inner);

        // model.rotate(deltaT * c.glm_rad(50.0), lm.vec3(0.5, 1.0, 0.0));
        // shaderProgram.set(lm.M4x4, "model", model.inner);

        c.glBindVertexArray(vao);
        for (cubePositions, 0..) |pos, i| {
            var m = lm.Mat4.initIdentity();
            m.translate(pos);

            const angle = 20.0 * @as(f32, @floatFromInt(i));
            m.rotate(c.glm_rad(angle), lm.vec3(1.0, 0.3, 0.5));
            shaderProgram.set("model", m.inner);

            gl.drawArrays(.Triangles, 0, 36);
        }
        // gl.drawElements(.Triangles, 6, .uint, 0);

        c.glfwSwapBuffers(window);
        c.glfwPollEvents();

        deltaT = getTime32() - previous;
        previous = getTime32();
    }
}
