pub const c = @import("c");

pub const M4x4 = [4][4]f32;
pub const V3 = [3]f32;
pub const V4 = [4]f32;

pub const MAT4_ZERO = [4][4]f32{
    .{0, 0, 0, 0},
    .{0, 0, 0, 0},
    .{0, 0, 0, 0},
    .{0, 0, 0, 0}
};

pub const MAT4_IDENTITY = [4][4]f32{
    .{1, 0, 0, 0},
    .{0, 1, 0, 0},
    .{0, 0, 1, 0},
    .{0, 0, 0, 1}
};

pub fn vec3(x: f32, y: f32, z: f32) [3]f32 {
    return [3]f32 { x, y, z };
}

pub fn vec3_subtract(l: V3, r: V3) [3]f32 {
    var res = [3]f32{0, 0, 0};
    res[0] = l[0] - r[0];
    res[1] = l[1] - r[1];
    res[2] = l[2] - r[2];

    return res;
}

pub fn vec3_normalize(v: *V3) void {
    c.glmc_vec3_normalize(v);
}

pub fn Vector(comptime N: u32) type {
    if (N <= 1) {
        comptime unreachable;
    }

    return struct {
        inner: [N]f32,
    };
}

pub const Mat4 = struct {
    const Self = @This();

    inner: [4][4]f32,

    pub fn initIdentity() Self {
        return .{
            .inner = MAT4_IDENTITY,
        };
    }

    pub fn initZero() Self {
        return .{
            .inner = MAT4_ZERO,
        };
    }

    pub fn withInner(inner: [4][4]f32) Self {
        return .{
            .inner = inner,
        };
    }

    pub fn rotate(self: *Self, rad: f32, axis: [3]f32) void {
        var a = axis;
        c.glmc_rotate(&self.inner, rad, &a);
    }

    pub fn scale(self: *Self, x: f32, y: f32, z: f32) void {
        var s = [3]f32{ x, y, z }; 
        c.glmc_scale(&self.inner, &s);
    }

    pub fn translate(self: *Self, v: V3) void {
        self.translateXYZ(v[0], v[1], v[2]);
    }

    pub fn translateXYZ(self: *Self, x: f32, y: f32, z: f32) void {
        var t = [3]f32{ x, y, z };
        c.glmc_translate(&self.inner, &t);
    }

    pub fn normalize(self: *Self) void {
        c.glmc_vec3_normalize(self.inner);
    }

    pub fn lookAt(self: *Self, pos: V3, target: V3, up: V3) void {
        var p = pos;
        var t = target;
        var u = up;
        c.glmc_lookat(&p, &t, &u, &self.inner);
    }
};
