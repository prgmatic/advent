const std = @import("std");

pub fn getNumbers(allocator: std.mem.Allocator, input: []const u8, T: type) ![]T {
    var results: std.ArrayList(T) = .empty;
    defer results.deinit(allocator);

    var reader = std.Io.Reader.fixed(input);

    while (try reader.takeDelimiter('\n')) |line| {
        const value = try std.fmt.parseInt(T, line, 10);
        try results.append(allocator, value);
    }

    return results.toOwnedSlice(allocator);
}
