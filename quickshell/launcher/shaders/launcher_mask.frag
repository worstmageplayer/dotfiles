#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 area;
    vec4 pill;
    vec4 card;
    vec4 sel;
    vec4 shape;
    vec4 f0;
    vec4 f1;
    vec4 f2;
    vec4 f3;
    vec4 f4;
    vec4 f5;
    vec4 f6;
    vec4 f7;
    vec4 fr0;
    vec4 fr1;
    vec4 ff0;
    vec4 ff1;
    vec4 tint;
    float pillOn;
    float cardOn;
    float selOn;
    float blend;
    float fallN;
    float bodyLevel;
    float selLevel;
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

float dPill(vec2 p) {
    return sdSB(p - pill.xy, max(pill.zw * 0.5, vec2(0.01)), 1e5, shape.w);
}

float dCard(vec2 p) {
    return sdSB(p - card.xy, max(card.zw * 0.5, vec2(0.01)), shape.y, shape.z);
}

vec4 fallBox(int i) {
    if (i == 0) return f0;
    if (i == 1) return f1;
    if (i == 2) return f2;
    if (i == 3) return f3;
    if (i == 4) return f4;
    if (i == 5) return f5;
    if (i == 6) return f6;
    return f7;
}

float fallRot(int i) {
    return i < 4 ? fr0[i] : fr1[i - 4];
}

float fallFade(int i) {
    return i < 4 ? ff0[i] : ff1[i - 4];
}

float dFall(vec2 p, int i) {
    vec4 b = fallBox(i);
    float a = fallRot(i);
    float c = cos(a);
    float s = sin(a);
    vec2 d = p - b.xy;
    vec2 r = vec2(c * d.x + s * d.y, -s * d.x + c * d.y);
    return sdSB(r, max(b.zw * 0.5, vec2(0.01)), shape.y, shape.z);
}

void main() {
    vec2 p = qt_TexCoord0 * area;

    float dCardVal = cardOn > 0.5 ? dCard(p) : 1e9;
    float dMain = pillOn > 0.5 ? dPill(p) : 1e9;
    if (cardOn > 0.5) {
        float pw = max(pill.w, 1.0);
        float k = blend * smoothstep(pill.y - pw * 0.25, pill.y + pw * 0.5, p.y);
        dMain = smin(dMain, dCardVal, k);
    }

    float aaMain = clamp(0.5 * fwidth(dMain), 0.25, 0.75);
    float bodyMain = 1.0 - smoothstep(-aaMain, aaMain, dMain);
    float aMain = bodyMain * bodyLevel;

    float ds = max(sdSB(p - sel.xy, max(sel.zw * 0.5, vec2(0.5)), 1e5, shape.w), dCardVal + 3.0);
    float aas = clamp(0.5 * fwidth(ds), 0.25, 0.75);

    float aFall = 0.0;
    int n = int(fallN + 0.5);
    for (int i = 0; i < 8; i++) {
        if (i >= n)
            break;
        float di = dFall(p, i);
        float aai = clamp(0.5 * fwidth(di), 0.25, 0.75);
        float bi = 1.0 - smoothstep(-aai, aai, di);
        aFall = max(aFall, bi * bodyLevel * fallFade(i));
    }

    float a = max(aMain, aFall);
    if (a <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    if (selOn > 0.001 && cardOn > 0.5 && bodyMain > 0.0) {
        float sa = (1.0 - smoothstep(-aas, aas, ds)) * selOn;
        a = max(a, mix(aMain, selLevel, sa * bodyMain));
    }

    fragColor = vec4(tint.rgb * a, a) * qt_Opacity;
}
