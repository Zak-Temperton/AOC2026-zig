const std = @import("std");
const Allocator = std.mem.Allocator;
const compare = std.math.compare;

const max_index = 1000;

fn readInt(index: *usize, input: []const u8) u32 {
    var num: u32 = 0;
    while (index.* < input.len) : (index.* += 1) {
        const char = input[index.*];
        switch (char) {
            '0'...'9' => {
                num *= 10;
                num += char - '0';
            },
            else => return num,
        }
    }
    return num;
}

fn nextLine(index: *usize, input: []const u8) void {
    while (index.* < input.len) : (index.* += 1) {
        const char = input[index.*];
        if (char == '\n') {
            index.* += 1;
            return;
        }
    }
}

fn parseLine(index: *usize, input: []const u8) ?u32 {
    if (index.* >= input.len) return null;
    defer nextLine(index, input);
    return readInt(index, input);
}

fn countAll(input: []const u8) [max_index]u32 {
    var counts: [max_index]u32 = @splat(0);
    var i: usize = 0;
    while (parseLine(&i, input)) |num| {
        //check our assumptions
        std.debug.assert(num != 0 and num < max_index);
        counts[num] += 1;
    }
    return counts;
}

const Top = enum {
    max,
    min,
};

fn topThreeProduct(comptime top: Top, input: []const u8) u32 {
    const op: std.math.CompareOperator = comptime switch (top) {
        .max => .gt,
        .min => .lt,
    };
    const counts = countAll(input);
    //assume index 0 is never seen
    var top_three: [3]u32 = @splat(0);
    for (counts[1..], 1..) |count, key| {
        if (count == 0) continue;
        if (counts[top_three[0]] == 0 or compare(count, op, counts[top_three[0]])) {
            top_three[2] = top_three[1];
            top_three[1] = top_three[0];
            top_three[0] = @intCast(key);
        } else if (counts[top_three[1]] == 0 or compare(count, op, counts[top_three[1]])) {
            top_three[2] = top_three[1];
            top_three[1] = @intCast(key);
        } else if (counts[top_three[2]] == 0 or compare(count, op, counts[top_three[2]])) {
            top_three[2] = @intCast(key);
        }
    }

    return top_three[0] * top_three[1] * top_three[2];
}

// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

pub fn part1(_: Allocator, input: []const u8) !u32 {
    return topThreeProduct(.max, input);
}

pub fn part2(_: Allocator, input: []const u8) !u32 {
    return topThreeProduct(.min, input);
}

const example =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "day 01 part 1" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(186276, try part1(arena.allocator(), example));
}

test "day 01 part 2" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(193050, try part2(arena.allocator(), example));
}
