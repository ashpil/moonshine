// Wrapper around zdxc that supports both compiling and creating a depfile in one action.
// Zig requires this but native zdxc/dxc CLI does not support this.

const std = @import("std");
const Io = std.Io;
const zdxc = @import("zdxc");

pub fn main(init: std.process.Init) !u8 {
    const arena = init.arena.allocator();
    const io = init.io;

    const argv = try init.minimal.args.toSlice(arena);
    if (argv.len < 4) {
        std.log.err("usage: {s} <out.spv> <out.d> <dxc args...>", .{ argv[0] });
        return 1;
    }
    const object_path = argv[1];
    const dep_path = argv[2];
    const args = try arena.alloc([]const u8, argv.len - 3);
    for (args, argv[3..]) |*a, v| a.* = v;

    const result = try zdxc.compile.compile(arena, .{
        .args = args,
        .io = io,
        .color = Io.File.stderr().supportsAnsiEscapeCodes(io) catch false,
        .compat_notes = false,
    });

    if (result.diagnostics.len != 0) {
        var stderr_writer: Io.File.Writer = .initStreaming(.stderr(), io, &.{});
        try stderr_writer.interface.writeAll(result.diagnostics);
    }
    if (result.status != .ok) return @backingInt(result.status);

    try Io.Dir.cwd().writeFile(io, .{ .sub_path = object_path, .data = result.object.? });

    // Absolute paths, so the dep file doesn't depend on us sharing a cwd with the build runner.
    // Not realpath: resolving symlinks could move paths out from under the build root.
    const cwd = try std.process.currentPathAlloc(io, arena);
    var dep_file: Io.Writer.Allocating = .init(arena);
    try dep_file.writer.writeAll("shader:");
    for (result.dependencies) |dep| {
        if (dep.missing) unreachable; // a missing include fails compilation above
        const path = try std.fs.path.resolve(arena, &.{ cwd, dep.path });
        try dep_file.writer.writeAll(" ");
        for (path) |c| {
            if (c == ' ') try dep_file.writer.writeByte('\\');
            try dep_file.writer.writeByte(c);
        }
    }
    try dep_file.writer.writeAll("\n");
    try Io.Dir.cwd().writeFile(io, .{ .sub_path = dep_path, .data = dep_file.written() });

    return 0;
}
