#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 area;
    vec4 pill;
    vec4 card;
    vec4 shape;
    vec4 tint;
    float cardOn;
    float blend;
};

float sdSB(vec2 p, vec2 halfSize, float r, float power) {
    float rr = min(r, min(halfSize.x, halfSize.y));
    vec2 q = abs(p) - halfSize + vec2(rr);
    if (rr <= 0.5)
        return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - rr;
    vec2 c = max(q, vec2(0.0));
    float pwr = max(power, 1.0);
    float corner = (c.x > 0.0 || c.y > 0.0) ? pow(pow(c.x, pwr) + pow(c.y, pwr), 1.0 / pwr) : 0.0;
    return corner + min(max(q.x, q.y), 0.0) - rr;
}

float smin(float a, float b, float k) {
    if (k < 0.01)
        return min(a, b);
    float h = max(k - abs(a - b), 0.0) / k;
    return min(a, b) - h * h * k * 0.25;
}

void main() {
    if (cardOn <= 0.5) {
        fragColor = vec4(0.0);
        return;
    }

    vec2 p = qt_TexCoord0 * area;
    float d = sdSB(p - card.xy, max(card.zw * 0.5, vec2(0.01)), shape.y, shape.z);
    if (blend > 0.01) {
        float dp = sdSB(p - vec2(pill.x, pill.y - 0.75), max(pill.zw * 0.5, vec2(0.01)), 1e5, shape.w);
        d = smin(dp, d, blend);
    }

    float aa = clamp(0.5 * fwidth(d), 0.25, 0.75);
    float body = 1.0 - smoothstep(-aa, aa, d);
    if (body <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    fragColor = vec4(tint.rgb * body, body) * qt_Opacity;
}
