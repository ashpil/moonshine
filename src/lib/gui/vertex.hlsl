struct PushConsts {
    float2 scale;
    float2 translate;
};
[[vk::push_constant]] PushConsts pushConsts;

struct VertexInput {
    [[vk::location(0)]] float2 pos : POSITION;
    [[vk::location(1)]] float2 uv : TEXCOORD0;
    [[vk::location(2)]] float4 color : COLOR0;
};

struct VertexOutput {
    float4 position : SV_Position;
    [[vk::location(0)]] float4 color : COLOR0;
    [[vk::location(1)]] float2 uv : TEXCOORD0;
};

VertexOutput main(VertexInput input) {
    VertexOutput output;
    output.position = float4(input.pos * pushConsts.scale + pushConsts.translate, 0.0, 1.0);
    output.color = input.color;
    output.uv = input.uv;
    return output;
}
