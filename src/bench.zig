//! Advent of Code 2026 benchmark. Always built with ReleaseFast.
//!
//!   bench                 benchmark every day that has an input file
//!   bench <day>           benchmark one day using input/dayNN.txt
//!   bench <day> <file>    benchmark one day using a custom input file
//!
//! Each part runs once to warm up, then repeatedly until `budget_ns` has been
//! spent on it (at least `min_runs`, at most `max_runs` times). The arena is
//! reset between runs (keeping its memory), outside the timed region.

const std = @import("std");
const Io = std.Io;
const days = @import("days.zig");

const budget_ns: u64 = 1 * std.time.ns_per_s;
const min_runs = 10;
const max_runs = 100_000;

const Stats = struct {
    runs: usize,
    min: u64,
    median: u64,
    mean: u64,
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    const args = try init.minimal.args.toSlice(init.arena.allocator());

    var stdout_buf: [4096]u8 = undefined;
    var stdout_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buf);
    const out = &stdout_writer.interface;
    defer out.flush() catch {};

    const samples = try gpa.alloc(u64, max_runs);
    defer gpa.free(samples);

    try out.print("{s:<8} {s:>9} {s:>12} {s:>12} {s:>12}\n", .{ "", "runs", "min", "median", "mean" });

    if (args.len > 1) {
        const day = std.fmt.parseInt(usize, args[1], 10) catch {
            std.debug.print("invalid day: {s}\n", .{args[1]});
            return error.InvalidArgument;
        };
        if (day < 1 or day > days.all.len) {
            std.debug.print("day must be between 1 and {d}\n", .{days.all.len});
            return error.InvalidArgument;
        }
        const path = if (args.len > 2) args[2] else null;
        _ = try benchDay(io, gpa, out, samples, day, path, true);
    } else {
        var total: u64 = 0;
        inline for (1..days.all.len + 1) |day| {
            total += try benchDay(io, gpa, out, samples, day, null, false);
        }
        try out.print("\nTotal (sum of medians): {f}\n", .{dur(total)});
    }
}

/// Benchmarks both parts of one day; returns the sum of their medians.
fn benchDay(
    io: Io,
    gpa: std.mem.Allocator,
    out: *Io.Writer,
    samples: []u64,
    day: usize,
    path_override: ?[]const u8,
    report_missing: bool,
) !u64 {
    var path_buf: [64]u8 = undefined;
    const path = path_override orelse try std.fmt.bufPrint(&path_buf, "input/day{d:0>2}.txt", .{day});

    const raw = Io.Dir.cwd().readFileAlloc(io, path, gpa, .unlimited) catch |err| switch (err) {
        error.FileNotFound => {
            if (report_missing) try out.print("Day {d:0>2}: no input at {s}\n", .{ day, path });
            return 0;
        },
        else => return err,
    };
    defer gpa.free(raw);
    const input = std.mem.trimEnd(u8, raw, "\r\n");

    try out.print("Day {d:0>2}\n", .{day});
    try out.flush();
    var total: u64 = 0;
    inline for (days.all, 1..) |Day, n| {
        if (n == day) {
            total += try benchPart(io, out, samples, 1, Day.part1, input);
            total += try benchPart(io, out, samples, 2, Day.part2, input);
        }
    }
    return total;
}

/// Returns the median, or 0 if the part isn't implemented or errors.
fn benchPart(
    io: Io,
    out: *Io.Writer,
    samples: []u64,
    part: u8,
    comptime solve: anytype,
    input: []const u8,
) !u64 {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    defer arena.deinit();

    // Warm-up run, which also tells us whether the part works at all.
    if (solve(arena.allocator(), input)) |value| {
        std.mem.doNotOptimizeAway(value);
    } else |err| {
        if (err == error.NotImplemented) {
            try out.print("  Part {d}  -\n", .{part});
        } else {
            try out.print("  Part {d}  error.{s}\n", .{ part, @errorName(err) });
        }
        try out.flush();
        return 0;
    }

    var runs: usize = 0;
    var spent: u64 = 0;
    while (runs < samples.len and (runs < min_runs or spent < budget_ns)) : (runs += 1) {
        _ = arena.reset(.retain_capacity);
        const start = Io.Timestamp.now(io, .awake);
        const value = solve(arena.allocator(), input) catch unreachable; // succeeded in warm-up
        const elapsed = start.untilNow(io, .awake);
        std.mem.doNotOptimizeAway(value);

        const ns: u64 = @intCast(@max(0, elapsed.nanoseconds));
        samples[runs] = ns;
        spent += ns;
    }

    const s = stats(samples[0..runs]);
    var bufs: [3][32]u8 = undefined;
    try out.print("  Part {d} {d:>9} {s:>12} {s:>12} {s:>12}\n", .{
        part, s.runs, fmtDur(&bufs[0], s.min), fmtDur(&bufs[1], s.median), fmtDur(&bufs[2], s.mean),
    });
    try out.flush();
    return s.median;
}

fn stats(samples: []u64) Stats {
    std.mem.sort(u64, samples, {}, std.sort.asc(u64));
    var sum: u128 = 0;
    for (samples) |x| sum += x;
    const mid = samples.len / 2;
    const median = if (samples.len % 2 == 1) samples[mid] else (samples[mid - 1] + samples[mid]) / 2;
    return .{
        .runs = samples.len,
        .min = samples[0],
        .median = median,
        .mean = @intCast(sum / samples.len),
    };
}

fn dur(ns: u64) Io.Duration {
    return .fromNanoseconds(ns);
}

/// Formats a duration into `buf` so it can be padded like a string.
fn fmtDur(buf: []u8, ns: u64) []const u8 {
    return std.fmt.bufPrint(buf, "{f}", .{dur(ns)}) catch "?";
}
