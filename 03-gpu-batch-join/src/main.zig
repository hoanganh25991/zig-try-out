const std = @import("std");
const gpu_batch_join = @import("gpu_batch_join");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;

    var buf: [2048]u8 = undefined;
    var file_writer: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const writer = &file_writer.interface;

    const args = try init.minimal.args.toSlice(arena);
    if (args.len > 1) {
        std.log.info("subcommand not implemented yet: {s}", .{args[1]});
    }

    try gpu_batch_join.describe(writer);
    try writer.flush();
}
