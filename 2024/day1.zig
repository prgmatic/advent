const std = @import("std");
const allocator = std.heap.smp_allocator;

pub fn main() !void {
    std.debug.print("Hello\n", .{});
    
    const locations = try readInput("input/day1.txt");
    const left = locations.left;
    const right = locations.right;

    std.mem.sort(u32, left, {}, std.sort.asc(u32));
    std.mem.sort(u32, right, {}, std.sort.asc(u32));

    var result: u64 = 0;
    for(0..left.len) |i| {
        result += if(left[i] > right[i]) left[i] - right[i] else right[i] - left[i];
    }

    std.debug.print("Result {d}\n", .{result});
}

fn readInput(path: []const u8) !struct { left: []u32, right: []u32} {
    var file = try std.fs.cwd().openFile(path, .{});
    defer file.close();

    var strBuffer: [4096]u8 = undefined;

    var reader = file.reader(&strBuffer);
    const io = &reader.interface;

    var leftList: std.ArrayList(u32) = .empty;
    defer leftList.deinit(allocator);
    var rightList: std.ArrayList(u32) = .empty;
    defer rightList.deinit(allocator);

    while(true) {
        const word = try io.takeDelimiter('\n');

        if(word != null) {
            var numItr = std.mem.splitSequence(u8, word.?, "   ");
            const left = try std.fmt.parseInt(u32, numItr.next().?, 10);
            const right = try std.fmt.parseInt(u32, numItr.next().?, 10);

            try leftList.append(allocator, left);
            try rightList.append(allocator, right);
        }
        else {
            break;
        }
    }

    return .{
        .left = try leftList.toOwnedSlice(allocator),
        .right = try rightList.toOwnedSlice(allocator)
    };

}
