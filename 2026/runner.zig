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
//!       expected results. The file is split into sections by header lines.
//!       Each "# Input" starts a new test case; the "# Expected N" sections
//!       after it belong to that case and may be left out (e.g. when a puzzle
//!       gives different examples for part 2):
//!
//!         # Input
//!         <example input>
//!
//!         # Expected 1
//!         <expected result of solve1>
//!
//!         # Expected 2
//!         <expected result of solve2>
//!
//!         # Input
//!         <another example input>
//!
//!         # Expected 1
//!         <expected result of solve1>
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
        const cases = parseExample(gpa, try readFile(init, path)) catch |err| {
            std.debug.print("{s}: {s}\n", .{ path, switch (err) {
                error.MissingInput => "no \"# Input\" section",
                error.ExpectedBeforeInput => "\"# Expected\" section before the first \"# Input\"",
                error.DuplicateSection => "a case has the same \"# Expected N\" section twice",
                error.UnknownSection => "unknown \"# Expected\" header (use # Expected 1 or # Expected 2)",
                error.OutOfMemory => "out of memory",
            } });
            std.process.exit(1);
        };

        var ok = true;
        var checked1 = false;
        var checked2 = false;
        for (cases, 1..) |case, n| {
            const label: ?usize = if (cases.len > 1) n else null;
            if (case.expected1) |want| {
                ok = check(1, label, try format(gpa, try solution.solve1(init, case.input)), want) and ok;
                checked1 = true;
            }
            if (has_part2) if (case.expected2) |want| {
                ok = check(2, label, try format(gpa, try solution.solve2(init, case.input)), want) and ok;
                checked2 = true;
            };
        }
        // With no expected result for a part, show what the first case gives
        // so it can be copied in.
        if (!checked1) {
            try unchecked(1, try format(gpa, try solution.solve1(init, cases[0].input)));
        }
        if (has_part2 and !checked2) {
            try unchecked(2, try format(gpa, try solution.solve2(init, cases[0].input)));
        }
        if (!ok) std.process.exit(1);
    } else if (std.mem.eql(u8, mode, "run")) {
        const path = try std.fmt.allocPrint(gpa, "input/{s}.txt", .{name});
        const input = trimInput(try readFile(init, path));
        std.debug.print("Part 1: {s}\n", .{try format(gpa, try solution.solve1(init, input))});
        if (has_part2) {
            std.debug.print("Part 2: {s}\n", .{try format(gpa, try solution.solve2(init, input))});
        }
    } else return usage();
}

/// Prints the outcome of one part for one case. `case` is null when the
/// example file has a single case.
fn check(part: u8, case: ?usize, result: []const u8, want: []const u8) bool {
    var buf: [32]u8 = undefined;
    const name = if (case) |c|
        std.fmt.bufPrint(&buf, "Part {d}, case {d}", .{ part, c }) catch unreachable
    else
        std.fmt.bufPrint(&buf, "Part {d}", .{part}) catch unreachable;

    if (std.mem.eql(u8, result, want)) {
        std.debug.print("{s}: PASS  {s}\n", .{ name, result });
        return true;
    }
    std.debug.print("{s}: FAIL  expected {s}, got {s}\n", .{ name, want, result });
    return false;
}

/// A part with no expected result anywhere in the example file is reported
/// but not counted as a failure.
fn unchecked(part: u8, result: []const u8) !void {
    std.debug.print("Part {d}: ????  {s}  (no \"# Expected {d}\" in example)\n", .{ part, result, part });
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

const Case = struct {
    input: []const u8,
    expected1: ?[]const u8 = null,
    expected2: ?[]const u8 = null,
};

const Section = enum { none, input, expected1, expected2 };

const ParseError = error{ MissingInput, ExpectedBeforeInput, DuplicateSection, UnknownSection, OutOfMemory };

/// Splits an example file into test cases on its "# Input", "# Expected 1"
/// and "# Expected 2" header lines. Header lines must match exactly, so
/// puzzle input lines that happen to start with '#' are left alone. Inputs
/// lose their trailing newlines and expected results are trimmed.
fn parseExample(gpa: std.mem.Allocator, contents: []const u8) ParseError![]Case {
    var cases: std.ArrayList(Case) = .empty;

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
            // Close the section that ends here.
            const body = contents[start..if (next != null) pos else contents.len];
            switch (section) {
                .none => {},
                .input => cases.items[cases.items.len - 1].input = trimInput(body),
                .expected1, .expected2 => {
                    const case = &cases.items[cases.items.len - 1];
                    const slot = if (section == .expected1) &case.expected1 else &case.expected2;
                    if (slot.* != null) return error.DuplicateSection;
                    slot.* = trimExpected(body);
                },
            }
            if (next) |s| {
                if (s == .input) {
                    try cases.append(gpa, .{ .input = "" });
                } else if (cases.items.len == 0) {
                    return error.ExpectedBeforeInput;
                }
                section = s;
                start = @min(end + 1, contents.len);
            }
        }
        pos = end + 1;
    }

    if (cases.items.len == 0) return error.MissingInput;
    return cases.toOwnedSlice(gpa);
}

/// Inputs (example and real) are passed to solutions without trailing
/// newlines, so the last line is not followed by an empty one.
fn trimInput(input: []const u8) []const u8 {
    return std.mem.trimEnd(u8, input, "\r\n");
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
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const one = try parseExample(a, "# Input\n#.#\n..#\n\n# Expected 1\n10\n\n# Expected 2\n 20 \n");
    try std.testing.expectEqual(1, one.len);
    try std.testing.expectEqualStrings("#.#\n..#", one[0].input);
    try std.testing.expectEqualStrings("10", one[0].expected1.?);
    try std.testing.expectEqualStrings("20", one[0].expected2.?);

    const many = try parseExample(a,
        \\# Input
        \\abc
        \\# Expected 1
        \\1
        \\
        \\# Input
        \\def
        \\
        \\# Expected 2
        \\2
        \\
        \\# Input
        \\ghi
    );
    try std.testing.expectEqual(3, many.len);
    try std.testing.expectEqualStrings("abc", many[0].input);
    try std.testing.expectEqualStrings("1", many[0].expected1.?);
    try std.testing.expect(many[0].expected2 == null);
    try std.testing.expectEqualStrings("def", many[1].input);
    try std.testing.expect(many[1].expected1 == null);
    try std.testing.expectEqualStrings("2", many[1].expected2.?);
    try std.testing.expectEqualStrings("ghi", many[2].input);

    const empty2 = try parseExample(a, "# Input\n1\n# Expected 1\n3\n# Expected 2\n\n");
    try std.testing.expect(empty2[0].expected2 == null);

    try std.testing.expectError(error.MissingInput, parseExample(a, "1 2\n"));
    try std.testing.expectError(error.ExpectedBeforeInput, parseExample(a, "1 2\n\n# Expected 1\n3\n"));
    try std.testing.expectError(error.DuplicateSection, parseExample(a, "# Input\n1\n# Expected 1\n3\n# Expected 1\n4\n"));
    try std.testing.expectError(error.UnknownSection, parseExample(a, "# Input\n1\n# Expected one\n3\n"));
}
