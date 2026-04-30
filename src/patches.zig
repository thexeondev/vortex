pub fn init(assembly: GameAssembly) !void {
    assembly.attachThread();

    try networking.init(assembly);
    try encryption.init(assembly);
}

const networking = @import("patches/networking.zig");
const encryption = @import("patches/encryption.zig");
const GameAssembly = @import("GameAssembly.zig");
