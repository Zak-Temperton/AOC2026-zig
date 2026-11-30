//! Advent of Code 2026 runner.
//!
//!   aoc                 run every day that has an input file
//!   aoc <day>           run one day using input/dayNN.txt
//!   aoc <day> <file>    run one day using a custom input file (e.g. an example)
//!
//! Each part is timed individually (input is read before timing starts).

const std = @import("std");
const Io = std.Io;
const days = @import("days.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    const args = try init.minimal.args.toSlice(init.arena.allocator());

    var stdout_buf: [4096]u8 = undefined;
    var stdout_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buf);
    const out = &stdout_writer.interface;
    defer out.flush() catch {};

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
        _ = try runDay(io, gpa, out, day, path, true);
    } else {
        var total: Io.Duration = .zero;
        inline for (1..days.all.len + 1) |day| {
            total.nanoseconds += (try runDay(io, gpa, out, day, null, false)).nanoseconds;
        }
        try out.print("\nTotal: {f}\n", .{total});
    }
}

/// Runs both parts of one day; returns the combined solve time.
fn runDay(
    io: Io,
    gpa: std.mem.Allocator,
    out: *Io.Writer,
    day: usize,
    path_override: ?[]const u8,
    report_missing: bool,
) !Io.Duration {
    var path_buf: [64]u8 = undefined;
    const path = path_override orelse try std.fmt.bufPrint(&path_buf, "input/day{d:0>2}.txt", .{day});

    const raw = Io.Dir.cwd().readFileAlloc(io, path, gpa, .unlimited) catch |err| switch (err) {
        error.FileNotFound => {
            if (report_missing) try out.print("Day {d:0>2}: no input at {s}\n", .{ day, path });
            return .zero;
        },
        else => return err,
    };
    defer gpa.free(raw);
    const input = std.mem.trimEnd(u8, raw, "\r\n");

    try out.print("Day {d:0>2}\n", .{day});
    var total: Io.Duration = .zero;
    inline for (days.all, 1..) |Day, n| {
        if (n == day) {
            total.nanoseconds += (try runPart(io, out, 1, Day.part1, input)).nanoseconds;
            total.nanoseconds += (try runPart(io, out, 2, Day.part2, input)).nanoseconds;
        }
    }
    try out.flush();
    return total;
}

fn runPart(io: Io, out: *Io.Writer, part: u8, comptime solve: anytype, input: []const u8) !Io.Duration {
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    defer arena.deinit();

    const start = Io.Timestamp.now(io, .awake);
    const result = solve(arena.allocator(), input);
    const elapsed = start.untilNow(io, .awake);

    var answer_buf: [128]u8 = undefined;
    const answer: []const u8 = if (result) |value|
        formatAnswer(&answer_buf, value)
    else |err| blk: {
        if (err == error.NotImplemented) {
            try out.print("  Part {d}: -\n", .{part});
            return .zero;
        }
        break :blk try std.fmt.bufPrint(&answer_buf, "error.{s}", .{@errorName(err)});
    };
    try out.print("  Part {d}: {s:<24} ({f})\n", .{ part, answer, elapsed });
    return elapsed;
}

fn formatAnswer(buf: []u8, value: anytype) []const u8 {
    const T = @TypeOf(value);
    const is_string = comptime switch (@typeInfo(T)) {
        .pointer => |p| p.child == u8 or (@typeInfo(p.child) == .array and @typeInfo(p.child).array.child == u8),
        else => false,
    };
    const fmt = if (is_string) "{s}" else "{d}";
    return std.fmt.bufPrint(buf, fmt, .{value}) catch "<answer too long>";
}

test {
    inline for (days.all) |Day| _ = Day;
}
