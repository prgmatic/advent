//! Runs a day's solutions against its example or real input.
//!
//!   zig run --dep solution -Mroot=runner.zig -Msolution=day1.zig -- <test|run> day1
//!
//! The solution file must export solve1 and may export solve2:
//!   pub fn solve1(init: std.process.Init, input: []const u8) !T
//!   pub fn solve2(init: std.process.Init, input: []const u8) !T
//! where T is an integer, float, string ([]const u8) or anything else printable.
//! Part 2 is skipped until solve2 exists.
//!
//! test: reads input/examples/<name>.txt and checks each part against its
//!       expected result. The file is split into sections by header lines:
//!
//!         # Input
//!         <example input>
//!
//!         # Expected 1
//!         <expected result of solve1>
//!
//!         # Expected 2
//!         <expected result of solve2>   (optional)
//!
//! run:  reads input/<name>.txt and prints the result of each part.

const std = @import("std");
const solution = @import("solution");

const has_part2 = @hasDecl(solution, "solve2");

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();
    const args = try init.minimal.args.toSlice(gpa);
    if (args.len != 3) return usage();
    const mode = args[1];
    const name = args[2];

    if (std.mem.eql(u8, mode, "test")) {
        const path = try std.fmt.allocPrint(gpa, "input/examples/{s}.txt", .{name});
        const example = parseExample(try readFile(init, path)) catch |err| {
            std.debug.print("{s}: {s}\n", .{ path, switch (err) {
                error.MissingInput => "missing \"# Input\" section",
                error.UnknownSection => "unknown \"# ...\" section header (use # Input, # Expected 1, # Expected 2)",
            } });
            std.process.exit(1);
        };

        var ok = check(1, try format(gpa, try solution.solve1(init, example.input)), example.expected1);
        if (has_part2) {
            ok = check(2, try format(gpa, try solution.solve2(init, example.input)), example.expected2) and ok;
        }
        if (!ok) std.process.exit(1);
    } else if (std.mem.eql(u8, mode, "run")) {
        const path = try std.fmt.allocPrint(gpa, "input/{s}.txt", .{name});
        const input = try readFile(init, path);
        std.debug.print("Part 1: {s}\n", .{try format(gpa, try solution.solve1(init, input))});
        if (has_part2) {
            std.debug.print("Part 2: {s}\n", .{try format(gpa, try solution.solve2(init, input))});
        }
    } else return usage();
}

/// Prints the outcome of one part. A missing expected result is reported but
/// not counted as a failure, so the computed value can be copied in.
fn check(part: u8, result: []const u8, expected: ?[]const u8) bool {
    const want = expected orelse {
        std.debug.print("Part {d}: ????  {s}  (no \"# Expected {d}\" in example)\n", .{ part, result, part });
        return true;
    };
    if (std.mem.eql(u8, result, want)) {
        std.debug.print("Part {d}: PASS  {s}\n", .{ part, result });
        return true;
    }
    std.debug.print("Part {d}: FAIL  expected {s}, got {s}\n", .{ part, want, result });
    return false;
}

fn usage() void {
    std.debug.print("usage: runner <test|run> <dayN>\n", .{});
    std.process.exit(2);
}

fn readFile(init: std.process.Init, path: []const u8) ![]const u8 {
    return std.Io.Dir.cwd().readFileAlloc(init.io, path, init.arena.allocator(), .unlimited) catch |err| {
        std.debug.print("could not read {s}: {s}\n", .{ path, @errorName(err) });
        std.process.exit(1);
    };
}

const Example = struct {
    input: []const u8,
    expected1: ?[]const u8 = null,
    expected2: ?[]const u8 = null,
};

const Section = enum { none, input, expected1, expected2 };

/// Splits an example file on its "# Input", "# Expected 1" and "# Expected 2"
/// header lines. Header lines must match exactly, so puzzle input lines that
/// happen to start with '#' are left alone. The input keeps one trailing
/// newline so it looks like a real puzzle input; expected results are trimmed.
fn parseExample(contents: []const u8) error{ MissingInput, UnknownSection }!Example {
    var input: ?[]const u8 = null;
    var expected1: ?[]const u8 = null;
    var expected2: ?[]const u8 = null;

    var section: Section = .none;
    var start: usize = 0;
    var pos: usize = 0;
    while (pos <= contents.len) {
        const end = std.mem.indexOfScalarPos(u8, contents, pos, '\n') orelse contents.len;
        const line = std.mem.trimEnd(u8, contents[pos..end], " \t\r");
        const next: ?Section = if (std.mem.eql(u8, line, "# Input"))
            .input
        else if (std.mem.eql(u8, line, "# Expected 1"))
            .expected1
        else if (std.mem.eql(u8, line, "# Expected 2"))
            .expected2
        else if (std.mem.startsWith(u8, line, "# Expected"))
            return error.UnknownSection
        else
            null;

        if (next != null or end == contents.len) {
            const body_end = if (next != null) pos else contents.len;
            const body = contents[start..body_end];
            switch (section) {
                .none => {},
                .input => input = trimInput(body),
                .expected1 => expected1 = trimExpected(body),
                .expected2 => expected2 = trimExpected(body),
            }
            if (next) |s| {
                section = s;
                start = @min(end + 1, contents.len);
            }
        }
        pos = end + 1;
    }

    return .{
        .input = input orelse return error.MissingInput,
        .expected1 = expected1,
        .expected2 = expected2,
    };
}

fn trimInput(body: []const u8) []const u8 {
    const trimmed = std.mem.trimEnd(u8, body, " \t\r\n");
    // Keep the newline that ends the last line, if there was one.
    return if (trimmed.len < body.len) body[0 .. trimmed.len + 1] else trimmed;
}

fn trimExpected(body: []const u8) ?[]const u8 {
    const trimmed = std.mem.trim(u8, body, " \t\r\n");
    return if (trimmed.len == 0) null else trimmed;
}

fn format(gpa: std.mem.Allocator, value: anytype) ![]const u8 {
    const T = @TypeOf(value);
    return switch (@typeInfo(T)) {
        .int, .comptime_int, .float, .comptime_float => std.fmt.allocPrint(gpa, "{d}", .{value}),
        else => if (comptime isString(T))
            std.fmt.allocPrint(gpa, "{s}", .{value})
        else
            std.fmt.allocPrint(gpa, "{any}", .{value}),
    };
}

fn isString(comptime T: type) bool {
    return switch (@typeInfo(T)) {
        .pointer => |p| switch (p.size) {
            .slice => p.child == u8,
            .one => switch (@typeInfo(p.child)) {
                .array => |a| a.child == u8,
                else => false,
            },
            else => false,
        },
        else => false,
    };
}

test "parse example" {
    const ex = try parseExample("# Input\n#.#\n..#\n\n# Expected 1\n10\n\n# Expected 2\n 20 \n");
    try std.testing.expectEqualStrings("#.#\n..#\n", ex.input);
    try std.testing.expectEqualStrings("10", ex.expected1.?);
    try std.testing.expectEqualStrings("20", ex.expected2.?);

    const only1 = try parseExample("# Input\n1 2\n\n# Expected 1\n3");
    try std.testing.expectEqualStrings("1 2\n", only1.input);
    try std.testing.expectEqualStrings("3", only1.expected1.?);
    try std.testing.expect(only1.expected2 == null);

    const empty2 = try parseExample("# Input\n1\n# Expected 1\n3\n# Expected 2\n\n");
    try std.testing.expect(empty2.expected2 == null);

    try std.testing.expectError(error.MissingInput, parseExample("1 2\n\n# Expected 1\n3\n"));
    try std.testing.expectError(error.UnknownSection, parseExample("# Input\n1\n# Expected one\n3\n"));
}
