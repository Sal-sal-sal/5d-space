#language slang 2026
import kitty_custom_shader_types;

static const float SPREAD = 1.0;
static const float TAU = 6.283185307;
static const bool SEPARATE_COMPOSITOR = false;
static const float INTERVALS = 16.0;

float hash_cell(float2 cell) {
    float3 p = frac(cell.xyx * float3(0.1031, 0.11369, 0.13787));
    p += dot(p, p.yzx + 19.19);
    return frac((p.x + p.y) * p.z);
}

float noise(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 w = f * f * f * (f * (f * 6.0 - 15.0) + 6.5);
    float a = lerp(hash_cell(i), hash_cell(i + float2(1, 0)), w.x);
    float b = lerp(hash_cell(i + float2(0, 1)), hash_cell(i + 1.0), w.x);
    return lerp(a, b, w.y);
}

float gaussian(float2 point, float2 center, float2 sigma) {
    float2 offset = (point - center) / sigma;
    return exp(-0.5 * dot(offset, offset));
}

// Two drifting ridges, with smaller rotated octaves breaking up their edges.
float3 terrain(float2 uv, float phase, float aspect) {
    float2 drift = float2(cos(phase), sin(phase));
    float2 point = (uv - 0.5) * float2(clamp(aspect, 0.75, 2.5), 1.0);
    float2 warped = point * 2.8 + drift * 0.62;
    float bend = noise(warped) - 0.5;
    float2 diagonal = float2(point.x + point.y, point.x - point.y);
    float boulders = noise(diagonal * 2.7 - drift * 0.58 + 3.7 * bend);
    float ripples = noise(6.5 * point + drift.yx + 0.67 * boulders);
    float2 p = uv + float2(0.035 * boulders, 0.090 * bend + 0.012 * ripples);
    float crest = 0.19 + 0.53 * p.x + 0.13 * sin(6.25 * p.x - phase + 2.0);
    float swell = 0.12 + 0.33 * p.x + 0.095 * sin(8.0 * p.x + phase);
    float extra = clamp(SPREAD, 0.5, 2.5) - 1.0;
    float2 spreadScale = 1.0 + extra * float2(0.28, 0.42);
    crest += extra * (0.30 - 0.19 * p.x);
    swell += extra * (0.06 - 0.09 * p.x);
    float ridge = gaussian(p, float2(0.69, crest), float2(0.46, 0.155) * spreadScale);
    float shelf = gaussian(p, float2(0.48, swell), float2(0.41, 0.150) * spreadScale);
    float summit = gaussian(p, float2(0.80, 0.72) + 0.07 * drift, float2(0.12, 0.11));
    float basin = gaussian(p, float2(0.49, 0.45) + 0.07 * drift.yx, float2(0.105, 0.12));
    float elevation = 0.58 * ridge + 0.37 * shelf + 0.22 * summit - 0.21 * basin;
    elevation += 0.23 * bend + 0.047 * boulders + 0.010 * ripples;
    return float3(elevation, ridge, shelf);
}

float3 contours(float level, float2 uv, float phase, float3 tint) {
    float spacing = max(length(float2(ddx(level), ddy(level))), 0.0001);
    float pixels = abs(frac(level + 0.5) - 0.5) / spacing;
    float major = 1.0 - step(0.5, frac(floor(level + 0.5) * 0.25) * 4.0);
    float fade = 1.0 - smoothstep(0.15, 0.42, spacing);
    float core = 1.0 - smoothstep(0.10 + 0.46 * major, 1.14 + 0.58 * major, pixels);
    float aura = exp(-0.135 * pixels * pixels);
    float gleam = 0.5 + 0.5 * cos(phase * 2.0 - uv.x * 6.8 + uv.y * 3.0);
    float accent = major * gleam * gleam;
    float3 lit = lerp(tint, float3(0.23, 0.34, 0.24), 0.64 * accent);
    return fade * lit * (core * (0.48 + 0.44 * major) + 0.090 * aura);
}

public float4 fragment_main(float4 color, KittyTextures t, KittyCustomShaderData d) {
    float4 area = d.central_area;
    float2 uv = (t.pos - area.xy) / max(area.zw, float2(0.0001));
    float2 size = max(float2(d.viewport_size_pixels) * area.zw, float2(1.0));
    float phase = d.wrapped_time(48u) * (TAU / 48.0);
    float3 field = terrain(uv, phase, size.x / size.y);
    float height = field.x;
    float3 blue = float3(0.018, 0.074, 0.197);
    float3 mint = float3(0.033, 0.214, 0.144);
    float3 tint = lerp(blue, mint, smoothstep(0.05, 0.72, field.y - 0.2 * field.z));
    float3 lines = contours(height * INTERVALS, uv, phase, tint);
    float3 glow = float3(0.006, 0.027, 0.095) * field.z + float3(0.002, 0.072, 0.042) * field.y;
    float crest = smoothstep(0.36, 0.88, height);
    float3 light = glow + tint * crest * 0.31 + lines * smoothstep(-0.08, 0.30, height);
    float gray = dot(light, float3(0.2126, 0.7152, 0.0722));
    light = float3(gray, gray, gray);
    float focus = 0.25 + 0.75 * smoothstep(0.05, 0.81, uv.x + 0.14 * (1.0 - uv.y));
    focus += (1.0 - focus) * 0.34 * clamp(SPREAD - 1.0, 0.0, 1.5);
    if (SEPARATE_COMPOSITOR) return float4(focus * light, 1.0);
    if (any(uv < 0.0) || any(uv > 1.0)) return color;
    float3 base = d.background.rgb;
    float delta = min(length(color.rgb - base), length(color.rgb - base * color.a));
    float paper = 1.0 - smoothstep(0.0015, 0.008, delta);
    return float4(saturate(color.rgb + paper * color.a * focus * light), color.a);
}
