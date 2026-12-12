const DayOne = @This();

const std = @import("std");

const Entry = struct { key: []const u8, count: u8 };
const SortOption = enum(u1) { Descending, Ascending };

pub fn solve(allocator: std.mem.Allocator, part: u1, content: []const u8) ![]const u8 {
    switch (part) {
        0 => return try solvePartOne(allocator, content),
        1 => return try solvePartTwo(allocator, content),
    }
}

fn solvePartOne(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    const entries = try solveProblem(allocator, input);
    defer allocator.free(entries);

    const collected = entries[0..3];
    const result = try calculateAnswer(collected);
    return try std.fmt.allocPrint(allocator, "{d}", .{result});
}

fn solvePartTwo(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    const entries = try solveProblem(allocator, input);
    defer allocator.free(entries);

    const collected = entries[entries.len - 3 .. entries.len];
    const result = try calculateAnswer(collected);
    return try std.fmt.allocPrint(allocator, "{d}", .{result});
}

fn calculateAnswer(entries: []Entry) !u32 {
    var result: u32 = 1;
    for (entries) |entry| {
        const parsed = try std.fmt.parseInt(u32, entry.key, 10);
        result *= parsed;
    }
    return result;
}

fn solveProblem(allocator: std.mem.Allocator, input: []const u8) ![]Entry {
    const trimmed = std.mem.trim(u8, input, " \t\r\n");
    var splitted = std.mem.splitScalar(u8, trimmed, '\n');

    // It's not a string : char map, but rather string : int map
    var map: std.StringHashMapUnmanaged(u8) = .empty;
    defer map.deinit(allocator);

    while (splitted.next()) |key| {
        const current = map.get(key) orelse 0;
        try map.put(allocator, key, current + 1);
    }

    const entries = try toEntryList(allocator, map);
    std.mem.sort(Entry, entries, SortOption.Descending, sortEntry);

    return entries;
}

fn toEntryList(allocator: std.mem.Allocator, map: std.StringHashMapUnmanaged(u8)) ![]Entry {
    var iter = map.iterator();
    var arr: std.ArrayList(Entry) = try .initCapacity(allocator, map.count());
    defer arr.deinit(allocator);

    while (iter.next()) |entry| {
        const entry_st = Entry{ .key = entry.key_ptr.*, .count = entry.value_ptr.* };
        try arr.append(allocator, entry_st);
    }

    return try arr.toOwnedSlice(allocator);
}

// Sort Ascending
fn sortEntry(order: SortOption, a: Entry, b: Entry) bool {
    switch (order) {
        .Ascending => return a.count < b.count,
        .Descending => return a.count > b.count,
    }
}

test "Part One - Example Entry 1" {
    const inputs =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 0, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "186276");
}

test "Part Two - Example Entry 1" {
    const inputs =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    const allocator = std.testing.allocator;

    const result = try solve(allocator, 1, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "193050");
}
