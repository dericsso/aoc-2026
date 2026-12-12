const std = @import("std");
const Io = std.Io;

const FILE_PATHS = [_][]const u8{ "inputs/day_one.txt", "inputs/day_two.txt" };
const answers = @import("answers/answers.zig");

const SolveFunction = *const fn (std.mem.Allocator, u1, []const u8) anyerror![]const u8;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    const question_day = try std.fmt.parseInt(u8, if (args.len > 1) args[1] else "1", 10);
    const part_number = try std.fmt.parseInt(u8, if (args.len > 2) args[2] else "1", 10);

    const file_path = FILE_PATHS[question_day - 1];

    var file_content = try readFile(io, arena, file_path);
    file_content = std.mem.trim(u8, file_content, " \t\r\n");
    const solvers = [_]SolveFunction{ answers.day_one.solve, answers.day_two.solve };

    const answer = try solvers[question_day - 1](arena, @intCast(part_number - 1), file_content);
    std.debug.print("Answer is: {s}", .{answer});
}

fn readFile(io: Io, allocator: std.mem.Allocator, file_path: []const u8) ![]const u8 {
    const dir = std.Io.Dir.cwd();
    return dir.readFileAlloc(io, file_path, allocator, .unlimited);
}
