const spirv = @import("std").spirv;

const attributes = struct {
    const position_in = @extern(*addrspace(.input) @Vector(2, f32), .{
        .name = "position_in",
        .decoration = .{ .location = 0 },
    }); // zig doesn't allow `position` as an extern name as it matches on it for spir-v builtin position :/

    const texcoord = @extern(*addrspace(.input) @Vector(2, f32), .{
        .name = "texcoord",
        .decoration = .{ .location = 1 },
    });

    const color = @extern(*addrspace(.input) @Vector(4, f32), .{
        .name = "color",
        .decoration = .{ .location = 2 },
    });
};

extern var push_constants: extern struct {
    scale: @Vector(2, f32),
    translate: @Vector(2, f32),
} addrspace(.push_constant);

const out = @extern(*addrspace(.output) extern struct {
    color: @Vector(4, f32),
    texcoord: @Vector(2, f32),
}, .{
    .name = "out",
    .decoration = .{ .location = 0 },
});

export fn main() callconv(.spirv_vertex) void {
    const transformed = attributes.position_in.* * push_constants.scale + push_constants.translate;

    spirv.position_out.* = .{ transformed[0], transformed[1], 0.0, 1.0 };

    out.* = .{
        .color = attributes.color.*,
        .texcoord = attributes.texcoord.*,
    };
}
