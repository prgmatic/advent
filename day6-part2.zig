const std = @import("std");

const allocator = std.heap.page_allocator;

pub fn main() !void {
    const data = try getProblemData("input/day6.txt");
    const result = solveProblems(data);
    std.debug.print("{d}\n", .{result});
    allocator.free(data);
}

fn getProblemData(path: []const u8) ![]const u8 {
    var file = try std.fs.cwd().openFile(path, .{});
    defer file.close();

    const buffer = try allocator.alloc(u8, try file.getEndPos());
    _ = try file.readAll(buffer);

    return buffer;
}

fn solveProblems(data: []const u8) u64 {
    var result: u64 = 0;
    var currentResult: u64 = 0;

    const lineWidth = getLineWidth(data);
    const lineCount = (data.len + 1) / lineWidth;
    const lastRow = (lineCount - 1) * lineWidth;
    var b: [64]u8 = undefined;
    var numBuffer = b[0..lineCount - 1];
    var add: bool = false;
    
    for (0..lineWidth - 1) |col| {
        for (0..lineCount - 1) |row| {
            numBuffer[row] = data[row * lineWidth + col];
        }
        const num = std.fmt.parseInt(u64, std.mem.trim(u8, numBuffer, " "), 10) catch {
            continue;
        };
        if (data[lastRow + col] != ' ') {
            result += currentResult;
            currentResult = num;
            add = data[lastRow + col] == '+';
        } else {
            if (add) { currentResult += num; }
            else { currentResult *= num; }
        }
    }

    result += currentResult;
    return result;
}

fn getLineWidth(data: []const u8) usize {
    for (0..data.len) |i| {
        if (data[i] == '\n') {
            return i + 1;
        }
    }
    return data.len;
}

test "example" {
    const data = try getProblemData("input/day6-example.txt");
    const result = solveProblems(data);
    allocator.free(data);
    try std.testing.expectEqual(3263827, result);
}
