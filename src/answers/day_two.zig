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
    var starting_char: u8 = 'r';
    var distance_travelled: u32 = 0;

    for (input) |char| {
        const distance: usize = calculateDistance(starting_char, char);

        distance_travelled += @intCast(distance);
        starting_char = ROYGBV[distance_travelled % ROYGBV.len];
    }

    return allocator.print("{d}", .{distance_travelled});
}

fn solvePartTwo(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    var char_count_map = try createCharCountMap(allocator, input);
    defer char_count_map.deinit(allocator);

    return "";
}

fn calculateDistance(startingPoint: u8, endPoint: u8) usize {
    const starting_index = findIndex(startingPoint) orelse unreachable;
    const endpoint_index = findIndex(endPoint) orelse unreachable;

    if (starting_index == endpoint_index) {
        return @as(u8, ROYGBV.len);
    }

    // We are AHEAD, for instance, going from v to b
    if (starting_index > endpoint_index) {
        return ROYGBV.len - (starting_index - endpoint_index);
    }

    return endpoint_index - starting_index;
}

fn findIndex(needle: u8) ?usize {
    return std.mem.findScalar(u8, ROYGBV, needle);
}

fn createCharCountMap(allocator: std.mem.Allocator, full_instructions: []const u8) !std.AutoHashMapUnmanaged(u8, u16) {
    var map: std.AutoHashMapUnmanaged(u8, u16) = .empty;
    for (full_instructions) |char| {
        const current = map.get(char) orelse 0;
        try map.put(allocator, char, current + 1);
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

// test "Part Two - Example Entry 1" {
//     const inputs = "rybryb";
//
//     const allocator = std.testing.allocator;
//
//     const result = try solve(allocator, 0, inputs);
//     defer allocator.free(result);
//
//     try std.testing.expectEqualStrings(result, "32");
// }
