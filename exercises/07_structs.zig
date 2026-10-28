const std = @import("std");

const Cart = struct {
    items: u32 = 0,
    total: u32 = 0,

    fn add(self: *Cart, price: u32) void {
        self.items += 1;
        self.total += price;
    }
};

pub fn main() void {
    var cart = Cart{};
    cart.add(125);
    cart.add(320);

    std.debug.print("items: {d}\n", .{cart.items});
    std.debug.print("total: {d} cents\n", .{cart.total});
}
