const std = @import("std");
var fmtBuffer: [20]u8 = undefined; // enough to hold any u32
pub fn main() !void {
    _ = try hasRepeat(123456);
}

fn hasRepeat(num: u32) !bool {
    const str = try std.fmt.bufPrint(&fmtBuffer, "{d}", .{num});

    if (str.len % 2 != 0)
        return false;

    const left = str[0..str.len/2];
    const right = str[str.len/2..];

    return std.mem.eql(u8, left, right);
}

test "repeat number" {
    try std.testing.expectEqual(true, hasRepeat(22));
    try std.testing.expectEqual(false, hasRepeat(222));
    try std.testing.expectEqual(true, hasRepeat(2222));
    try std.testing.expectEqual(true, hasRepeat(123123));
}
