const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const ins = try getInstructions(io, "input/day1.txt");
    const password = getPassword(ins);
    std.debug.print("Password: {d}\n", .{password});
}

fn getPassword(instructions: []const i32) u32 {
    var position: i32 = 50;
    var result: u32 = 0;

    for (instructions) |ins| {
        result += getZeroCount(position, ins);
        position += ins;
    }

    return result;
}

fn getZeroCount(position: i32, offset: i32) u32 {
    var result: u32 = 0;

    var p = @abs(@mod(position, 100));
    if(p > 0 and offset < 0)
        p = 100 - p;

    result += (p + @abs(offset)) / 100;
   
    return result;
}

fn getRotationIndex(value: i32) i32 {
    var result = @divTrunc(value, 100);
    if (value < 0)
        result -= 1;
    return result;
}

fn getInstructions(io: std.Io, path: []const u8) ![]i32 {
    const allocator = std.heap.page_allocator;
    var results: std.ArrayList(i32) = .empty;
    defer results.deinit(allocator);

    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var buffer: [16]u8 = undefined;
    var reader = file.reader(io, &buffer);

    while (try reader.interface.takeDelimiter('\n')) |line| {
        var value = try std.fmt.parseInt(i32, line[1..], 10);

        if (line[0] == 'L') {
            value = -value;
        }
        try results.append(allocator, value);
    }

    return results.toOwnedSlice(allocator);
}

test "example" {
    const ins = try getInstructions(std.testing.io, "input/day1-example.txt");
    const pass = getPassword(ins);
    try std.testing.expectEqual(6, pass);
}

test "rotate index" {
    try std.testing.expectEqual(0, getRotationIndex(0));
    try std.testing.expectEqual(0, getRotationIndex(50));
    try std.testing.expectEqual(1, getRotationIndex(100));
    try std.testing.expectEqual(1, getRotationIndex(150));
    try std.testing.expectEqual(-1, getRotationIndex(-1));
    try std.testing.expectEqual(-1, getRotationIndex(-50));
    try std.testing.expectEqual(-2, getRotationIndex(-100));
    try std.testing.expectEqual(-2, getRotationIndex(-199));
}

test "zero count" {
    try std.testing.expectEqual(1, getZeroCount(0, 100));
    try std.testing.expectEqual(1, getZeroCount(0, 101));
    try std.testing.expectEqual(2, getZeroCount(0, 200));
    try std.testing.expectEqual(1, getZeroCount(0, -100));
    try std.testing.expectEqual(1, getZeroCount(0, -101));
    try std.testing.expectEqual(2, getZeroCount(0, -200));

    try std.testing.expectEqual(1, getZeroCount(99, 1));
    try std.testing.expectEqual(1, getZeroCount(1, -1));
    try std.testing.expectEqual(1, getZeroCount(1, 99));
    try std.testing.expectEqual(1, getZeroCount(99, 99));

    try std.testing.expectEqual(0, getZeroCount(50, 1));
    try std.testing.expectEqual(0, getZeroCount(50, -25));
    try std.testing.expectEqual(0, getZeroCount(0, 1));
    try std.testing.expectEqual(0, getZeroCount(0, -1));
    try std.testing.expectEqual(1, getZeroCount(0, 100));
    try std.testing.expectEqual(1, getZeroCount(50, -50));
    try std.testing.expectEqual(1, getZeroCount(50, -100));
    try std.testing.expectEqual(2, getZeroCount(50, -150));
    try std.testing.expectEqual(2, getZeroCount(-550, -150));
}
