const std = @import("std");
const parser = @import("parser.zig");

pub fn solve1(init: std.process.Init, input: []const u8) !u64 {
    const ids = try parser.getNumbers(init.arena.allocator(), input, u32);
    const id_counts = try getIdCounts(init.arena.allocator(), ids);
    const top_counts = getTopCounts(id_counts);
    return top_counts[0] * top_counts[1] * top_counts[2];
}

pub fn solve2(init: std.process.Init, input: []const u8) !u64 {
    const ids = try parser.getNumbers(init.arena.allocator(), input, u32);
    const id_counts = try getIdCounts(init.arena.allocator(), ids);
    const bottom_counts = getBottomCounts(id_counts);
    return bottom_counts[0] * bottom_counts[1] * bottom_counts[2];
}

fn getIdCounts(allocator: std.mem.Allocator, ids: []u32) !std.AutoHashMap(u32, u32) {

    var id_counts: std.AutoHashMap(u32, u32) = .init(allocator);
    for(ids) |id| {
        const entry = try id_counts.getOrPut(id);
        if(entry.found_existing) {
            entry.value_ptr.* += 1;
        }
        else {
            entry.value_ptr.* = 1;
        }
    }
    return id_counts;
}

fn getTopCounts(hashMap: std.AutoHashMap(u32, u32)) [3]u32{
    var itr = hashMap.iterator();
    var top: [3]u32 = .{0, 0, 0};
    var top_counts: [3]u32 = .{0, 0, 0};
    while (itr.next()) |kv| {
        const count = kv.value_ptr.*;
        const id = kv.key_ptr.*;
        if(count > top_counts[0]) {
            top[2] = top[1];
            top[1] = top[0];
            top[0] = id;

            top_counts[2] = top_counts[1];
            top_counts[1] = top_counts[0];
            top_counts[0] = count;
        }
        else if (count > top_counts[1]) {
            top[2] = top[1];
            top[1] = id;

            top_counts[2] = top_counts[1];
            top_counts[1] = count;
        }
        else if (count > top_counts[2]) {
            top[2] = id;
            top_counts[2] = count;
        }
    }
    return top;
}

fn getBottomCounts(hashMap: std.AutoHashMap(u32, u32)) [3]u32{
    var itr = hashMap.iterator();
    var bottom: [3]u32 = .{0, 0, 0};
    var bottom_counts: [3]u32 = .{std.math.maxInt(u32), std.math.maxInt(u32), std.math.maxInt(u32)};
    while (itr.next()) |kv| {
        const count = kv.value_ptr.*;
        const id = kv.key_ptr.*;
        if(count < bottom_counts[0]) {
            bottom[2] = bottom[1];
            bottom[1] = bottom[0];
            bottom[0] = id;

            bottom_counts[2] = bottom_counts[1];
            bottom_counts[1] = bottom_counts[0];
            bottom_counts[0] = count;
        }
        else if (count < bottom_counts[1]) {
            bottom[2] = bottom[1];
            bottom[1] = id;

            bottom_counts[2] = bottom_counts[1];
            bottom_counts[1] = count;
        }
        else if (count < bottom_counts[2]) {
            bottom[2] = id;
            bottom_counts[2] = count;
        }
    }
    return bottom;
}
