const log = std.log.scoped(.@"vortex::sec_engine");

var game_assembly_instance: GameAssembly = undefined;

pub fn onLoad(assembly: GameAssembly) !void {
    game_assembly_instance = assembly;
    if (assembly.optionalOffset(.config_is_load_mhy_base)) |address|
        try interceptor.replace(address, isLoadMHYBase);
}

fn isLoadMHYBase() callconv(.c) bool {
    log.info("isLoadMHYBase -> false", .{});
    patches.init(game_assembly_instance) catch |err| {
        log.err("patches.init: {t}", .{err});
    };
    return false;
}

const interceptor = @import("../interceptor.zig");
const GameAssembly = @import("../GameAssembly.zig");
const patches = @import("../patches.zig");

const std = @import("std");
