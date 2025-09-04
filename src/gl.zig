const c = @import("c");
const std = @import("std");

pub fn vertexAttribPointer(
    index: u32,
    comptime size: enum { one, two, three, four },
    comptime ty: enum { float32, float64, uint, int, byte, unsignedByte },
    normalized: bool,
    stride: i32,
    offset: u32,
) void {
    const s = switch (size) {
        .one => 1,
        .two => 2,
        .three => 3,
        .four => 4,
    };

    const t = switch (ty) {
        .float32 => c.GL_FLOAT,
        .float64 => c.GL_DOUBLE,
        .uint => c.GL_UNSIGNED_INT,
        .int => c.GL_INT,
        .byte => c.GL_BYTE,
        .unsignedByte => c.GL_UNSIGNED_BYTE,
    };

    const o: [*c]c_uint = offset;
    c.glVertexAttribPointer(index, s, t, if (normalized) c.GL_TRUE else c.GL_FALSE, stride, o);
}

pub fn windowShouldClose(window: *c.GLFWwindow) bool {
    return (c.glfwWindowShouldClose(window) == 1);
}

pub fn clear(mask: c.GLbitfield) void {
    c.glClear(mask);
}

pub fn clearColor(r: f32, g: f32, b: f32, a: f32) void {
    c.glClearColor(r, g, b, a);
}

pub fn drawArrays(
    comptime ty: enum { triangles, },
    starting_index: i32,
    count: i32,
) void {
    const t = switch (ty) {
        .triangles => c.GL_TRIANGLES,
    };

    c.glDrawArrays(t, starting_index, count);
}

pub const ShaderType = enum(u3) {
    Fragment,
    Vertex,

    pub fn toGlType(self: ShaderType) c_uint {
        return switch (self) {
            .Fragment => c.GL_FRAGMENT_SHADER,
            .Vertex => c.GL_VERTEX_SHADER,
        };
    }

    pub fn toString(self: ShaderType) []const u8 {
        return switch (self) {
            .Fragment => "FRAGMENT_SHADER",
            .Vertex => "VERTEX_SHADER",
        };
    }
};

pub const Shader = struct {
    const Self = @This();

    pub const Error = error{
        CompileError,
    };

    id: u32,
    name: []const u8,
    t: ShaderType,

    pub fn create(shaderType: ShaderType, source: [:0]const u8, name: []const u8) Self {
        const id = c.glCreateShader(shaderType.toGlType());
        c.glShaderSource(id, 1, @ptrCast(&source), null);

        return .{
            .id = id,
            .name = name,
            .t = shaderType,
        };
    }

    pub fn compile(self: Self) !void {
        c.glCompileShader(self.id);

        var success: i32 = 1;
        c.glGetShaderiv(self.id, c.GL_COMPILE_STATUS, &success);
        if (success != 1) {
            // Read out and print error
            var infoLog = std.mem.zeroes([512:0]u8);
            c.glGetShaderInfoLog(self.id, 512, null, @ptrCast(&infoLog));
            std.debug.print("ERROR::SHADER::\"{s})\"::{s}\n: \"{s}\"\n\n", .{
                self.name,
                self.t.toString(),
                infoLog,
            });
            return Error.CompileError;
        }
    }

    // TODO(smolck): have deleted guard so shader struct can't be used
    // anymore after deleting?

    /// Should not use self after doing this
    pub fn delete(self: Self) void {
        c.glDeleteShader(self.id);
    }
};

pub const ShaderProgram = struct {
    const Self = @This();

    pid: u32,

    pub fn create() Self {
        return .{
            .pid = c.glCreateProgram(),
        };
    }

    pub fn attachShader(self: Self, shader: Shader) void {
        c.glAttachShader(self.pid, shader.id);
    }

    pub fn link(self: Self) void {
        c.glLinkProgram(self.pid);
    }

    pub fn use(self: Self) void {
        c.glUseProgram(self.pid);
    }

    pub fn set(self: Self, comptime T: type, name: [:0]const u8, value: T) void {
        const loc = c.glGetUniformLocation(self.pid, name);

        switch (T) {
            bool => c.glUniform1i(loc, @as(i32, value)),
            i32 => c.glUniform1i(loc, value),
            f32 => c.glUniform1f(loc, value),
            [3]f32 => c.glUniform3f(loc, value[0], value[1], value[2]),
            else => comptime unreachable,
        }
    }
};
