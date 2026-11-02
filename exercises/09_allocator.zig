const std = @import("std");

pub fn main() !void {
    var buffer: [64]u8 = undefined;
    var fixed = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fixed.allocator();

    const word = "zig";
    const copy = try allocator.alloc(u8, word.len);
    defer allocator.free(copy);

    @memcpy(copy, word);
    copy[0] = 'Z';

    std.debug.print("word: {s}\n", .{word});
    std.debug.print("copy: {s}\n", .{copy});
}
