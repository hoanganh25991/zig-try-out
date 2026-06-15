//! Tick replay and OHLCV candle aggregation.
const std = @import("std");

pub const version = "0.1.0-scaffold";

pub fn describe(writer: *std.Io.Writer) std.Io.Writer.Error!void {
    try writer.print(
        \\market-engine v{s}
        \\Phase 2 scaffold — see PLAN.md
        \\
        \\Planned subcommands:
        \\  generate   synthetic tick CSV
        \\  replay     build candles from ticks
        \\  bench      timed aggregation run
        \\
    , .{version});
}

test "version is set" {
    try std.testing.expect(version.len > 0);
}
