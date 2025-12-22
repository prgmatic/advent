const std = @import("std");

const allocator = std.heap.page_allocator;

pub fn main() !void {
    const map = try getTachyonMap("input/day7.txt");
    const splitCount = calculateSplits(map);
    std.debug.print("{d}\n", .{ splitCount });
}

fn getTachyonMap(path: []const u8) ![]const u8 {
    var file = try std.fs.cwd().openFile(path, .{});
    defer file.close();

    const buffer = try allocator.alloc(u8, try file.getEndPos());
    _ = try file.readAll(buffer);

    return buffer;
}

fn getLineWidth(data: []const u8) usize {
    for (0..data.len) |i| {
        if (data[i] == '\n') {
            return i + 1;
        }
    }
    return data.len;
}

fn getMapRow(map: []const u8, row: usize, lineWidth: usize) []const u8 {
    const rowStart = row * lineWidth;
    return map[rowStart .. rowStart + lineWidth - 1];
}

fn calculateSplits(map: []const u8) u32 {
    const lineWidth = getLineWidth(map);
    const mapWidth = lineWidth - 1;
    const rowCount = (map.len + 1) / lineWidth;
    const splitRowCount = rowCount / 2 - 1;
    var splitCount: u32 = 0;

    var laserBuffer: [256]bool = undefined;
    var lasers = laserBuffer[0..mapWidth];
    @memset(lasers, false);
    lasers[mapWidth / 2] = true;
    // std.debug.print("{d}\n", .{splitRowCount});
    for (0..splitRowCount) |splitIndex| {
        var rs: u32 = 0;
        const row = getMapRow(map, 2 + splitIndex * 2, lineWidth);
        // std.debug.print("{s}\n", .{row});
        for (0..mapWidth) |i| {
            if (row[i] == '^' and lasers[i]) {
                lasers[i] = false;
                lasers[i - 1] = true;
                lasers[i + 1] = true;
                splitCount += 1;
                rs += 1;
            }
        }
        // for (0..mapWidth) |i| {
        //     const t: u8 = if(lasers[i]) '|' else '.';
        //     std.debug.print("{c}", .{t});
        // }
        // std.debug.print(" {d}\n", .{rs});
    }

    return splitCount;
}

test "example" {
    const map = try getTachyonMap("input/day7-example.txt");
    const splitCount = calculateSplits(map);
    try std.testing.expectEqual(21, splitCount);
}
