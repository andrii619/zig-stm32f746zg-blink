// const Builder = @import("std").build.Builder;
const builtin = @import("builtin");
const std = @import("std");

pub fn build(b: *std.Build) void {
    // Target STM32F407VG
    const target = b.standardTargetOptions(.{ .default_target = .{ .abi = .eabihf, .os_tag = .freestanding, .cpu_arch = .thumb, .cpu_model = .{ .explicit = &std.Target.arm.cpu.cortex_m4 } } });
    const optimization = b.standardOptimizeOption(.{ .preferred_optimize_mode = .Debug });

    // Standard release options allow the person running `zig build` to select
    // between Debug, ReleaseSafe, ReleaseFast, and ReleaseSmall.
    // const mode = b.standardReleaseOptions();

    // const elf = b.addExecutable("zig-stm32-blink.elf", "src/startup.zig");
    // elf.setTarget(target);
    // elf.setBuildMode(mode);

    const exe = b.addExecutable(.{
        .name = "zig-stm32-blink.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("./src/startup.zig"),
            .target = target,
            .optimize = optimization,
        }),
        // .link_libc = false,
    });
    exe.entry = .{
        .symbol_name = "resetHandler",
    };

    // const vector_obj = b.addObject("vector", "src/vector.zig");
    // vector_obj.setTarget(target);
    // vector_obj.setBuildMode(mode);
    //
    const vector_obj = b.addObject(.{ .name = "vector", .root_module = b.createModule(.{ .root_source_file = b.path("./src/vector.zig"), .target = target, .optimize = optimization }) });

    // elf.addObject(vector_obj);
    exe.addObject(vector_obj);
    // elf.setLinkerScriptPath(.{ .path = "src/linker.ld" });
    exe.setLinkerScript(.{ .src_path = .{ .owner = b, .sub_path = "./src/linker.ld" } });

    // const bin = b.addInstallBinFile("zig-stm32-blink.bin", .{});
    const bin = b.addInstallBinFile(.{ .src_path = .{ .owner = b, .sub_path = "zig-stm32-blink.bin" } }, "./zig-stm32-blink.bin");
    const bin_step = b.step("bin", "Generate binary file to be flashed");
    bin_step.dependOn(&bin.step);

    const flash_cmd = b.addSystemCommand(&[_][]const u8{
        "st-flash",
        "write",
        // b.getInstallPath(bin.dest_dir, bin.dest_filename),
        b.getInstallPath(bin.dir, bin.dest_rel_path),
        "0x8000000",
    });
    flash_cmd.step.dependOn(&bin.step);
    const flash_step = b.step("flash", "Flash and run the app on your STM32F4Discovery");
    flash_step.dependOn(&flash_cmd.step);

    b.default_step.dependOn(&exe.step);
    b.installArtifact(exe);
}
