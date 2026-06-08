const log = std.log.scoped(.vortex);

pub export fn DllMain(
    _: winapi.HINSTANCE,
    reason: winapi.DWORD,
    _: winapi.LPVOID,
) callconv(.winapi) winapi.BOOL {
    if (reason == 1) {
        winapi.AllocConsole();

        const assembly: GameAssembly = .{
            .base = @intFromPtr(winapi.LoadLibraryA("GameAssembly.dll")),
        };

        patches.onLoad(assembly) catch |err| {
            log.err("patches.onLoad: {t}", .{err});
        };
    }

    return .TRUE;
}

const ntdll = std.os.windows.ntdll;

const winapi = @import("winapi.zig");
const patches = @import("patches.zig");
const GameAssembly = @import("GameAssembly.zig");

const std = @import("std");
