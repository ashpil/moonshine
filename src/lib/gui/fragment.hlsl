[[vk::combinedImageSampler]] [[vk::binding(0, 0)]] Texture2D<float> fontTexture;
[[vk::combinedImageSampler]] [[vk::binding(0, 0)]] SamplerState fontSampler;

struct FragmentInput {
    [[vk::location(0)]] float4 color : COLOR0;
    [[vk::location(1)]] float2 uv : TEXCOORD0;
};

float4 main(FragmentInput input) : SV_Target0 {
    return input.color * fontTexture.Sample(fontSampler, input.uv);
}
