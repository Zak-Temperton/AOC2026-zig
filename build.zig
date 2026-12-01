const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "aoc",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);

    // zig build run -- [day] [input-file]
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    const run_step = b.step("run", "Run solutions: zig build run -- [day] [input-file]");
    run_step.dependOn(&run_cmd.step);

    // zig build bench -- [day] [input-file]  (always ReleaseFast)
    const bench_exe = b.addExecutable(.{
        .name = "aoc-bench",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/bench.zig"),
            .target = target,
            .optimize = .ReleaseFast,
        }),
    });
    const bench_cmd = b.addRunArtifact(bench_exe);
    bench_cmd.addPassthruArgs();
    const bench_step = b.step("bench", "Benchmark solutions: zig build bench -- [day] [input-file]");
    bench_step.dependOn(&bench_cmd.step);

    // zig build test  (runs every day's example tests)
    const tests = b.addTest(.{ .root_module = exe.root_module });
    const test_step = b.step("test", "Run example tests for all days");
    test_step.dependOn(&b.addRunArtifact(tests).step);
}
