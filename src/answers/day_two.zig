const DayTwo = @This();

const std = @import("std");

const ROYGBV = "roygbv";

pub fn solve(allocator: std.mem.Allocator, part: u1, input: []const u8) ![]const u8 {
    switch (part) {
        0 => return try solvePartOne(allocator, input),
        1 => return try solvePartTwo(allocator, input),
    }
}

fn solvePartOne(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    // Map of char : int
    var instruction_map = try createInstructionMap(allocator);
    defer instruction_map.deinit(allocator);

    var starting_position: usize = instruction_map.get('r') orelse 0;
    var distance_travelled: u32 = 0;

    for (input) |char| {
        const distance: u32 = calculateDistance(@intCast(starting_position), char, instruction_map);

        distance_travelled += distance;
        starting_position = distance_travelled % ROYGBV.len;
    }

    return allocator.print("{d}", .{distance_travelled});
}

fn solvePartTwo(_: std.mem.Allocator, _: []const u8) ![]const u8 {
    return "";
}

fn calculateDistance(startingPoint: u8, endPoint: u8, instruction_map: std.AutoHashMapUnmanaged(u8, u8)) u32 {
    // Its not possible for the key to not exist, according to AoC 2026 Day two problem
    // Because the key is already in the ROYGBV string
    const value = instruction_map.get(endPoint) orelse unreachable;

    if (startingPoint == value) {
        return @as(u8, ROYGBV.len);
    }

    // We are AHEAD, for instance, going from v to b
    if (startingPoint > value) {
        return @as(u32, @intCast(ROYGBV.len)) - (startingPoint - value);
    }

    return @intCast(@abs(@as(i16, value) - @as(i16, startingPoint)));
}

fn createInstructionMap(allocator: std.mem.Allocator) !std.AutoHashMapUnmanaged(u8, u8) {
    var map: std.AutoHashMapUnmanaged(u8, u8) = .empty;
    for (ROYGBV, 0..) |char, index| {
        try map.put(allocator, char, @intCast(index));
    }
    return map;
}

test "Part One - Example Entry 1" {
    const inputs = "obbvb";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 0, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "16");
}

test "Part One - Example Entry 2" {
    const inputs = "roygbv";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 0, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "11");
}

test "Part One - Example Entry 3" {
    const inputs = "vbgyor";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 0, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "30");
}

test "Part One - Example Entry 4" {
    const inputs = "vvvvvv";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 0, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "35");
}
