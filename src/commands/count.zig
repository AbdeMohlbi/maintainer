const std = @import("std");
const mem = @import("std").mem;
const Command = @import("../command.zig").Command;
const commands = @import("../command.zig").commands;
const expectEqual = std.testing.expectEqual;
const endsWith = std.mem.endsWith;
const startsWith = std.mem.startsWith;

pub const count = .{
    "count",
    Command{ .version = "0.0.1", .help = "counts the number of files with the provided extension in the current tree", .run = countCommand },
};

pub fn countCommand(init: std.process.Init, args: []const [:0]const u8) !void {
    if (args.len == 2) {
        std.log.warn("none of the known options for the count command were selected\n", .{});
    }
    // if the first argument is --help
    if (std.mem.eql(u8, args[2], "--help")) {
        std.log.info("{s}\n", .{count.@"1".help});
        return;
    }
    // if the first argument is --version
    if (std.mem.eql(u8, args[2], "--version")) {
        std.log.info("version {s}\n", .{count.@"1".version});
        return;
    }
    if (args.len == 3 and isValidExtension(args[2])) {
        try countFiles(init, args[2]);
        return;
    }

    std.log.warn("none of the known options for the count command were selected\n", .{});
}

pub fn isValidExtension(
    input: []const u8,
) bool {
    const trimmed_input = std.mem.trim(u8, input, " ");
    return trimmed_input.len != 0;
}

pub fn countFiles(
    init: std.process.Init,
    extension: []const u8,
) !void {
    var i: usize = 0;
    const allocator = init.gpa;
    const io = init.io;
    const ignores = [_][]const u8{
        "build/",
        ".git/",
        ".dart_tool",
        ".widget_preview/",
    };
    var dir1 = try std.Io.Dir.cwd().openDir(io, ".", .{ .iterate = true });
    defer dir1.close(io);
    var w1 = try dir1.walk(allocator);
    defer w1.deinit();
    while (try w1.next(io)) |entry| {
        switch (entry.kind) {
            .file => {
                if (endsWith(u8, entry.path, extension) and !startsWithAny(&ignores, entry.path)) {
                    const ov = @addWithOverflow(i, 1);
                    switch (ov[1]) {
                        0 => i = i + 1,
                        else => return error.OverFlow,
                    }
                }
            },
            else => {},
        }
    }
    std.log.info("There are {d} {s} files\n", .{ i, extension });
}

pub fn startsWithAny(ignores: []const []const u8, path: []const u8) bool {
    for (ignores) |ignore| {
        if (startsWith(u8, path, ignore)) {
            return true;
        }
    }
    return false;
}
