const std = @import("std");

var strBuffer: [256]u8 = undefined;

pub fn main() !void {
    const total = try getTotal("input/day3.txt");
    std.debug.print("total {d}", .{total});
}

fn getTotal(path: []const u8) !u32 {
    var result: u32 = 0;

    var file = try std.fs.cwd().openFile(path, .{});
    defer file.close();
    var reader = file.reader(&strBuffer);

    while (try reader.interface.takeDelimiter('\n')) |line| {
        result += try getMaxJoltage(line);
    }

    return result;
}

fn getMaxJoltage(bank: []const u8) !u32 {
    var left = try getDigit(bank, 0);
    var right = try getDigit(bank, bank.len - 1);
    var leftIndex: usize = 1;

    for (1..bank.len - 1) |i| {
        const valueAtDigit = try getDigit(bank, i);
        if (valueAtDigit > left) {
            left = valueAtDigit;
            leftIndex = i + 1;
        }
    }

    for (leftIndex..bank.len) |i| {
        const valueAtDigit = try getDigit(bank, i);
        if (valueAtDigit > right) {
            right = valueAtDigit;
        }
    }

    return left * 10 + right;
}

fn getDigit(str: []const u8, index: usize) !u32 {
    const c = str[index];
    if (c < '0' or c > '9')
        return error.InvalidFormat;
    return @as(u32, c - '0');
}

test "test example" {
    const total = try getTotal("input/day3-example.txt");
    try std.testing.expectEqual(357, total);
}

test "get joltage" {
    try std.testing.expectEqual(34, getMaxJoltage("34"));
    try std.testing.expectEqual(84, getMaxJoltage("384"));
    try std.testing.expectEqual(86, getMaxJoltage("38164"));
}

test "get digit" {
    try std.testing.expectEqual(8, getDigit("67890", 2));
    try std.testing.expectError(error.InvalidFormat, getDigit("====", 2));
}
