const std = @import("std");

const waypoint_count = 6;

pub fn solve1(init: std.process.Init, input: []const u8) !u64 {
    _ = init;

    var result: u32 = 0;
    var current_pos: u8 = 0;

    for(input) |char| {
        const next_pos = getWaypointIndex(char);
        result += distToNextWayPoint(current_pos, next_pos);
        current_pos = next_pos;
    }
    return result;
    
}

pub fn solve2(init: std.process.Init, input: []const u8) !u64 {
    _ = init;

    var result: u32 = 0;
    var current_pos: u8 = 0;
    var waypoint_counts: [waypoint_count]u32 = @splat(0);
    
    for(input) |char| {
        waypoint_counts[getWaypointIndex(char)] += 1;
    }

    result += waypoint_count * waypoint_counts[0];

    var i: u8 = 5;
    while (i > 0) : (i -= 1) {
        const count = waypoint_counts[i];
        if(count > 0) {
            result += distToNextWayPoint(current_pos, i);
            current_pos = i;
            result += waypoint_count * (count - 1);
        }
    }
    
    return result;
}
fn distToNextWayPoint(current: u8, next: u8) u8 {

    return if (next <= current) 
        waypoint_count - (current - next) 
    else 
        next - current;
}


fn getWaypointIndex(char: u8) u8 {
    return switch (char) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => @panic("Invalid waypoint"),
    };
}
