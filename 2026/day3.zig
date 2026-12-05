const std = @import("std");

pub fn solve1(init: std.process.Init, input: []const u8) !u64 {

    var map = try getMap(init.arena.allocator(), input);
    const width = map.width;
    const height = map.getHeight();
    var result: u64 = 0;

    for(0..height - 1) |y1| {
        for(0..width - 1) |x1| {
            const max_size = @min(width - x1, height - y1);
            for(1..max_size) |offset| {

                if(isRect(&map, @intCast(x1), @intCast(y1), @intCast(offset))){
                    result += 1;
                }
            }
        }
    }
    return result;
}

pub fn solve2(init: std.process.Init, input: []const u8) !u64 {
    var map = try getMap(init.arena.allocator(), input);
    const width = map.width;
    const height = map.getHeight();
    var result: u64 = 0;

    for(0..height - 1) |y1| {
        for(0..width - 1) |x1| {
                result += getRotatedRectCount(&map, @intCast(x1), @intCast(y1));
        }
    }
    return result;
}
fn getMap(alloc: std.mem.Allocator, input: []const u8) !Map {

    var map: Map = .{};
    map.plots = try alloc.alloc(u8, input.len);
    var idx: u32 = 0;
    for(input) |char| {
        if(char == '\n') {
            if (map.width == 0)
                map. width = idx;
            continue;
        }
        else {
            map.plots[idx] = if(char == '#') 1 else 0;
            idx += 1;
        }
    }
    return map;
}

fn isRect(map: *Map, x: u32, y: u32, size: u32) bool {
    return map.getPlotValueFromCoords(x, y) > 0 and
           map.getPlotValueFromCoords(x, y + size) > 0 and
           map.getPlotValueFromCoords(x + size, y) > 0 and
           map.getPlotValueFromCoords(x + size, y + size) > 0;
}

fn getRotatedRectCount(map: *Map, x: u32, y: u32) u32 {
    var result: u32 = 0;

    if(map.getPlotValueFromCoords(x, y) == 0)
        return 0;

    const height = map.getHeight();

    // (x, y) Will be our left vertex, search for valid top vertex
    for(0..y + 1) |top_vert_y| {
        for(x + 1..map.width) |top_vert_x| {

            const top_x: u32 = @intCast(top_vert_x);
            const top_y: u32 = @intCast(top_vert_y);

            if(map.getPlotValueFromCoords(top_x, top_y) == 0) {
                continue;
            }

            // Top vertex found, calculate offset and calculate
            // two remaining vertices
            const x_offset = top_x - x;
            const y_offset = y - top_y;

            const right_x = top_x + y_offset;
            const right_y = top_y + x_offset;
            const bottom_x = x + y_offset;
            const bottom_y = y + x_offset;
            
            // Abandon if vertices are out of bounds
            if(right_x >= map.width or
                right_x >= height or 
                bottom_x >= map.width or
                bottom_y >= height)
                continue;

            // All verts are valid, icrement score
            if(map.getPlotValueFromCoords(right_x, right_y) > 0 and
                map.getPlotValueFromCoords(bottom_x, bottom_y) > 0) {
                result +=1;
            }
        }
    }
    
    return result;
}

const Map = struct {
    width: u32 = 0,
    plots: []u8 = undefined,

    pub fn getHeight(self: Map) u32 {
        return @intCast(self.plots.len / self.width);
    }

    pub fn getIdx(self: Map, x: u32, y: u32) u32 {
        return y * self.width + x;
    }

    pub fn getPlotValueFromCoords(self: Map, x: u32, y: u32) u8 {
        
        return self.plots[y * self.width + x];
    }
};

fn printMap(map: *Map) void {
    for(0..map.getHeight()) |y| {
        for(0..map.width) |x| {
            const v = map.plots[y * map.width + x];
            std.debug.print("{d}", .{v});
        }
        std.debug.print("\n", .{});
    }
}
