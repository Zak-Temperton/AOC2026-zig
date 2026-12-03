const std = @import("std");
const Allocator = std.mem.Allocator;

// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

fn findWidth(input: []const u8) usize {
    for (input, 0..) |c, i| {
        if (c != '#' and c != '.') {
            std.debug.assert(i <= @bitSizeOf(Bits)); // rows and columns are stored as Bits bitsets
            return i;
        }
    }
    unreachable;
}

/// Row stride including the line ending (\n or \r\n).
fn findTrueWidth(width: usize, input: []const u8) usize {
    return if (input[width] == '\n') width + 1 else width + 2;
}

fn isCorner(input: []const u8, true_width: usize, x: usize, y: usize) bool {
    return input[x + y * true_width] == '#';
}

/// One bit per column/row; sized to the puzzle input (141 wide).
const Bits = u141;
const one: Bits = 1;

pub fn part1(_: Allocator, input: []const u8) !u32 {
    const width = findWidth(input);
    const true_width = findTrueWidth(width, input);

    var squares: u32 = 0;

    for (0..width) |y| {
        for (0..width) |x| {
            if (isCorner(input, true_width, x, y)) {
                for (1..width - @max(x, y)) |offset| {
                    if (isCorner(input, true_width, x + offset, y) and
                        isCorner(input, true_width, x, y + offset) and
                        isCorner(input, true_width, x + offset, y + offset))
                    {
                        squares += 1;
                    }
                }
            }
        }
    }
    return squares;
}

pub fn part2(arena: Allocator, input: []const u8) !u32 {
    const width = findWidth(input);
    const true_width = findTrueWidth(width, input);
    const horizontal = try arena.alloc(Bits, width);
    @memset(horizontal, 0);
    const vertical = try arena.alloc(Bits, width);
    @memset(vertical, 0);
    const horizontal_rev = try arena.alloc(Bits, width);
    @memset(horizontal_rev, 0);
    const vertical_rev = try arena.alloc(Bits, width);
    @memset(vertical_rev, 0);
    for (0..width) |y| {
        for (0..width) |x| {
            if (isCorner(input, true_width, x, y)) {
                horizontal[y] |= one << @intCast(x);
                vertical[x] |= one << @intCast(y);
                horizontal_rev[y] |= one << @intCast(width - 1 - x);
                vertical_rev[x] |= one << @intCast(width - 1 - y);
            }
        }
    }

    var squares: u32 = 0;
    for (0..width) |y| {
        for (0..width) |x| {
            const top = horizontal[y] >> @intCast(x);
            // bit 0 is dropped below, so the smallest useful side is top's lowest set bit above it
            if (top >> 1 == 0) continue;
            const first_side = @as(usize, @ctz(top >> 1)) + 1;
            const max_side = width - @max(x, y);
            if (first_side >= max_side) continue;
            for (first_side..max_side) |side| {
                const high = one << @intCast(side);
                const mask = high | (high - 1); // bits 0..side, without shifting past the top bit
                const bottom = horizontal_rev[y + side] >> @intCast(width - 1 - x - side);
                const left = vertical_rev[x] >> @intCast(width - 1 - y - side);
                const right = vertical[x + side] >> @intCast(y);
                // Every square (rotated or not) has its corners on the 4 edges of exactly one
                // grid-aligned box; bit k picks the square offset k along each edge. k = 0 and
                // k = side are the same square, so drop bit 0 to count it once.
                squares += @popCount((top & bottom & left & right & mask) >> 1);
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
