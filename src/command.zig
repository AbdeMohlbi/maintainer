const std = @import("std");
const expectEqual = std.testing.expectEqual;
const newCommand = @import("commands/new.zig");
const new = newCommand.new;
const listCommand = @import("commands/list.zig");
const list = listCommand.list;
const releaseCommand = @import("commands/release.zig");
const release = releaseCommand.release;
const countCommand = @import("commands/count.zig");
const count = countCommand.count;

const CommandFn = *const fn (std.process.Init, []const [:0]const u8) anyerror!void;
pub const Command = struct { version: *const [5:0]u8, help: []const u8, run: CommandFn };

pub const commands = std.StaticStringMap(Command).initComptime(.{ new, list, release, count });

comptime {
    for (commands.values()) |command| {
        if (command.version.len == 0) {
            @compileError("Command version cannot be empty");
        }

        if (command.help.len == 0) {
            @compileError("Command help cannot be empty");
        }
        if (command.help.len == command.version.len) {
            @compileError("Command help and version should not be equal");
        }
    }
}

test "commands" {
    try expectEqual(4, commands.values().len);
}

test "newCommand" {
    const command = commands.get("new") orelse return error.CommandNotFound;
    try expectEqual(Command{ .version = "0.0.1", .help = "create a new random .yml file inside " ++ newCommand.pendingChangelogDir ++ " dir, which will be created if it does not exist.\n" ++ "-r option can be used as follows" ++ "new -r \"changelog entry\" \"PR link\"\n", .run = newCommand.newCommand }, command);
}

test "listCommand" {
    const command = commands.get("list") orelse return error.CommandNotFound;
    try expectEqual(Command{ .version = "0.0.1", .help = "list all the avilable commands", .run = listCommand.listCommand }, command);
}

test "countCommand" {
    const command = commands.get("count") orelse return error.CommandNotFound;
    try expectEqual(Command{ .version = "0.0.1", .help = "counts the number of files with the provided extension in the current tree", .run = countCommand.countCommand }, command);
}

test {
    _ = newCommand;
}
