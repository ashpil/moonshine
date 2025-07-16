const spirv = @import("std").spirv;

const input = @extern(*addrspace(.input) extern struct {
    color: @Vector(4, f32),
    texcoord: @Vector(2, f32),
}, .{
    .name = "input",
    .decoration = .{ .location = 0 },
});

const output = @extern(*addrspace(.output) @Vector(4, f32), .{
    .name = "output",
    .decoration = .{ .location = 0 },
});

const Sampler2D = @SpirvType(.{ .sampled_image = @SpirvType(.{ .image = .{
    .usage = .{ .sampled = f32 },
    .format = .unknown,
    .dim = .@"2d",
    .depth = .not_depth,
    .access = .unknown,
    .arrayed = false,
    .multisampled = false,
} }) });

const font_texture = @extern(*addrspace(.constant) Sampler2D, .{
    .name = "font_texture",
    .decoration = .{ .descriptor = .{ .set = 0, .binding = 0 } },
});

export fn main() callconv(.{ .spirv_fragment = .{} }) void {
    output.* = input.color * @as(@Vector(4, f32), @splat(spirv.imageSampleImplicitLod(font_texture, input.texcoord)[0]));
}
