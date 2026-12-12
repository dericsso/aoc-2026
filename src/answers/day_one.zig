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
    defer allocator.free(entries);
    std.mem.sort(Entry, entries, SortOption.Descending, sortEntry);

    const collected = entries[0..3];
    var result: u32 = 1;

    for (collected) |entry| {
        const parsed = try std.fmt.parseInt(u32, entry.key, 10);
        result *= parsed;
    }
    return try std.fmt.allocPrint(allocator, "{d}", .{result});
}

fn solvePartTwo(_: std.mem.Allocator, _: []const u8) ![]const u8 {
    return "Not implemented yet";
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

    const result = try solve(allocator, 1, inputs);
    defer allocator.free(result);

    try std.testing.expectEqualStrings(result, "186276");
}
