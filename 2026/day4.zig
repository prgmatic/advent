const std = @import("std");

pub fn solve1(init: std.process.Init, input: []const u8) !u64 {
    const buffer = try init.arena.allocator().alloc(u8, input.len);
    var barcodes = std.mem.splitScalar(u8, input, '\n');
    var result: u64 = 0;
    while(barcodes.next()) |code| {
        result += findMinInstructions(code, buffer);
    }
    return result;
}

pub fn solve2(init: std.process.Init, input: []const u8) !u64 {
    const buffer = try init.arena.allocator().alloc(u8, input.len);
    var stripped_idx: usize = 0;
    for(input) |char| {
        if(char == '\n') continue;
        buffer[stripped_idx] = char;
        stripped_idx += 1;
    }
    const stripped = buffer[0..stripped_idx];
    return findMinInstructions(stripped, buffer);
}

fn findMinInstructions(code: []const u8, buffer: []u8) u32 {
    // Expand window size
    outer: for(1..code.len) |window_size| {
        const slots = buffer[0..window_size];
        @memset(slots, 0);
        var window_start: usize = 0;

        // Move window
        while (window_start < code.len) : (window_start += window_size) {
            const slot_count = @min(window_size, code.len - window_start);
            // Itr through window
            for(0..slot_count) |idx| {
                const char = code[window_start + idx];
                if(char == '?') continue;
                if(slots[idx] == 0) {
                    slots[idx] = char;
                } else if (slots[idx] != char){
                    continue :outer; // Code won't fit, expand window
                }
            }
        }
        return @intCast(window_size);
    }
    return @intCast(code.len);
}

fn runTest(input: []const u8, expected: u32) !void { 
    var buffer: [16]u8 = undefined;
    const min_instr = findMinInstructions(input, &buffer);
    try std.testing.expectEqual(expected, min_instr);
}

test "abcd" {
    try runTest("abcd", 4);
}

test "rrrr" {
    try runTest("rrrr", 1);
}
test "??r?" {
    try runTest("??r?", 1);
}

test "???" {
    try runTest("???", 1);
}

test "o??v???y" {
    try runTest("o??v???y", 5);
}

test "??bg?v??" {
    try runTest("??bg?v??", 4);
}

test "rgbrgbrgbr" {
    try runTest("rgbrgbrgbr", 3);
}

test "?rv" {
    try runTest("?rv", 2);
}
