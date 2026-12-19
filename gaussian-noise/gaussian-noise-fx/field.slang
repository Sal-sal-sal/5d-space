#language slang 2026
import kitty_custom_shader_types;

static const int STYLE = 0; // 0: contours, 1: silk, 2: mist
static const float SPREAD = 1.0;
static const bool MIST = STYLE == 2;
static const bool MONO = false;
static const float TAU = 6.283185307;
static const uint PERIOD = 80u;

float bell(float x) {
    return exp(-0.5 * x * x);
}

// A fixed realization of low-frequency noise. Gaussian filtering attenuates
// each spatial frequency before summation. No cells, seams or per-frame seeds.
float band(float2 p, float sigma, float4 fx, float4 fy, float4 offset) {
    float4 weights = exp(-0.5 * sigma * sigma * (fx * fx + fy * fy));
    return dot(weights, sin(p.x * fx + p.y * fy + offset));
}

float filtered_noise(float2 p, float sigma) {
    float low = band(p, sigma, float4(2.3, -3.6, 4.9, 1.1), float4(3.7, 2.1, 2.8, -5.4),
                     float4(1.8, 0.5, 4.8, 2.9));
    float high = band(p, sigma, float4(6.6, -4.3, 8.1, 3.2), float4(-2.0, 6.4, 4.7, 9.2),
                      float4(0.1, 3.7, 1.2, 5.8));
    return 0.42 * (low + high);
}

float3 relief(float2 uv, float aspect, float phase) {
    float2 orbit = float2(cos(phase), sin(phase));
    float2 p = (uv - 0.5) * float2(clamp(aspect, 0.75, 2.35), 1.0);
    float sigma = MIST ? 0.23 : (STYLE == 1 ? 0.18 : 0.145);
    float swell = filtered_noise(p * 1.24 + 0.085 * orbit, sigma);
    float current = filtered_noise(p.yx * 1.59 - 0.075 * orbit.yx + 3.8, sigma);
    float x = uv.x + 0.042 * swell;
    float y = uv.y - 0.052 * current;
    float path = 0.18 + 0.58 * x + 0.098 * sin(7.6 * x + 0.52 * orbit.x + 1.35);
    float width = 0.14 + 0.032 * cos(10.5 * x - 0.3 * orbit.y) + (MIST ? 0.038 : 0.0);
    float shoulder = 0.055 + 0.54 * x + 0.1 * sin(6.5 * x - 0.55 * orbit.y);
    // Lift the upper ridge more on the left, keeping a low wave in view.
    float extra = clamp(SPREAD, 0.5, 2.5) - 1.0;
    float2 spreadScale = 1.0 + extra * float2(0.28, 0.42);
    path += extra * (0.30 - 0.19 * x);
    shoulder += extra * (0.06 - 0.09 * x);
    float2 a = float2(x - 0.72, y - path) / (float2(0.49, width) * spreadScale);
    float2 b = float2(x - 0.47, y - shoulder) / (float2(0.39, MIST ? 0.15 : 0.115) * spreadScale);
    float ridge = exp(-0.5 * dot(a, a));
    float shelf = exp(-0.5 * dot(b, b));
    float hollow = bell((x - 0.605 - 0.04 * orbit.y) / 0.138) * bell((y - 0.45) / 0.12);
    float level = 0.78 * ridge + 0.46 * shelf - 0.31 * hollow + 0.145 * swell + 0.055 * current;
    return float3(level, ridge, shelf);
}

// Rounded, asymmetric ribbons follow the same hills as the contour map.
float3 silk(float3 field, float3 tint, float3 wash) {
    float angle = TAU * (5.4 * field.x + 0.24 * field.z);
    float folds = 0.5 + 0.5 * cos(angle + 0.54 * sin(angle));
    float sheen = exp(4.0 * (cos(angle + 0.65) - 1.0));
    float visibility = smoothstep(-0.16, 0.66, field.x);
    float3 highlight = lerp(tint, float3(0.25, 0.36, 0.32), 0.43);
    return wash * (0.54 + 0.68 * folds) + highlight * (0.045 + 0.36 * visibility) * sheen;
}

// Convert distance to an isoline into screen pixels. A Gaussian stroke and
// a broader halo keep the lines smooth at Retina and standard resolutions.
float contour(float level, float scale) {
    float spacing = length(float2(ddx(level), ddy(level)));
    float nearest = floor(level + 0.5);
    float major = 1.0 - step(0.5, abs(nearest - 4.0 * round(nearest / 4.0)));
    float distance = (level - nearest) / max(0.0001, spacing);
    float stroke = bell(distance / (scale * (0.75 + major * 0.38)));
    float halo = bell(distance / (scale * 3.3));
    float fade = smoothstep(0.0001, 0.0018, spacing) * (1.0 - smoothstep(0.12, 0.34, spacing));
    float support = 1.0 - smoothstep(0.30, 0.50, abs(level - nearest));
    return support * fade * (0.58 + 0.42 * major) * (stroke + 0.15 * halo);
}

public float4 fragment_main(float4 color, KittyTextures t, KittyCustomShaderData d) {
    float4 area = d.central_area;
    float2 size = max(float2(d.viewport_size_pixels) * area.zw, float2(1.0));
    float2 uv = (t.pos - area.xy) / max(area.zw, float2(0.0001));
    float phase = TAU * d.wrapped_time(PERIOD) / float(PERIOD);
    float3 field = relief(uv, size.x / size.y, phase);
    float ridge = field.y;
    float shelf = field.z;
    float intensity = smoothstep(-0.18, 1.04, field.x);
    float scale = clamp(min(size.x, size.y) / 900.0, 0.8, 2.2);
    float lines = STYLE == 0 ? contour(11.0 * field.x + 0.34, scale) : 0.0;
    float focus = 0.36 + 0.64 * smoothstep(0.06, 0.82, uv.x + 0.23 * (1.0 - uv.y));
    focus += (1.0 - focus) * 0.34 * clamp(SPREAD - 1.0, 0.0, 1.5);
    float3 blue = float3(0.014, 0.080, 0.215);
    float3 mint = float3(0.021, 0.202, 0.156);
    float3 tint = lerp(blue, mint, smoothstep(0.13, 0.95, ridge - 0.45 * shelf));
    float3 underglow = float3(0.028, 0.019, 0.095) * shelf + float3(0.002, 0.034, 0.026) * ridge;
    float3 wash = underglow + tint * (MIST ? 0.64 : 0.38) * intensity;
    float3 edge = lerp(tint, float3(0.21, 0.32, 0.29), 0.34 + 0.25 * intensity);
    float3 light = wash + edge * lines * (0.29 + 0.57 * intensity);
    if (STYLE == 1) light = silk(field, tint, wash);
    if (MONO) {
        float gray = dot(light, float3(0.2126, 0.7152, 0.0722));
        light = float3(gray);
    }
    return float4(focus * light, 1.0);
}
