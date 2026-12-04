const std = @import("std");
const Allocator = std.mem.Allocator;

// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

const Parser = struct {
    input: []const u8,
    index: usize = 0,

    ///returns slice with lifetime of input
    fn nextLine(self: *Parser) ?[]const u8 {
        const start = self.index;
        if (start == self.input.len) return null;
        var end = start;
        while (end < self.input.len) : (end += 1) {
            switch (self.input[end]) {
                '\n' => {
                    self.index = end + 1;
                    return self.input[start..end];
                },
                '\r' => {
                    self.index = end + 2;
                    return self.input[start..end];
                },
                else => {},
            }
        }
        self.index = end;
        return self.input[start..end];
    }
};

pub fn part1(arena: Allocator, input: []const u8) !u32 {
    var parser: Parser = .{ .input = input };
    var sum: u32 = 0;
    var key: std.ArrayList(u8) = .empty;
    lines: while (parser.nextLine()) |line| {
        const len = line.len;
        find: for (1..len) |cost| {
            key.clearRetainingCapacity();
            try key.appendSlice(arena, line[0..cost]);
            for (cost..len) |a| {
                const i = a % cost;
                const c = line[a];
                const k = &key.items[i];
                if (c != '?' and k.* != '?' and c != k.*) {
                    continue :find;
                } else if (k.* == '?') {
                    k.* = c;
                }
            }
            sum += @intCast(cost);
            continue :lines;
        }

        sum += @intCast(len);
    }
    return sum;
}

pub fn part2(arena: Allocator, input: []const u8) !u32 {
    var line = try arena.alloc(u8, input.len);
    var len: usize = 0;
    {
        for (input) |c| {
            if (c != '\r' and c != '\n') {
                line[len] = c;
                len += 1;
            }
        }
    }
    var sum: u32 = 0;
    var key: std.ArrayList(u8) = .empty;
    find: for (1..len) |cost| {
        key.clearRetainingCapacity();
        try key.appendSlice(arena, line[0..cost]);
        for (cost..len) |a| {
            const i = a % cost;
            const c = line[a];
            const k = &key.items[i];
            if (c != '?' and k.* != '?' and c != k.*) {
                continue :find;
            } else if (k.* == '?') {
                k.* = c;
            }
        }
        sum += @intCast(cost);
        break;
    }
    return sum;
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
