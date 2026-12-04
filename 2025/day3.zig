const std = @import("std");

var strBuffer: [256]u8 = undefined;
var valueBuffer: [16]u64 = undefined;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const total = try getTotal(io, "input/day3.txt", 12);
    std.debug.print("total {d}", .{total});
}

fn getTotal(io: std.Io, path: []const u8, batteryCount: usize) !u64 {
    var result: u64 = 0;

    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);
    var reader = file.reader(io, &strBuffer);

    while (try reader.interface.takeDelimiter('\n')) |line| {
        result += try getMaxJoltage(line, batteryCount);
    }

    return result;
}

fn getMaxJoltage(bank: []const u8, batteryCount: usize) !u64 {
    var values = valueBuffer[0..batteryCount];
    var leftIndex: usize = 0;

    for(0..batteryCount) |i| {
        const endIndex = bank.len - (batteryCount - 1 - i);
        const bat = try getLargestJolt(bank, leftIndex, endIndex);
        values[i] = bat.joltage;
        leftIndex = bat.batteryIndex + 1;
    }

    var result: u64 = 0;
    for(0..batteryCount) |i| {
        var jolts = values[i];
        const exp = batteryCount - 1 - i;
        if(exp > 0) {
            jolts *= std.math.pow(u64, 10, exp);
        }
        result += jolts;
    }

    return result;
}

fn getLargestJolt(str: []const u8, startIndex: usize, endIndex: usize) !struct{
    joltage: u32,
    batteryIndex: usize
} {
    var joltage = try getDigit(str, startIndex);
    var batteryIndex = startIndex;

    for (startIndex + 1..endIndex) |i| {
        const valueAtDigit = try getDigit(str, i);
        if (valueAtDigit > joltage) {
            joltage = valueAtDigit;
            batteryIndex = i;
        }
    }

    return .{
        .joltage = joltage, 
        .batteryIndex = batteryIndex
    };
}

fn getDigit(str: []const u8, index: usize) !u32 {
    const c = str[index];
    if (c < '0' or c > '9')
        return error.InvalidFormat;
    return @as(u32, c - '0');
}

test "test example" {
    var total = try getTotal(std.testing.io, "input/day3-example.txt", 2);
    try std.testing.expectEqual(357, total);
    total = try getTotal(std.testing.io, "input/day3-example.txt", 12);
    try std.testing.expectEqual(3121910778619, total);
}

test "get joltage" {
    try std.testing.expectEqual(34, getMaxJoltage("34", 2));
    try std.testing.expectEqual(84, getMaxJoltage("384", 2));
    try std.testing.expectEqual(86, getMaxJoltage("38164", 2));
    try std.testing.expectEqual(434234234278, getMaxJoltage("234234234234278", 12));
    try std.testing.expectEqual(888911112111, getMaxJoltage("818181911112111", 12));
}

test "get digit" {
    try std.testing.expectEqual(8, getDigit("67890", 2));
    try std.testing.expectError(error.InvalidFormat, getDigit("====", 2));
}
