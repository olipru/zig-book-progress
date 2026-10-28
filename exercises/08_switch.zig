const std = @import("std");

const Size = enum { small, medium, large };

fn price(size: Size) u32 {
    return switch (size) {
        .small => 225,
        .medium => 275,
        .large => 325,
    };
}

pub fn main() void {
    const sizes = [_]Size{ .small, .medium, .large };
    for (sizes) |size| {
        std.debug.print("{s}: {d} cents\n", .{ @tagName(size), price(size) });
    }
}
