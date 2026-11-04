const std = @import("std");

const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

pub fn encode(allocator: std.mem.Allocator, input: []const u8) ![]u8 {
    const groups = try std.math.divCeil(usize, input.len, 3);
    const size = try std.math.mul(usize, groups, 4);
    const output = try allocator.alloc(u8, size);

    for (0..groups) |group| {
        const bytes = input[group * 3 ..];
        const first = bytes[0];
        const second: u8 = if (bytes.len > 1) bytes[1] else 0;
        const third: u8 = if (bytes.len > 2) bytes[2] else 0;
        const i = group * 4;

        output[i] = alphabet[first >> 2];
        output[i + 1] = alphabet[((first & 0b11) << 4) | (second >> 4)];
        output[i + 2] = if (bytes.len > 1) alphabet[((second & 0b1111) << 2) | (third >> 6)] else '=';
        output[i + 3] = if (bytes.len > 2) alphabet[third & 0b111111] else '=';
    }

    return output;
}

fn alphabet_index(char: u8) !u8 {
    for (alphabet, 0..) |letter, index| {
        if (letter == char) {
            return @intCast(index);
        }
    }
    return error.InvalidBase64;
}

pub fn decode(allocator: std.mem.Allocator, input: []const u8) ![]u8 {
    if (input.len % 4 != 0) {
        return error.InvalidBase64;
    }

    const groups = input.len / 4;
    var size = groups * 3;
    if (input.len != 0 and input[input.len - 1] == '=') {
        size -= 1;
        if (input[input.len - 2] == '=') {
            size -= 1;
        }
    }

    const output = try allocator.alloc(u8, size);
    errdefer allocator.free(output);

    for (0..groups) |group| {
        const chars = input[group * 4 ..][0..4];
        const i = group * 3;
        const first = try alphabet_index(chars[0]);
        const second = try alphabet_index(chars[1]);

        output[i] = (first << 2) | (second >> 4);
        if (chars[2] == '=') {
            if (group + 1 != groups or chars[3] != '=' or (second & 0b1111) != 0) {
                return error.InvalidBase64;
            }
            break;
        }

        const third = try alphabet_index(chars[2]);
        output[i + 1] = ((second & 0b1111) << 4) | (third >> 2);
        if (chars[3] == '=') {
            if (group + 1 != groups or (third & 0b11) != 0) {
                return error.InvalidBase64;
            }
            break;
        }

        const fourth = try alphabet_index(chars[3]);
        output[i + 2] = ((third & 0b11) << 6) | fourth;
    }

    return output;
}

pub fn main() !void {
    var buffer: [128]u8 = undefined;
    var fixed = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fixed.allocator();

    const text = "hello, zig!";
    const encoded = try encode(allocator, text);
    defer allocator.free(encoded);

    const decoded = try decode(allocator, encoded);
    defer allocator.free(decoded);

    std.debug.print("text: {s}\n", .{text});
    std.debug.print("encoded: {s}\n", .{encoded});
    std.debug.print("decoded: {s}\n", .{decoded});
}
