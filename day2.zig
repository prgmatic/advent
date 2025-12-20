const std = @import("std");

var strBuffer: [64]u8 = undefined;
const allocator = std.heap.page_allocator;

pub fn main() !void {
    const total = try getTotal("input/day2.txt");
    std.debug.print("total: {d}", .{total});
}

fn getTotal(path: []const u8) !u64 {
    var result: u64 = 0;

    var file = try std.fs.cwd().openFile(path, .{});
    defer file.close();

    var reader = file.reader(&strBuffer);

    while (try reader.interface.takeDelimiter(',')) |_line| {
        const line = std.mem.trim(u8, _line, " \t\r\n");
        var it = std.mem.splitScalar(u8, line, '-');
        const leftStr = it.next();
        const rightStr = it.next();

        if (leftStr == null or rightStr == null)
            return error.InvalidFormat;

        const left: u64 = try std.fmt.parseInt(u64, leftStr.?, 10);
        const right: u64 = try std.fmt.parseInt(u64, rightStr.?, 10);

        if (left >= right)
            return error.InvalidFormat;

        result += try getSummedRepeatsInRange(left, right);
    }
    return result;
}

fn hasRepeat(num: u64) !bool {
    const str = try std.fmt.bufPrint(&strBuffer, "{d}", .{num});

    if (str.len % 2 != 0)
        return false;

    const left = str[0 .. str.len / 2];
    const right = str[str.len / 2 ..];

    return std.mem.eql(u8, left, right);
}

fn getRepeatsInRange(low: u64, high: u64, results: *std.ArrayList(u64)) !void {
    for (low..high + 1) |_i| {
        const i = @as(u64, @intCast(_i));
        if (try hasRepeat(i))
            try results.append(allocator, i);
    }
}

fn getSummedRepeatsInRange(low: u64, high: u64) !u64 {
    var result: u64 = 0;
    for (low..high + 1) |_i| {
        const i = @as(u64, @intCast(_i));
        if (try hasRepeat(i)) {
            result += i;
        }
    }
    return result;
}

fn addRepeats(repeats: []const u64) u64 {
    var result = 0;
    for (repeats) |num| {
        result += num;
    }
    return result;
}

test "test example input" {
    const total = try getTotal("input/day2-example.txt");
    try std.testing.expectEqual(1227775554, total);
}

test "repeat number" {
    try std.testing.expectEqual(true, hasRepeat(22));
    try std.testing.expectEqual(false, hasRepeat(222));
    try std.testing.expectEqual(true, hasRepeat(2222));
    try std.testing.expectEqual(true, hasRepeat(123123));
}

test "find repeats in range" {
    try testFindRepeatsInRange(11, 22, &[_]u64{ 11, 22 });
    try testFindRepeatsInRange(95, 115, &[_]u64{99});
    try testFindRepeatsInRange(998, 1012, &[_]u64{1010});
    try testFindRepeatsInRange(2121212118, 2121212124, &[_]u64{});
}

fn testFindRepeatsInRange(
    low: u64,
    high: u64,
    expected: []const u64,
) !void {
    var array: std.ArrayList(u64) = .empty;
    defer array.deinit(allocator);
    try getRepeatsInRange(low, high, &array);
    try std.testing.expect(std.mem.eql(u64, array.items, expected));
}
