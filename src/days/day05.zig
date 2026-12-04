const std = @import("std");
const Allocator = std.mem.Allocator;

// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

pub fn part1(arena: Allocator, input: []const u8) !u64 {
    _ = arena;
    _ = input;
    return error.NotImplemented;
}

pub fn part2(arena: Allocator, input: []const u8) !u64 {
    _ = arena;
    _ = input;
    return error.NotImplemented;
}

const example =
    \\
;

test "day 05 part 1" {
    if (true) return error.SkipZigTest; // remove once implemented
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(0, try part1(arena.allocator(), example));
}

test "day 05 part 2" {
    if (true) return error.SkipZigTest; // remove once implemented
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(0, try part2(arena.allocator(), example));
}
