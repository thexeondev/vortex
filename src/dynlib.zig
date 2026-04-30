const log = std.log.scoped(.vortex);

fn start() void {
    const base = waitGameAssembly();
    winapi.AllocConsole();

    interceptor.disableMemoryProtection() catch |err| {
        log.err("disableMemoryProtection: {t}", .{err});
        return;
    };

    patches.init(.{ .base = base }) catch |err| {
        log.err("patches.init: {t}", .{err});
        return;
    };

    log.info("successfully initialized", .{});
}

fn waitGameAssembly() usize {
    const assembly_poll_delay: winapi.LARGE_INTEGER = @divTrunc((-50 * std.time.ns_per_ms), 100);
    const init_delay: winapi.LARGE_INTEGER = @divTrunc((-2000 * std.time.ns_per_ms), 100);

    const module = module: while (true) : (_ = ntdll.NtDelayExecution(.FALSE, &assembly_poll_delay)) {
        break :module winapi.GetModuleHandleA("GameAssembly.dll") orelse continue;
    };

    _ = ntdll.NtDelayExecution(.FALSE, &init_delay);
    return @intFromPtr(module);
}

pub export fn DllMain(
    _: winapi.HINSTANCE,
    reason: winapi.DWORD,
    _: winapi.LPVOID,
) callconv(.winapi) winapi.BOOL {
    if (reason == 1) {
        const thread = std.Thread.spawn(.{}, start, .{}) catch unreachable;
        thread.detach();
    }

    return .TRUE;
}

const ntdll = std.os.windows.ntdll;

const interceptor = @import("interceptor.zig");
const patches = @import("patches.zig");
const winapi = @import("winapi.zig");
const std = @import("std");
