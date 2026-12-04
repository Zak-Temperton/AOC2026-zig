const std = @import("std");
const Allocator = std.mem.Allocator;

// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

const Parser = struct {
    iter: std.mem.TokenIterator(u8, .scalar),

    fn init(input: []const u8) Parser {
        return .{
            .iter = std.mem.tokenizeScalar(u8, input, '\n'),
        };
    }
    ///returns slice with lifetime of input
    fn nextLine(self: *Parser) ?[]const u8 {
        const raw_line = self.iter.next() orelse return null;
        return std.mem.trimEnd(u8, raw_line, "\r");
    }
};

/// Input holds only colour letters and '?' wildcards.
fn isClean(char: u8) bool {
    return switch (char) {
        'r', 'g', 'b', 'o', 'y', 'v', '?' => true,
        else => false,
    };
}

/// Shortest period of `colours`, treating '?' as a wildcard; `colours.len` if none is shorter.
/// `pattern` is scratch space and must be at least `colours.len` long.
fn minPeriod(pattern: []u8, colours: []const u8) usize {
    if (std.debug.runtime_safety) std.debug.assert(colours.len > 0);
    find: for (1..colours.len) |period| {
        @memcpy(pattern[0..period], colours[0..period]);
        var slot: usize = 0;
        for (colours[period..]) |colour| {
            const known = &pattern[slot];
            if (colour != '?' and known.* != '?' and colour != known.*) {
                continue :find;
            } else if (known.* == '?') {
                known.* = colour;
            }
            slot += 1;
            if (slot == period) slot = 0;
        }
        return period;
    }
    return colours.len;
}

pub fn part1(arena: Allocator, input: []const u8) !u32 {
    var parser: Parser = .init(input);
    var total: u32 = 0;
    const pattern = try arena.alloc(u8, input.len);
    while (parser.nextLine()) |line| {
        if (std.debug.runtime_safety) {
            for (line) |char| std.debug.assert(isClean(char));
        }
        total += @intCast(minPeriod(pattern, line));
    }
    return total;
}

pub fn part2(arena: Allocator, input: []const u8) !u32 {
    const joined = try arena.alloc(u8, input.len);
    var joined_len: usize = 0;

    for (input) |char| {
        if (char != '\r' and char != '\n') {
            if (std.debug.runtime_safety) std.debug.assert(isClean(char));
            joined[joined_len] = char;
            joined_len += 1;
        }
    }

    const pattern = try arena.alloc(u8, joined_len);
    return @intCast(minPeriod(pattern, joined[0..joined_len]));
}

const example1 =
    \\rgbrgbrgbr
    \\?rv
    \\o??v???y
    \\??bg?v??
    \\??b?????
    \\???
;

const example2 =
    \\rro??
    \\?g
    \\?g???
    \\??r?????
    \\??g?
    \\??
    \\yy?v?o
    \\???v
    \\b?g??
    \\?y??v?or
    \\????r?o
    \\??
    \\?????
    \\?r??v?r
;

test "day 04 part 1" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(16, try part1(arena.allocator(), example1));
}

test "day 04 part 2" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(16, try part2(arena.allocator(), example2));
}
