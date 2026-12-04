const std = @import("std");

const allocator = std.heap.page_allocator;
var strBuffer: [1024 * 20]u8 = undefined;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const problems = try getProblemsData(io, "input/day6.txt");
    const result = solveAndSumProblems(problems);
    std.debug.print("{d}\n", .{result});
}

const Problems = struct { 
    problemCount: usize, 
    lineCount: u32, 
    data: []const u64,

    fn getProblemNumber(self: Problems, problemIndex: usize, numberIndex: usize) u64 {
        return self.data[self.problemCount * numberIndex + problemIndex];
    }
    fn getMathOperation(self: Problems, problemIndex: usize) u64 {
        return self.data[self.problemCount * (self.lineCount - 1) + problemIndex];
    }
};

fn getProblemsData(io: std.Io, path: []const u8) !Problems {
    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var reader = file.reader(io, &strBuffer);

    var numbers: std.ArrayList(u64) = .empty;
    defer numbers.deinit(allocator);

    var wordLen: usize = 0;
    var lineCount: u32 = 0;

    while (true) {
        const char = reader.interface.takeByte() catch |err| switch (err) {
            error.EndOfStream => break, // EOF reached
            else => return err,
        };
        // std.debug.print("{c}\n", .{char});
        if (char == '\n') {
            lineCount += 1;
        }
        switch (char) {
            ' ', '\n' => {
                if (wordLen > 0) {
                    const num = try std.fmt.parseInt(u64, strBuffer[0..wordLen], 10);
                    try numbers.append(allocator, num);
                    // std.debug.print("-- {s}\n", .{strBuffer[0..wordLen]});
                }
                wordLen = 0;
            },
            '+', '*' => {
                try numbers.append(allocator, @as(u64, char));
            },
            else => {
                strBuffer[wordLen] = char;
                wordLen += 1;
                // std.debug.print("- {s}\n", .{strBuffer[0..wordLen]});
            },
        }
    }

    return .{ 
        .lineCount = lineCount, 
        .problemCount = numbers.items.len / lineCount, 
        .data = try numbers.toOwnedSlice(allocator) 
    };
}

fn solveAndSumProblems(problems: Problems) u64 {
    var result: u64 = 0;
    for(0..problems.problemCount) |problemIndex| {
        var problemAnswer = problems.getProblemNumber(problemIndex, 0);
        const add = problems.getMathOperation(problemIndex) == '+';
        for (1..problems.lineCount - 1) |numberIndex| {
            const num = problems.getProblemNumber(problemIndex, numberIndex);
            if (add) {
                problemAnswer += num;
            }
            else {
                problemAnswer *= num;
            }
        }
        result += problemAnswer;
    }
    return result;
}

test "example" {
    const problems = try getProblemsData(std.testing.io, "input/day6-example.txt");
    const result = solveAndSumProblems(problems);
    try std.testing.expectEqual(4277556, result);
}

test "read problem file" {
    const problems = try getProblemsData(std.testing.io, "input/day6-example.txt");

    try std.testing.expectEqual(4, problems.problemCount);
    try std.testing.expectEqual(4, problems.lineCount);
    try std.testing.expectEqual(123, problems.data[0]);
    try std.testing.expectEqual(328, problems.data[1]);
    try std.testing.expectEqual('*', problems.data[12]);
    try std.testing.expectEqual('+', problems.data[13]);
}
