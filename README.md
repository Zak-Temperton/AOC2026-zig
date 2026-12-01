# Advent of Code 2026 — Zig 0.17

```sh
zig build run -- 3                     # run day 3 with input/day03.txt
zig build run -- 3 input/day03-ex.txt  # run day 3 on another input file
zig build run                          # run every day that has an input
zig build run --release=fast -- 3      # optimized build (use this for real timings)
zig build test                         # example tests for all days
zig build bench -- 3                   # benchmark day 3 (always ReleaseFast)
zig build bench                        # benchmark every day that has an input
```

- `bench` runs each part once to warm up, then repeatedly for ~1 s (10–100,000 runs)
  and reports min / median / mean. The arena is reset between runs outside the timer.

- Solutions live in `src/days/dayNN.zig` as `part1` / `part2`, each taking
  `(gpa: Allocator, input: []const u8)` and returning an integer or `[]const u8`.
- Each part gets its own arena (freed after the part), so you don't need to free anything.
- Each part is timed on its own. Reading the input file isn't counted.
- Put puzzle inputs in `input/dayNN.txt` (git-ignored).
- Parts that still return `error.NotImplemented` print `-`.
