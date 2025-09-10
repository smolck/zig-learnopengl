const std = @import("std");
const builtin = @import("builtin");

fn addGlfwConfigureCompile(b: *std.Build, exe: *std.Build.Step.Compile) void {
    b.build_root.handle.access("deps/glfw/build/src/libglfw3.a", .{
        .mode = .read_only,
    }) catch {
        const configure_glfw = b.addSystemCommand(&.{ "cmake", "-S", ".", "-B", "build" });
        configure_glfw.setCwd(b.path("deps/glfw"));

        const compile_glfw = b.addSystemCommand(&.{ "cmake", "--build", "build" });
        compile_glfw.setCwd(b.path("deps/glfw"));
        compile_glfw.step.dependOn(&configure_glfw.step);

        exe.step.dependOn(&compile_glfw.step);
    };

    if (builtin.os.tag == .macos) {
        exe.linkFramework("QuartzCore");
        exe.linkFramework("Cocoa");
        exe.linkFramework("OpenGL");
        exe.linkFramework("IOKit");
    }
}

fn addCglmConfigureCompile(b: *std.Build, exe: *std.Build.Step.Compile) void {
    b.build_root.handle.access("deps/cglm/build/libcglm.a", .{
        .mode = .read_only,
    }) catch {
        const makeBuildDir = b.addSystemCommand(&.{ "mkdir", "build" });
        makeBuildDir.setCwd(b.path("deps/cglm"));

        const configure = b.addSystemCommand(&.{ "cmake", "..", "-DCGLM_STATIC=ON" });
        configure.setCwd(b.path("deps/cglm/build"));
        configure.step.dependOn(&makeBuildDir.step);

        const make = b.addSystemCommand(&.{ "make" });
        make.setCwd(b.path("deps/cglm/build"));
        make.step.dependOn(&configure.step);

        exe.step.dependOn(&make.step);
    };
}

// Although this function looks imperative, note that its job is to
// declaratively construct a build graph that will be executed by an external
// runner.
pub fn build(b: *std.Build) void {
    // Standard target options allows the person running `zig build` to choose
    // what target to build for. Here we do not override the defaults, which
    // means any target is allowed, and the default is native. Other options
    // for restricting supported target set are available.
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const translate_c = b.addTranslateC(.{
        .root_source_file = b.path("src/c/include/c.h"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    translate_c.addIncludePath(b.path("deps/glfw/include"));
    translate_c.addIncludePath(b.path("src/c/include"));
    translate_c.addIncludePath(b.path("deps/cglm/include/"));

    // translate_c.addIncludePath(b.path("deps/glfw/include"));

    // This is so it can find the vulkan headers, I think currently
    // in Zig the build system is kind of limited with the linkSystemLibrary thing
    // so this is a stop-gap solution I guess?
    // could use cImport but we be doing the futureproof shit cuz cimport is planned
    // to be gone apparently?
    // translate_c.addIncludePath(b.path("/usr/local/include/"));
    // translate_c.addIncludePath(b.path("extern/glfw/include"));

    const c_module = translate_c.createModule();
    c_module.resolved_target = target;
    c_module.addIncludePath(b.path("deps/glfw/include"));
    c_module.addIncludePath(b.path("src/c/include"));

    c_module.addObjectFile(b.path("deps/glfw/build/src/libglfw3.a"));
    c_module.addObjectFile(b.path("deps/cglm/build/libcglm.a"));

    c_module.linkSystemLibrary("vulkan", .{});
    c_module.addCSourceFile(.{
        .file = b.path("src/c/src/glad.c"),
    });
    c_module.addCSourceFile(.{
        .file = b.path("src/c/src/stb_impl.c"),
    });

    const root_mod = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{},
        });

    const exe = b.addExecutable(.{
        .name = "zig_learnopengl",
        .root_module = root_mod,
    });

    addGlfwConfigureCompile(b, exe);
    addCglmConfigureCompile(b, exe);
    exe.root_module.addImport("c", c_module);

    // b.installDirectory(.{
    //     .source_dir = b.path("assets"),
    //     .install_dir = .{ .prefix = {} },
    //     .install_subdir = "assets",
    // });

    // This declares intent for the executable to be installed into the
    // standard location when the user invokes the "install" step (the default
    // step when running `zig build`).
    b.installArtifact(exe);

    // This *creates* a Run step in the build graph, to be executed when another
    // step is evaluated that depends on it. The next line below will establish
    // such a dependency.
    const run_cmd = b.addRunArtifact(exe);

    // By making the run step depend on the install step, it will be run from the
    // installation directory rather than directly from within the cache directory.
    // This is not necessary, however, if the application depends on other installed
    // files, this ensures they will be present and in the expected location.
    run_cmd.step.dependOn(b.getInstallStep());

    // This allows the user to pass arguments to the application in the build
    // command itself, like this: `zig build run -- arg1 arg2 etc`
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    // This creates a build step. It will be visible in the `zig build --help` menu,
    // and can be selected like this: `zig build run`
    // This will evaluate the `run` step rather than the default, which is "install".
    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);

    // Creates a step for unit testing. This only builds the test executable
    // but does not run it.
    const exe_unit_tests = b.addTest(.{
        .root_module = root_mod,
    });

    const run_exe_unit_tests = b.addRunArtifact(exe_unit_tests);

    // Similar to creating the run step earlier, this exposes a `test` step to
    // the `zig build --help` menu, providing a way for the user to request
    // running the unit tests.
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_exe_unit_tests.step);
}
