const c = @import("c");
const lm = @import("lm.zig");

const Self = @This();

pos: lm.V3,
target: lm.V3,
direction: lm.V3,
up: lm.V3,

view: lm.Mat4,

x: f32,
y: f32,
z: f32,

pub fn init(params: struct {
    start_pos: lm.V3,
    target: lm.V3,
}) Self {
    var dir = params.start_pos;
    dir = lm.vec3_subtract(dir, params.target);
    lm.vec3_normalize(&dir);

    var cameraRight = lm.vec3(0, 0, 0);
    var up = lm.vec3(0, 1, 0);

    c.glmc_vec3_cross(&up, &dir, &cameraRight);
    lm.vec3_normalize(&cameraRight);

    var cameraUp = lm.vec3(0, 0, 0);
    c.glmc_vec3_cross(&dir, &cameraRight, &cameraUp);

    var view = lm.Mat4.initIdentity();
    view.lookAt(lm.vec3(params.start_pos[0], params.start_pos[1], params.start_pos[2]), lm.vec3(0, 0, 0), lm.vec3(0, 1, 0));

    return .{
        .pos = params.start_pos,
        .target = params.target,
        .direction = dir,
        .up = cameraUp,
        .view = view,
        .x = params.start_pos[0],
        .y = params.start_pos[1],
        .z = params.start_pos[2],
    };
}

pub fn set_pos(self: *Self, x: f32, y: f32, z: f32, update_view: bool) void {
    self.x = x;
    self.y = y;
    self.z = z;

    if (update_view) {
        self.view.lookAt(lm.vec3(self.x, self.y, self.z), lm.vec3(0, 0, 0), lm.vec3(0, 1, 0));
    }
}
