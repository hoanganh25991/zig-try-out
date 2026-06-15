//! Parallel CPU and Metal GPU batch key matching.
const std = @import("std");

pub const version = "0.1.0-scaffold";

pub fn describe(writer: *std.Io.Writer) std.Io.Writer.Error!void {
    try writer.print(
        \\gpu-batch-join v{s}
        \\Phase 3 scaffold — see PLAN.md
        \\
        \\Planned subcommands:
        \\  bench --mode single|threads|gpu
        \\
    , .{version});
}

test "version is set" {
    try std.testing.expect(version.len > 0);
}
