pub fn init(assembly: GameAssembly) !void {
    assembly.attachThread();

    try networking.init(assembly);
    try encryption.init(assembly);
    try ditherless.init(assembly);
    try various.init(assembly);
}

const networking = @import("patches/networking.zig");
const encryption = @import("patches/encryption.zig");
const ditherless = @import("patches/ditherless.zig");
const various = @import("patches/various.zig");
const GameAssembly = @import("GameAssembly.zig");
