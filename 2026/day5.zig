const std = @import("std");

pub fn solve1(init: std.process.Init, input: []const u8) !u64 {

    const buttons = try parseButtons(init.arena.allocator(), input);
    const dfs = try ButtonDfs.run(init.arena.allocator(), buttons);

    var result: u32 = 0;
    var itr = dfs.nums_found.keyIterator();
    while(itr.next()) |val| {
        result += val.*;
    }
    return result;
}

pub fn solve2(init: std.process.Init, input: []const u8) !u64 {
    const buttons = try parseButtons(init.arena.allocator(), input);
    const dfs = try ButtonDfs.run2(init.arena.allocator(), buttons);

    var result: u32 = 0;
    var itr = dfs.nums_found.keyIterator();
    while(itr.next()) |val| {
        result += val.*;
    }

    return result;
}

fn parseButtons(alloc: std.mem.Allocator, input: []const u8) ![]Button {
    var button_count: usize = 0;
    for(input) |char| {
        if(char == '[') button_count += 1;
    }
    const result = try alloc.alloc(Button, button_count);

    button_count = 0;
    var idx: usize = 0;
    while(idx < input.len) : (idx += 1) {
        if(input[idx] == '[') {
            var close: usize = idx + 1;
            while(input[close] != ']') 
                close += 1;

            const contents = input[idx + 1..close];
            result[button_count] = parseButton(contents);
            button_count += 1;
            idx = close;
        }
    }
    return result;
}

fn pressButton(input: u32, button: Button) u32 {
    return switch (button.op) {
        .append => append(input, button.num0),
        .mul => input * button.num0,
        .div => input / button.num0,
        .replace => replace(input, button.num0, button.num1),
        .octal => octal(input),
        .backspace => backspace(input)
    };
}

fn append(input: u32, num: u32) u32 {
    if(input == 0) return num;
    return input * 10 + num;
}

fn backspace(input: u32) u32 {
    return input / 10;
}

fn replace(input: u32, from: u32, to: u32) u32 {
    if(input == 0 and from == 0)
        return to;

    var buf: [16]u8 = undefined;
    var val: u32 = input;
    var digit_count: usize = 0;

    while(val > 0){
        var digit = val % 10;
        if(digit == from)
            digit = to;
        buf[digit_count] = @truncate(digit);
        val /= 10;
        digit_count += 1;
    }

    var result: u32 = 0;
    while(digit_count > 0) : (digit_count -= 1) {
        result *= 10;
        result += buf[digit_count - 1];
    }
    return result;

}

fn octal(input: u32) u32 {
    var n = input;
    var result: u32 = 0;
    var place: u32 = 1;

    while(n > 0) {
        result += (n % 8) * place;
        n /= 8;
        place *= 10;
    }
    return result;
}

fn parseButton(input: []const u8) Button {
    var result: Button = .{};

    if(std.mem.eql(u8, input, "oct")) {
        result.op = .octal;
    }
    else if(std.mem.eql(u8, input, "bksp")) {
        result.op = .backspace;
    }
    else if(input[0] == '*') {
        result.op = .mul;
        result.num0 = input[1] - '0';
    }
    else if (input[0] == '/') {
        result.op = .div;
        result.num0 = input[1] - '0';
    }
    else if (input.len == 4) {
        result.op = .replace;
        result.num0 = input[0] - '0';
        result.num1 = input[3] - '0';
    }
    else if (input.len == 1) {
        result.op = .append;
        result.num0 = input[0] - '0';
    }
    else {
        @panic("Could not parse button");
    }
    return result;
}

const ButtonDfs = struct {
    nums_found: std.AutoHashMap(u32, void) = undefined,
    buttons: []const Button = undefined,

    pub fn run(alloc: std.mem.Allocator, buttons: []Button) !ButtonDfs {
        var result: ButtonDfs = .{};
        result.nums_found = .init(alloc);
        result.buttons = buttons;
        try result.dfs(0, 0);
        return result;
    }
    
    pub fn run2(alloc: std.mem.Allocator, buttons: []Button) !ButtonDfs {
        var result: ButtonDfs = .{};
        result.nums_found = .init(alloc);
        result.buttons = buttons;
        try result.dfs2(0, 0);
        return result;
    }

    fn dfs(self: *ButtonDfs, value: u32, depth: u32) !void {
        for(self.buttons) |button| {
            const v = pressButton(value, button);
            if(v > 0 and depth < 3) {
                try self.nums_found.put(v, {});
                try dfs(self, v, depth + 1);
            }
        }
    }

    fn dfs2(self: *ButtonDfs, value: u32, depth: u32) !void {
        for(self.buttons) |button| {
            const v = pressButton(value, button);
            if(!self.nums_found.contains(v) and v > 0 and v < 10000) {
                try self.nums_found.put(v, {});
                try dfs2(self, v, depth + 1);
            }
        }
    }
};

const Button = struct {
    num0: u32 = 0,
    num1: u32 = 0,
    op: Operation = .append,
};

const Operation = enum {
    append,
    mul,
    div,
    replace,
    octal,
    backspace
};

test "append" {
    var val = append(0, 3);
    try std.testing.expectEqual(3, val);
    val = append(val, 3);
    try std.testing.expectEqual(33, val);
}

test "backspace" {
    var val = backspace(123);
    try std.testing.expectEqual(12, val);
    val = backspace(val);
    try std.testing.expectEqual(1, val);
    val = backspace(val);
    try std.testing.expectEqual(0, val);
}

test "replace" {
    const val = replace(101, 1, 2);
    try std.testing.expectEqual(202, val);
}

test "replace zero" {
    const val = replace(0, 0, 8);
    try std.testing.expectEqual(8, val);
}

test "octal" {
    var val = octal(123);
    try std.testing.expectEqual(173, val);
    val = octal(val);
    try std.testing.expectEqual(255, val);
}

test "parse bksp" {
    const b = parseButton("bksp");
    try std.testing.expectEqual(Operation.backspace, b.op);
}

test "parse oct" {
    const b = parseButton("oct");
    try std.testing.expectEqual(Operation.octal, b.op);
}
test "parse mul" {
    const b = parseButton("*7");
    try std.testing.expectEqual(Operation.mul, b.op);
    try std.testing.expectEqual(7, b.num0);
}

test "parse div" {
    const b = parseButton("/7");
    try std.testing.expectEqual(Operation.div, b.op);
    try std.testing.expectEqual(7, b.num0);
}

test "parse replace" {
    const b = parseButton("3->7");
    try std.testing.expectEqual(Operation.replace, b.op);
    try std.testing.expectEqual(3, b.num0);
    try std.testing.expectEqual(7, b.num1);
}

test "parse append" {
    const b = parseButton("3");
    try std.testing.expectEqual(Operation.append, b.op);
    try std.testing.expectEqual(3, b.num0);
}

test "multi parse" {
    const buttons = try parseButtons(std.testing.allocator, "[oct] [*9] [1->3]");
    try std.testing.expectEqual(buttons.len, 3);
    try std.testing.expectEqual(Operation.octal, buttons[0].op);
    try std.testing.expectEqual(Operation.mul, buttons[1].op);
    try std.testing.expectEqual(9, buttons[1].num0);
    try std.testing.expectEqual(Operation.replace, buttons[2].op);
    try std.testing.expectEqual(1, buttons[2].num0);
    try std.testing.expectEqual(3, buttons[2].num1);
    std.testing.allocator.free(buttons);

}

test "press butons" {
    const buttons = try parseButtons(std.testing.allocator, "[4] [*9] [1->3] [bksp] [oct]");
    var result: u32 = 0;
    result = pressButton(result, buttons[0]);
    try std.testing.expectEqual(4, result);
    result = pressButton(result, buttons[1]);
    try std.testing.expectEqual(36, result);
    result = pressButton(result, buttons[3]);
    try std.testing.expectEqual(3, result);
    std.testing.allocator.free(buttons);
}
