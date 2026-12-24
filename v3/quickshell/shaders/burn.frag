#version 440

// Un aviso que se va: se quema en pixeles de derecha a izquierda y las cenizas
// suben hacia lo ya quemado. Va como `layer.effect`, solo mientras dura.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D source;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress; // 0 = entera, 1 = nada
    float cell;     // lado de cada pixel
    float seed;     // cada aviso se quema distinto
    vec2 size;
    vec4 hot;
    vec4 ember;
} ubuf;

const float SCORCH = 0.16; // cuanto antes de quemarse se empieza a tostar
const float LIFE = 0.42;   // cuanto vive una ceniza
const vec3 ASH = vec3(0.42, 0.37, 0.34);

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float blobs(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// Momento en que se quema cada celda: entre SCORCH y ~1.1.
float burnsAt(vec2 c, vec2 grid) {
    vec2 uv = (c + 0.5) / grid;
    return SCORCH + 0.60 * ((1.0 - uv.x) * 0.85 + uv.y * 0.15) + 0.24 * blobs(c * 0.16 + ubuf.seed) + 0.10 * hash(c + floor(ubuf.seed));
}

vec3 heat(float k) { // 1 = recien prendida, 0 = ceniza fria
    return k > 0.6 ? mix(ubuf.ember.rgb, ubuf.hot.rgb, (k - 0.6) / 0.4) : mix(ASH, ubuf.ember.rgb, k / 0.6);
}

void main() {
    vec2 grid = ubuf.size / ubuf.cell;
    vec2 c = floor(qt_TexCoord0 * grid);
    float now = ubuf.progress * (1.12 + LIFE);

    vec4 src = texture(source, qt_TexCoord0);
    float left = burnsAt(c, grid) - now;
    vec4 col = vec4(0.0);
    if (left > 0.0) {
        float k = 1.0 - clamp(left / SCORCH, 0.0, 1.0);
        vec3 rgb = mix(src.rgb, src.rgb * 0.35, smoothstep(0.0, 0.6, k));
        rgb = mix(rgb, heat(k) * src.a, smoothstep(0.55, 0.85, k));
        col = vec4(rgb, src.a);
    }

    // Cenizas: se busca hacia atras de que celda pudo salir la que cae aca.
    for (int i = 0; i < 24; i++) {
        float age = (float(i / 3) + 0.5) / 8.0;
        float kind = float(i % 3);
        vec2 drift = vec2(3.0 + 4.0 * kind, -(5.0 + 5.0 * kind)) * age;
        vec2 from = c - floor(drift + 0.5);
        if (from.x < 0.0 || from.y < 0.0 || from.x >= grid.x || from.y >= grid.y)
            continue;
        float h = hash(from + 7.0 + floor(ubuf.seed));
        if (h > 0.30 || floor(h / 0.10) != kind)
            continue;
        float real = (now - burnsAt(from, grid)) / LIFE;
        if (abs(real - age) > 0.0625 || texture(source, (from + 0.5) / grid).a < 0.1)
            continue;
        float a = 1.0 - smoothstep(0.45, 1.0, real);
        col = mix(col, vec4(heat(1.0 - real * 1.3 < 0.0 ? 0.0 : 1.0 - real * 1.3), 1.0), a);
    }
    fragColor = col * ubuf.qt_Opacity;
}
