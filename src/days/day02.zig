const std = @import("std");
const Allocator = std.mem.Allocator;

// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

// Inputs will only contain the characters "roygbv"
const roygbv = "roygbv";
const len: u32 = @intCast(roygbv.len);
const indexes: [26]u8 = blk: {
    var array: [26]u8 = @splat(0xFF);
    for (roygbv, 0..) |c, i| {
        array[c - 'a'] = i;
    }
    break :blk array;
};
const distances: [len][len]u8 = blk: {
    var array: [len][len]u8 = undefined;
    for (0..len) |from| {
        for (0..len) |to| {
            array[from][to] = if (to > from) to - from else to + len - from;
        }
    }
    break :blk array;
};

pub fn part1(_: Allocator, input: []const u8) !u32 {
    var cur: u32 = 0;
    var distance: u32 = 0;

    for (input) |instruction| {
        const index = indexes[instruction - 'a'];
        distance += distances[cur][index];
        cur = index;
    }

    return distance;
}

pub fn part2(_: Allocator, input: []const u8) !u32 {
    var counts: [len]u32 = @splat(0);
    for (input) |instruction| {
        const index = indexes[instruction - 'a'];
        counts[index] += 1;
    }
    // max step is step to itself or the character before
    var cur: u32 = 0;
    var distance: u32 = counts[0] * len;
    var index: u32 = len - 1;
    while (index > 0) : (index -= 1) {
        if (counts[index] > 0) {
            distance += distances[cur][index];
            distance += (counts[index] - 1) * len;
            cur = index;
        }
    }
    return distance;
}

test "day 02 part 1" {
    const example_1a = "roygbv";
    const example_1b = "vbgyor";
    const example_1c = "vvvvvv";
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(11, try part1(arena.allocator(), example_1a));
    try std.testing.expectEqual(30, try part1(arena.allocator(), example_1b));
    try std.testing.expectEqual(35, try part1(arena.allocator(), example_1c));
}

test "day 02 part 2" {
    const example_2a = "vrvbvg";
    const example_2b = "groovyyoyo";
    const example_2c = "roygbvroygbvroygbv";
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(33, try part2(arena.allocator(), example_2a));
    try std.testing.expectEqual(55, try part2(arena.allocator(), example_2b));
    try std.testing.expectEqual(103, try part2(arena.allocator(), example_2c));
}
