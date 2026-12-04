const std = @import("std");

var strBuffer: [256]u8 = undefined;
const allocator = std.heap.page_allocator;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const database = try getDatabase(io, "input/day5.txt");
    const count = try getFreshIdCount(database);
    std.debug.print("fresh count: {d}", .{count});
}

fn getDatabase(io: std.Io, path: []const u8) !Database {
    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var reader = file.reader(io, &strBuffer);

    const ranges = try getFreshRanges(&reader.interface);
    const ids = try getItemIds(&reader.interface);

    return .{ .freshRanges = ranges, .itemIds = ids };
}

fn getFreshRanges(reader: *std.Io.Reader) ![]const Range {
    var freshRanges: std.ArrayList(Range) = .empty;
    defer freshRanges.deinit(allocator);

    while (try reader.takeDelimiter('\n')) |line| {
        if (line.len == 0)
            break;

        var it = std.mem.splitScalar(u8, line, '-');
        const leftStr = it.next();
        const rightStr = it.next();

        if (leftStr == null or rightStr == null)
            return error.InvalidFormat;

        const left: u64 = try std.fmt.parseInt(u64, leftStr.?, 10);
        const right: u64 = try std.fmt.parseInt(u64, rightStr.?, 10);

        if (left > right) {
            std.debug.print("{d} > {d}\n", .{ left, right });
            return error.InvalidFormat;
        }

        try freshRanges.append(allocator, .{ .lower = left, .upper = right });
    }
    return freshRanges.toOwnedSlice(allocator);
}

fn getItemIds(reader: *std.Io.Reader) ![]const u64 {
    var ids: std.ArrayList(u64) = .empty;
    defer ids.deinit(allocator);

    while (try reader.takeDelimiter('\n')) |line| {
        const id = try std.fmt.parseInt(u64, line, 10);
        try ids.append(allocator, id);
    }
    return ids.toOwnedSlice(allocator);
}

fn getFreshCount(database: Database) u32 {
    var result: u32 = 0;

    for (database.itemIds) |id| {
        if (database.isItemFresh(id)) {
            result += 1;
        }
    }
    return result;
}

fn getFreshIdCount(database: Database) !u64 {
    const collapsed = try collapseRoutine(database.freshRanges);
    var freshIds: u64 = 0;

    for (collapsed) |range| {
        freshIds += range.upper - range.lower + 1;
    }
    return freshIds;
}

fn collapseRanges(ranges: []const Range) ![]const Range {
    var results: std.ArrayList(Range) = .empty;
    defer results.deinit(allocator);
    try results.appendSlice(allocator, ranges);

    var i: usize = 0;
    while (i < results.items.len) {
        collapseRangeAtIndex(&results, i);
        i += 1;
    }
    return results.toOwnedSlice(allocator);
}

fn collapseRoutine(ranges: []const Range) ![]const Range {

    // Not sure if can be down in one pass.
    // Switching to single buffer instead of new buffer
    // for each pass would be more efficient
    var collapsed = try collapseRanges(ranges);
    var prevCollapseCount: usize = 0;

    while (prevCollapseCount != collapsed.len) {
        prevCollapseCount = collapsed.len;
        collapsed = try collapseRanges(collapsed);
    }
    return collapsed;
}

fn collapseRangeAtIndex(ranges: *std.ArrayList(Range), index: usize) void {
    var j: usize = index;
    var i: usize = 0;
    while (i < ranges.items.len) {
        if (j == i) {
            i += 1;
            continue;
        }

        if (ranges.items[j].overlaps(ranges.items[i])) {
            ranges.items[j].lower = @min(ranges.items[j].lower, ranges.items[i].lower);
            ranges.items[j].upper = @max(ranges.items[j].upper, ranges.items[i].upper);
            _ = ranges.orderedRemove(i);
            if (i < j)
                j -= 1;
        } else {
            i += 1;
        }
    }
}

const Range = struct {
    lower: u64,
    upper: u64,

    fn init(lower: u64, upper: u64) Range {
        return .{ .lower = lower, .upper = upper };
    }

    fn contains(self: Range, num: u64) bool {
        return num >= self.lower and num <= self.upper;
    }

    fn overlaps(self: Range, other: Range) bool {
        return self.contains(other.lower) or self.contains(other.upper) or
            other.contains(self.lower) or other.contains(self.upper);
    }
};

const Database = struct {
    freshRanges: []const Range,
    itemIds: []const u64,

    fn isItemFresh(self: Database, itemId: u64) bool {
        for (self.freshRanges) |range| {
            if (range.contains(itemId))
                return true;
        }
        return false;
    }
};

test "example" {
    const database = try getDatabase(std.testing.io, "input/day5-example.txt");
    const count = getFreshCount(database);
    try std.testing.expectEqual(3, count);
}

test "example two" {
    const database = try getDatabase(std.testing.io, "input/day5-example.txt");
    const freshIds = try getFreshIdCount(database);
    try std.testing.expectEqual(14, freshIds);
}

test "collapse ranges" {
    const ranges = [_]Range{
        Range.init(4, 8),
        Range.init(12, 18),
        Range.init(6, 12),
    };
    const collapsed = try collapseRanges(&ranges);
    try std.testing.expectEqual(1, collapsed.len);
    try std.testing.expectEqual(4, collapsed[0].lower);
    try std.testing.expectEqual(18, collapsed[0].upper);
}

test "read database" {
    const database = try getDatabase(std.testing.io, "input/day5-example.txt");

    try std.testing.expectEqual(4, database.freshRanges.len);
    try std.testing.expectEqual(3, database.freshRanges[0].lower);
    try std.testing.expectEqual(5, database.freshRanges[0].upper);
    try std.testing.expectEqual(10, database.freshRanges[1].lower);
    try std.testing.expectEqual(14, database.freshRanges[1].upper);
    try std.testing.expectEqual(16, database.freshRanges[2].lower);
    try std.testing.expectEqual(20, database.freshRanges[2].upper);
    try std.testing.expectEqual(12, database.freshRanges[3].lower);
    try std.testing.expectEqual(18, database.freshRanges[3].upper);

    try std.testing.expectEqual(6, database.itemIds.len);
    try std.testing.expectEqual(1, database.itemIds[0]);
    try std.testing.expectEqual(5, database.itemIds[1]);
    try std.testing.expectEqual(8, database.itemIds[2]);
    try std.testing.expectEqual(11, database.itemIds[3]);
    try std.testing.expectEqual(17, database.itemIds[4]);
    try std.testing.expectEqual(32, database.itemIds[5]);
}
