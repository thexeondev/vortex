const log = std.log.scoped(.@"vortex::encryption");

var game_assembly_instance: GameAssembly = undefined;

pub fn init(assembly: GameAssembly) !void {
    for (assembly.offsetGroup(.sdk_rsa_keys)) |rsa_key| {
        const string: **const String = @ptrFromInt(rsa_key);
        string.* = assembly.ptrToStringAnsi(@embedFile("sdk_public_key.xml"));
    }

    var d: [39]u16 = @splat(0);
    for ([_]u16{ 27818, 40348, 47410, 27936, 51394, 33172, 51987, 8709, 44748, 23705, 45753, 21092, 57054, 52661, 369, 62630, 11725, 7496, 36921, 28271, 34880, 52645, 31515, 18214, 3108, 2077, 13490, 25459, 58590, 47504, 15163, 8951, 44748, 23705, 45753, 29284, 57054, 52661 }, 0..d.len - 1) |v, i| {
        const b: i16 = @bitCast(@as(u16, @truncate(@subWithOverflow(((i + ((i >> 31) >> 29)) & 0xF8), i).@"0")));
        d[i] = @byteSwap(v >> @as(u4, @intCast(@mod(-11 - b, 16))) | v << @as(u4, @intCast(@mod(b + 11, 16))));
    }

    @as(**const String, @ptrFromInt(assembly.offset(.crypto_str))).* = assembly.ptrToStringAnsi(@ptrCast(&d));

    game_assembly_instance = assembly;
    try interceptor.replace(assembly.offset(.get_device_fp), getDeviceFpReplacement);

    ensureRsaKey(assembly);
}

fn ensureRsaKey(assembly: GameAssembly) void {
    const rsaCreate: *const fn () callconv(.c) *anyopaque = @ptrFromInt(assembly.offset(.rsa_create));
    const rsaFromXmlString: *const fn (
        *anyopaque,
        *const String,
    ) callconv(.c) void = @ptrFromInt(assembly.offset(.rsa_from_xml_string));

    const rsa = rsaCreate();
    rsaFromXmlString(rsa, assembly.ptrToStringAnsi(@embedFile("server_public_key.xml")));

    assembly.setServerPublicKey(rsa);
}

pub fn getDeviceFpReplacement(mgr: *anyopaque) callconv(.c) *const String {
    _ = mgr;

    ensureRsaKey(game_assembly_instance);
    return game_assembly_instance.ptrToStringAnsi("Fapper");
}

const String = GameAssembly.String;
const ByteArray = GameAssembly.ByteArray;

const interceptor = @import("../interceptor.zig");
const GameAssembly = @import("../GameAssembly.zig");

const std = @import("std");
