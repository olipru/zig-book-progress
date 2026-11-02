const std = @import("std");

pub fn main() void {
    const byte: u8 = 0b10110010;
    const high = byte >> 4;
    const low = byte & 0b1111;

    std.debug.print("byte: {b:0>8}\n", .{byte});
    std.debug.print("high: {b:0>4}\n", .{high});
    std.debug.print("low: {b:0>4}\n", .{low});
    std.debug.print("joined: {b:0>8}\n", .{(high << 4) | low});
}
