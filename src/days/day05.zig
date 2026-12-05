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

        fn run(self: Instruction, num: u32) u32 {
            return switch (self) {
                .append => |i| num * 10 + i,
                .mul => |i| num * i,
                .div => |i| num / i,
                .replace => |i| blk: {
                    var tmp = num;
                    var ans: u32 = 0;
                    var place: u32 = 1;
                    while (tmp > 0 or place == 1) {
                        const digit = tmp % 10;
                        if (digit == i.from) {
                            ans += place * i.to;
                        } else {
                            ans += place * digit;
                        }
                        place *= 10;
                        tmp /= 10;
                    }
                    break :blk ans;
                },
                .bksp => num / 10,
                .oct => blk: {
                    var tmp = num;
                    var ans: u32 = 0;
                    var place: u32 = 1;
                    while (tmp > 0) {
                        const digit = tmp & 0b111;
                        ans += place * digit;
                        place *= 10;
                        tmp >>= 3;
                    }
                    break :blk ans;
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
        var reachable: [limit + 1]u32 = undefined;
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
                        reachable[new_end] = num;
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
