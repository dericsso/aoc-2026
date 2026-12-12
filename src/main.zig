const std = @import("std");
const Io = std.Io;

const FILE_PATHS = [_][]const u8{"inputs/day_one.txt"};
const answers = @import("answers/answers.zig");

const SolveFunction = *const fn (std.mem.Allocator, u1, []const u8) anyerror![]const u8;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const file_content = try readFile(io, arena, FILE_PATHS[0]);
    const solvers = [_]SolveFunction{answers.day_one.solve};

    const answer = try solvers[0](arena, 1, file_content);
    std.debug.print("Answer is: {s}", .{answer});
}

fn readFile(io: Io, allocator: std.mem.Allocator, file_path: []const u8) ![]const u8 {
    const dir = std.Io.Dir.cwd();
    return dir.readFileAlloc(io, file_path, allocator, .unlimited);
}
