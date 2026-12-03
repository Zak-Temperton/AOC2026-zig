const std = @import("std");
const Allocator = std.mem.Allocator;

fn findWidth(input: []const u8) usize {
    for (input, 0..) |c, i| {
        if (c != '#' and c != '.') return i;
    }
    unreachable;
}

//is it \r\n or \n
fn findTrueWidth(width: usize, input: []const u8) usize {
    return if (input[width] == '\n') width + 1 else width + 2;
}

inline fn isCorner(input: []const u8, true_width: usize, x: usize, y: usize) bool {
    return input[x + y * true_width] == '#';
}

fn reverseBits(bits: u256, width: usize) u256 {
    return @bitReverse(bits) >> @intCast(255 - width);
}

const one: u256 = 1;
const two: u256 = 2;
// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

pub fn part1(gpa: Allocator, input: []const u8) !u32 {
    const width = findWidth(input);
    const true_width = findTrueWidth(width, input);
    const horizontal = try gpa.alloc(u256, width);
    @memset(horizontal, 0);
    const vertical = try gpa.alloc(u256, width);
    @memset(vertical, 0);
    for (0..width) |y| {
        for (0..width) |x| {
            if (isCorner(input, true_width, x, y)) {
                horizontal[y] |= one << @intCast(x);
                vertical[x] |= one << @intCast(y);
            }
        }
    }

    var squares: u32 = 0;
    for (0..width) |y| {
        for (0..width) |x| {
            for (1..width - @max(x, y)) |side| {
                const mask: u256 = (one << @intCast(side)) + 1;
                const top = (horizontal[y] >> @intCast(x)) & mask;
                const bottom = reverseBits((horizontal[y + side] >> @intCast(x)) & mask, side);
                const right = reverseBits((vertical[x] >> @intCast(y)) & mask, side);
                const left = (vertical[x + side] >> @intCast(y)) & mask;

                squares += @popCount((top & bottom & left & right) >> 1);
            }
        }
    }
    return squares;
}

pub fn part2(gpa: Allocator, input: []const u8) !u64 {
    const width = findWidth(input);
    const true_width = findTrueWidth(width, input);
    const horizontal = try gpa.alloc(u256, width);
    @memset(horizontal, 0);
    const vertical = try gpa.alloc(u256, width);
    @memset(vertical, 0);
    for (0..width) |y| {
        for (0..width) |x| {
            if (isCorner(input, true_width, x, y)) {
                horizontal[y] |= one << @intCast(x);
                vertical[x] |= one << @intCast(y);
            }
        }
    }

    var squares: u32 = 0;
    for (0..width) |y| {
        for (0..width) |x| {
            for (1..width - @max(x, y)) |side| {
                const mask: u256 = (two << @intCast(side)) - 1;
                const top = (horizontal[y] >> @intCast(x)) & mask;
                const bottom = reverseBits((horizontal[y + side] >> @intCast(x)) & mask, side);
                const right = reverseBits((vertical[x] >> @intCast(y)) & mask, side);
                const left = (vertical[x + side] >> @intCast(y)) & mask;

                squares += @popCount((top & bottom & left & right) >> 1);
            }
        }
    }
    return squares;
}

const Example = struct { expected: u64, input: []const u8 };

const examples_1 = [_]Example{
    .{ .expected = 1, .input =
    \\#...#
    \\.....
    \\.....
    \\.....
    \\#...#
    },
    .{ .expected = 1, .input =
    \\.#..#
    \\.....
    \\.....
    \\.#..#
    \\.....
    },
    .{ .expected = 1, .input =
    \\.....
    \\.....
    \\.##..
    \\.##..
    \\.....
    },
    .{ .expected = 1, .input =
    \\#.###
    \\.##.#
    \\##.##
    \\.#.#.
    \\.##.#
    },
    .{ .expected = 2, .input =
    \\#..#
    \\.##.
    \\.##.
    \\#..#
    },
    .{ .expected = 2, .input =
    \\#...#
    \\.....
    \\..#.#
    \\.....
    \\#.#.#
    },
    .{ .expected = 2, .input =
    \\#...#..
    \\.......
    \\..#...#
    \\.......
    \\#...#..
    \\.......
    \\..#...#
    },
    .{ .expected = 2, .input =
    \\.##..
    \\.##.#
    \\.....
    \\#.##.
    \\..##.
    },
    .{ .expected = 5, .input =
    \\#.#.#
    \\.....
    \\#.#.#
    \\.....
    \\#.#.#
    },
    .{ .expected = 30, .input =
    \\#####
    \\#####
    \\#####
    \\#####
    \\#####
    },
};

const examples_2 = [_]Example{
    .{ .expected = 1, .input =
    \\#...#
    \\.....
    \\.....
    \\.....
    \\#...#
    },
    .{ .expected = 1, .input =
    \\.#...
    \\....#
    \\.....
    \\#....
    \\...#.
    },
    .{ .expected = 1, .input =
    \\..#..
    \\.....
    \\#...#
    \\.....
    \\..#..
    },
    .{ .expected = 1, .input =
    \\....#..
    \\.......
    \\#......
    \\.......
    \\......#
    \\.......
    \\..#....
    },
    .{ .expected = 6, .input =
    \\#..#..#
    \\.......
    \\.......
    \\#..#..#
    \\.......
    \\.......
    \\#..#..#
    },
    .{ .expected = 6, .input =
    \\..#....
    \\....#..
    \\.#....#
    \\...#...
    \\#....#.
    \\..#....
    \\....#..
    },
    .{ .expected = 5, .input =
    \\#.###
    \\.##.#
    \\##.##
    \\.#.#.
    \\.##.#
    },
    .{ .expected = 196, .input =
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    },
};

test "day 03 part 1" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    for (examples_1) |ex| {
        try std.testing.expectEqual(ex.expected, try part1(arena.allocator(), ex.input));
    }
}

test "day 03 part 2" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    for (examples_2, 0..) |ex, i| {
        std.testing.expectEqual(ex.expected, try part2(arena.allocator(), ex.input)) catch |err| {
            std.debug.print("failed on examle: {d}\n", .{i});

            return err;
        };
    }
}
