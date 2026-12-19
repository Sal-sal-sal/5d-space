#language slang 2026
import kitty_custom_shader_types;

static const bool MONO = false;

public float4 fragment_main(float4 scene, KittyTextures t, KittyCustomShaderData d) {
    float4 src = t.backbuffer.Sample(t.pos);
    float4 area = d.central_area;
    if (any(t.pos < area.xy) || any(t.pos > area.xy + area.zw)) return src;

    float4 pane = d.active_window_geometry;
    bool active = all(t.pos >= pane.xy) && all(t.pos <= pane.xy + pane.zw);
    float3 base = active ? d.active_window_background.rgb : d.background.rgb;
    float delta = min(length(src.rgb - base), length(src.rgb - base * src.a));
    float paper = 1.0 - smoothstep(0.0015, 0.008, delta);
    if (paper <= 0.0) return src;

    float2 halfPixel = 0.5 / float2(d.viewport_size_pixels);
    float2 mask = clamp(t.pos * 0.125, halfPixel, max(halfPixel, 0.125 - halfPixel));
    float quiet = smoothstep(0.0, 0.14, t.b.Sample(mask).r);
    float3 light = scene.rgb;
    float peak = max(light.r, max(light.g, light.b));
    float exposure = (1.0 - 0.55 * quiet) / (1.0 + 16.0 * peak * quiet);
    // Desaturate the paper as well as the light, while keeping syntax colors.
    float3 background = MONO ? float3(dot(src.rgb, float3(0.2126, 0.7152, 0.0722))) : src.rgb;
    float3 tinted = background + src.a * light * exposure;
    return float4(lerp(src.rgb, saturate(tinted), paper), src.a);
}
