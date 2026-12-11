const std = @import("std");
const Io = std.Io;

const FILE_PATHS = [_][]const u8{"inputs/day_one.txt"};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const file_content = try readFile(io, arena, FILE_PATHS[0]);
    std.debug.print("{s}", .{file_content});
}

fn readFile(io: Io, allocator: std.mem.Allocator, file_path: []const u8) ![]const u8 {
    const dir = std.Io.Dir.cwd();
    return dir.readFileAlloc(io, file_path, allocator, .unlimited);
}
