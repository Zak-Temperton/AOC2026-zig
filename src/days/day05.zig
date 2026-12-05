const std = @import("std");
const Allocator = std.mem.Allocator;

const Buttons = struct {
    const Instruction = union(enum) {
        append: u8,
        mul: u8,
        div: u8,
        replace: struct { from: u8, to: u8 },
        bksp,
        oct,

        /// oct_pairs[i] is the 6-bit value i written as two octal digits in decimal (e.g. 0o17 -> 17).
        const oct_pairs: [64]u32 = blk: {
            var table: [64]u32 = undefined;
            for (&table, 0..) |*entry, i| entry.* = (i >> 3) * 10 + (i & 7);
            break :blk table;
        };

        /// num must be <= 9999 (4 decimal digits, 14 bits).
        fn run(self: Instruction, num: u32) u32 {
            return switch (self) {
                .append => |i| num * 10 + i,
                .mul => |i| num * i,
                .div => |i| num / i,
                .replace => |i| blk: {
                    // 4 digits; leading zeros (tmp == 0 past the first digit) aren't replaced
                    var tmp = num;
                    var ans: u32 = 0;
                    inline for (.{ 1, 10, 100, 1000 }) |place| {
                        const digit = tmp % 10;
                        const is_digit = place == 1 or tmp > 0;
                        ans += place * (if (is_digit and digit == i.from) i.to else digit);
                        tmp /= 10;
                    }
                    break :blk ans;
                },
                .bksp => num / 10,
                .oct => blk: {
                    // 14 bits fit in three 6-bit chunks of two octal digits each
                    const t = oct_pairs;
                    break :blk t[num & 63] + 100 * t[(num >> 6) & 63] + 10000 * t[(num >> 12) & 63];
                },
            };
        }
    };

    buttons: []Instruction,

    fn init(arena: Allocator, input: []const u8) !Buttons {
        var tokens = std.mem.tokenizeAny(u8, input, " []");
        var buttons: std.ArrayList(Instruction) = .empty;
        while (tokens.next()) |token| {
            switch (token[0]) {
                // append or replace
                '0'...'9' => {
                    if (token.len == 1) {
                        try buttons.append(arena, .{ .append = token[0] - '0' });
                    } else {
                        try buttons.append(arena, .{ .replace = .{
                            .from = token[0] - '0',
                            .to = token[token.len - 1] - '0',
                        } });
                    }
                },
                '*' => try buttons.append(arena, .{ .mul = token[1] - '0' }),
                '/' => try buttons.append(arena, .{ .div = token[1] - '0' }),
                'b' => try buttons.append(arena, .bksp),
                'o' => try buttons.append(arena, .oct),
                // assume clean input
                else => unreachable,
            }
        }
        return .{ .buttons = buttons.items };
    }

    /// Sum of every distinct value <= limit reachable from 0,
    /// pressing at most max_presses buttons (null = until nothing new appears).
    fn sumReachable(
        self: *const Buttons,
        comptime max_presses: ?usize,
        comptime limit: u32,
    ) u32 {
        comptime std.debug.assert(limit <= 9999);
        var reachable: [limit + 1]u16 = undefined;
        var seen: [limit + 1]bool = @splat(false);
        reachable[0] = 0;
        seen[0] = true;

        var start: usize = 0; // first value added in the last round
        var end: usize = 1; // one past the last value found so far
        var presses: usize = 0;
        while (start < end) : (presses += 1) {
            if (max_presses) |max| if (presses == max) break;
            var new_end = end;
            for (reachable[start..end]) |val| {
                for (self.buttons) |instr| {
                    const num = instr.run(val);
                    if (num <= limit and !seen[num]) {
                        reachable[new_end] = @intCast(num);
                        seen[num] = true;
                        new_end += 1;
                    }
                }
            }
            start = end;
            end = new_end;
        }

        var sum: u32 = 0;
        for (reachable[0..end]) |val| sum += val;
        return sum;
    }
};

// Solutions get an arena allocator (freed after each part), so no need to free.
// Return any integer type, or []const u8 for string answers.

pub fn part1(arena: Allocator, input: []const u8) !u64 {
    const buttons: Buttons = try .init(arena, input);
    // 3 presses from 0 make at most 3 digits, so the 999 limit drops nothing.
    return buttons.sumReachable(3, 999);
}

pub fn part2(arena: Allocator, input: []const u8) !u64 {
    const buttons: Buttons = try .init(arena, input);
    return buttons.sumReachable(null, 9999);
}

const example =
    \\[9] [*9] [/2] [1->9] [oct] [bksp]
;

test "day 05 part 1" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(4268, try part1(arena.allocator(), example));
}

test "day 05 part 2" {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    try std.testing.expectEqual(35332647, try part2(arena.allocator(), example));
}
