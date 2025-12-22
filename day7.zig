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

fn calculateSplits(map: []const u8) u64 {
    const lineWidth = getLineWidth(map);
    const mapWidth = lineWidth - 1;
    const rowCount = (map.len + 1) / lineWidth;
    const splitRowCount = rowCount / 2 - 1;

    var laserBuffer: [256]u64 = undefined;
    var lasers = laserBuffer[0..mapWidth];
    @memset(lasers, 0);
    lasers[mapWidth / 2] = 1;
    for (0..splitRowCount) |splitIndex| {
        const row = getMapRow(map, 2 + splitIndex * 2, lineWidth);
        for (0..mapWidth) |i| {
            if (row[i] == '^' and lasers[i] > 0) {
                lasers[i - 1] += lasers[i];
                lasers[i + 1] += lasers[i];
                lasers[i] = 0;
            }
        }
    }

    var pathCount: u64 = 0;
    for (lasers) |val| {
        pathCount += val;
    }

    return pathCount;
}

test "example" {
    const map = try getTachyonMap("input/day7-example.txt");
    const splitCount = calculateSplits(map);
    try std.testing.expectEqual(40, splitCount);
}
