# Advent of Code 2026 — Zig 0.17

| Day | Puzzle | Solution |
|----:|--------|----------|
| 1 | [Dusty Shed](https://adventofcode.com/2026/day/1) | [day01.zig](src/days/day01.zig) |
| 2 | [Fulminating Farmland](https://adventofcode.com/2026/day/2) | [day02.zig](src/days/day02.zig) |
| 3 | [Foggy Forest](https://adventofcode.com/2026/day/3) | [day03.zig](src/days/day03.zig) |
| 4 | [Perilous Pier](https://adventofcode.com/2026/day/4) | [day04.zig](src/days/day04.zig) |
| 5 | [Rhythmic Factory](https://adventofcode.com/2026/day/5) | [day05.zig](src/days/day05.zig) |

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
  `(arena: Allocator, input: []const u8)` and returning an integer or `[]const u8`.
- Each part gets its own arena (freed after the part), so nothing needs to be freed.
- Each part is timed on its own. Reading the input file isn't counted.
- Parts that still return `error.NotImplemented` print `-`.

## How I use Claude

I write the solutions myself. I use [Claude Code](https://claude.com/claude-code) as a reviewer and tutor, not to solve the puzzles:

- **Grading:** once a day works, I ask Claude to grade it out of 5 on correctness, performance, idiomatic Zig 0.17 and clarity. It runs the tests and timings, then gives a few concrete suggestions with line references, without spoiling better approaches unless I ask. I fix things and ask it to grade again.
- **Performance questions:** when I ask why something is fast or slow (e.g. modulo vs. a branch vs. a lookup table), it writes small benchmarks to check its explanation instead of guessing.
- **Chores:** small refactors I ask for, commits, pushes and README updates.
