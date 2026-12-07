const std = @import("std");

pub fn solve1(init: std.process.Init, input: []const u8) !u64 {
    _ = init;
    _ = input;
    return 0;
}

fn parseLine(alloc: std.mem.Allocator, input: []const u8) !ParsedInput {

    var id: u32 = 0;
    for(input, 0..) |char, i| {
        if(char == '-') {
            id = std.fmt.parseInt(u32, input[0..i], 10);
        }
    }

}
const ParsedInput = struct {
    id: u32 = 0,
    connections: []u32 = undefined,
};
const Light = struct {
    unmapped_connections_count: u8 = 0,
    unmapped_connections: [4]32 = undefined,
    left_connection: u32 = 0,
    right_connection: u32 = 0,
    top_connection: u32 = 0,
    down_connection: u32 = 0,

    // pub fn addUnmappedConnection(id: u32) void {
    //
    // }
    //
    // pub fn removeUnmappedConnection(index: u32) void {
    //
    // }

};
