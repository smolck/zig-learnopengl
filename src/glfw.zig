const c = @import("c");

pub fn getWindowContentScale(window: ?*c.GLFWwindow) struct { xscale: f32, yscale: f32 } {
    var xscale: f32 = 1.0;
    var yscale: f32 = 1.0;

    c.glfwGetWindowContentScale(window, &xscale, &yscale);

    return .{
        .xscale = xscale,
        .yscale = yscale,
    };
}
