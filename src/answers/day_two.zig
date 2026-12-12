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
    // Storing how many of this characters exist in the instruction program
    var char_count_map = try createCharCountMap(allocator, input);
    defer char_count_map.deinit(allocator);

    // Account for the first 'r' that we used
    var total_char_count = input.len;

    var starting_char: u8 = 'r';
    var distance_travelled: u32 = 0;

    while (total_char_count > 0) {
        const largest_distance, const largest_distance_char = findLargestDistance(starting_char, char_count_map);
        const largest_distance_char_count = char_count_map.get(largest_distance_char) orelse unreachable;

        try char_count_map.put(allocator, largest_distance_char, largest_distance_char_count - 1);

        distance_travelled += largest_distance;
        starting_char = largest_distance_char;

        total_char_count -= 1;
    }

    return allocator.print("{d}", .{distance_travelled});
}

// Return a pair of distance, char
fn findLargestDistance(current_char: u8, char_count_map: std.AutoHashMapUnmanaged(u8, u16)) struct { u32, u8 } {
    var max_distance: u32 = 0;
    var selected_char: u8 = 0;

    for (ROYGBV) |char| {
        const is_char_in_budget = (char_count_map.get(char) orelse 0) > 0;
        const distance = calculateDistance(current_char, char);
        if (is_char_in_budget and (distance > max_distance)) {
            selected_char = char;
            max_distance = @intCast(distance);
        }
    }

    return .{ max_distance, selected_char };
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

test "Part Two - Example Entry 1" {
    const inputs = "rybryb";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 1, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "32");
}

test "Part Two - Example Entry 2" {
    const inputs = "vrvbvg";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 1, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "33");
}

test "Part Two - Example Entry 3" {
    const inputs = "groovyyoyo";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 1, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "55");
}

test "Part Two - Example Entry 4" {
    const inputs = "roygbvroygbvroygbv";

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 1, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "103");
}
