const std = @import("std");

const alloc = std.heap.page_allocator;
var  strBuffer: [128]u8 = undefined;

fn getVectorsFromFile(io: std.Io, path: []const u8) ![]const Vec3 {
    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var reader = file.reader(io, &strBuffer);
    var results: std.ArrayList(Vec3) = .empty;
    defer results.deinit(alloc);

    while(try reader.interface.takeDelimiter('\n')) |line| {
        var it = std.mem.tokenizeAny(u8, line, ",");
        
        const x = try std.fmt.parseInt(u32, it.next().?, 10);
        const y = try std.fmt.parseInt(u32, it.next().?, 10);
        const z = try std.fmt.parseInt(u32, it.next().?, 10);
        const v = Vec3.init(x, y, z);
        try results.append(alloc, v);
    }
    return results.toOwnedSlice(alloc);
}

fn calcDistancesAndSort(vectors: []const Vec3) !void {
    var connections: std.ArrayList(JunctionConnection) = .empty;
    defer connections.deinit(alloc);

    for (0..vectors.len) |i| {
        for (i .. vectors.len) |j| {
           if(i == j) continue;

           const dist = vectors[i].getDistance(vectors[j]);
           try connections.append(alloc, JunctionConnection.init(i, j, dist));
        }
    }

    for (connections.items) |c| {
        std.debug.print("{d} {d} {d}\n", .{c.indexA, c.indexB, c.distance});
    }
}

const JunctionConnection = struct {
    indexA: usize,
    indexB: usize,
    distance: f32,

    fn init(indexA: usize, indexB: usize, distance: f32) JunctionConnection {
        return JunctionConnection {
            .indexA = indexA,
            .indexB = indexB,
            .distance = distance
        };
    }
};

const Vec3 = struct {
    x: u32,
    y: u32,
    z: u32,

    pub fn init(x: u32, y: u32, z: u32) Vec3 {
        return Vec3{
            .x = x,
            .y = y,
            .z = z,
        };
    }

    pub fn getDistance(self: Vec3, other: Vec3) f32 {
        const dx = @as(f32, @floatFromInt(other.x)) - @as(f32, @floatFromInt(self.x));
        const dy = @as(f32, @floatFromInt(other.y)) - @as(f32, @floatFromInt(self.y));
        const dz = @as(f32, @floatFromInt(other.z)) - @as(f32, @floatFromInt(self.z));

        return std.math.sqrt(dx * dx + dy * dy + dz * dz);
    }

     pub fn toString(self: Vec3, allocator: std.mem.Allocator) ![]u8 {
        return std.fmt.allocPrint(
            allocator,
            "Vec3{{ x: {}, y: {}, z: {} }}",
            .{ self.x, self.y, self.z },
        );
    }
};


test "example" {
    const v = try getVectorsFromFile(std.testing.io, "input/day8-example.txt");

    try calcDistancesAndSort(v);

    try std.testing.expectEqual(162 , v[0].x);
    try std.testing.expectEqual(817 , v[0].y);
    try std.testing.expectEqual(812 , v[0].z);

    try std.testing.expectEqual(425 , v[v.len - 1].x);
    try std.testing.expectEqual(690 , v[v.len - 1].y);
    try std.testing.expectEqual(689 , v[v.len - 1].z);
}

test "distance" {
    const a = Vec3.init(0, 0, 0);
    const b = Vec3.init(3, 4, 12);

    const distance = a.getDistance(b);

    try std.testing.expectApproxEqAbs(
        @as(f32, 13.0),
        distance,
        0.0001,
    );
}
