//! Ledger reconciliation: gateway vs bank file matching.
const std = @import("std");

pub const version = "0.1.0-scaffold";

pub fn describe(writer: *std.Io.Writer) std.Io.Writer.Error!void {
    try writer.print(
        \\recon-matcher v{s}
        \\Phase 1 scaffold — see PLAN.md
        \\
        \\Planned subcommands:
        \\  generate   synthetic ledger CSV
        \\  match      compare ledger A vs B
        \\  bench      timed reconciliation run
        \\
    , .{version});
}

test "version is set" {
    try std.testing.expect(version.len > 0);
}
