const std = @import("std");

var strBuffer: [256]u8 = undefined;
const allocator = std.heap.page_allocator;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const grid = try readGridFromFile(io, "input/day4.txt");
    const count = removalRoutine(grid);
    std.debug.print("count {d}", .{count});
}

fn getAccessibleCount(grid: Grid) u32 {
    var result: u32 = 0;
    for(0..grid.data.len) |i| {
        if(grid.data[i] == GridItem.Paper and getNeighborCount(grid, i) < 4)
            result += 1;
    }
    return result;
}

fn getAccssibleCountAndRemove(grid: Grid) u32 {
    var removeBuffer: [2048]usize = undefined;

    var result: u32 = 0;
    for(0..grid.data.len) |i| {
        if(grid.data[i] == GridItem.Paper and getNeighborCount(grid, i) < 4) {
            removeBuffer[result] = i;
            result += 1;
        }
    }
    for(0..result) |i| {
        grid.data[removeBuffer[i]] = GridItem.None;
    }
    return result;
}

fn removalRoutine(grid: Grid) u32 {
    var result: u32 = getAccssibleCountAndRemove(grid);
    var removed: u32 = result;

    while(removed > 0){
        removed = getAccssibleCountAndRemove(grid);
        result += removed;
    }

    return result;
}

fn getNeighborCount(grid: Grid, index: usize) u8 {
    const x = @as(i16, @intCast(index % grid.width));
    const y = @as(i16, @intCast(index / grid.width));

    var result: u8 = 0;
    if(grid.getItemAtCoord(x    , y + 1) == GridItem.Paper) result += 1;
    if(grid.getItemAtCoord(x + 1, y + 1) == GridItem.Paper) result += 1;
    if(grid.getItemAtCoord(x + 1, y    ) == GridItem.Paper) result += 1;
    if(grid.getItemAtCoord(x + 1, y - 1) == GridItem.Paper) result += 1;
    if(grid.getItemAtCoord(x    , y - 1) == GridItem.Paper) result += 1;
    if(grid.getItemAtCoord(x - 1, y - 1) == GridItem.Paper) result += 1;
    if(grid.getItemAtCoord(x - 1, y    ) == GridItem.Paper) result += 1;
    if(grid.getItemAtCoord(x - 1, y + 1) == GridItem.Paper) result += 1;
    return result;
}

fn readGridFromFile(io: std.Io, path: []const u8) !Grid {
    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var reader = file.reader(io, &strBuffer);

    var gridData: std.ArrayList(GridItem) = .empty;
    defer gridData.deinit(allocator);

    var width: u16 = 0;
    var height: u16 = 0;

    while (try reader.interface.takeDelimiter('\n')) |line| {
        for (line) |c| {
            if (c == '@') {
                try gridData.append(allocator, GridItem.Paper);
            } else {
                try gridData.append(allocator, GridItem.None);
            }
        }
        width = @as(u16, @intCast(line.len));
        height += 1;
    }

    return Grid{ .width = width, .height = height, .data = try gridData.toOwnedSlice(allocator) };
}

const Grid = struct {
    width: u16,
    height: u16,
    data: []GridItem,

    fn isValidCoord(self: Grid, x: i16, y: i16) bool {
        return x >= 0 and x < self.width and
            y >= 0 and y < self.height;
    }

    fn getItemAtCoord(self: Grid, x: i16, y: i16) GridItem {
        if (!isValidCoord(self, x, y))
            return GridItem.None;

        const height = @as(i16, @intCast(self.height));
        const index = y * height + x;
        return self.data[@as(usize, @intCast(index))];
    }
};

const GridItem = enum(u8) { None = 0, Paper = 1 };

test "test example day 1" {
    const grid = try readGridFromFile(std.testing.io, "input/day4-example.txt");
    const count = getAccssibleCountAndRemove(grid);
    try std.testing.expectEqual(13, count);
}

test "test example day 2" {
    const grid = try readGridFromFile(std.testing.io, "input/day4-example.txt");
    const count = removalRoutine(grid);
    try std.testing.expectEqual(43, count);
}

test "grid test" {
    var data = [_]GridItem{ 
            GridItem.None, GridItem.Paper, GridItem.None, GridItem.Paper, 
            GridItem.Paper, GridItem.None, GridItem.Paper, GridItem.None, 
            GridItem.None, GridItem.Paper, GridItem.None, GridItem.Paper, 
            GridItem.Paper, GridItem.None, GridItem.Paper, GridItem.None };
    const grid = Grid { 
        .width = 4, 
        .height = 4, 
        .data = data[0..] 
    };

    try std.testing.expectEqual(false, grid.isValidCoord(-1, -1));
    try std.testing.expectEqual(GridItem.None, grid.getItemAtCoord(0, 0));
    try std.testing.expectEqual(GridItem.Paper, grid.getItemAtCoord(1, 0));
    try std.testing.expectEqual(GridItem.None, grid.getItemAtCoord(2, 0));
    try std.testing.expectEqual(GridItem.Paper, grid.getItemAtCoord(3, 0));
    try std.testing.expectEqual(GridItem.Paper, grid.getItemAtCoord(0, 1));
    try std.testing.expectEqual(GridItem.None, grid.getItemAtCoord(1, 1));
    try std.testing.expectEqual(GridItem.Paper, grid.getItemAtCoord(2, 1));
    try std.testing.expectEqual(GridItem.None, grid.getItemAtCoord(3, 1));
}

test "grid from file" {
    const grid = try readGridFromFile(std.testing.io, "input/day4-example.txt");
    try std.testing.expectEqual(10, grid.width);
    try std.testing.expectEqual(10, grid.height);
    try std.testing.expectEqual(GridItem.None, grid.getItemAtCoord(0, 0));
    try std.testing.expectEqual(GridItem.None, grid.getItemAtCoord(1, 0));
    try std.testing.expectEqual(GridItem.Paper, grid.getItemAtCoord(2, 0));
    try std.testing.expectEqual(GridItem.Paper, grid.getItemAtCoord(3, 0));
    try std.testing.expectEqual(GridItem.None, grid.getItemAtCoord(4, 0));
}
