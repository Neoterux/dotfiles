#version 440

// Rectangulo de esquinas continuas (superelipse) con borde fino opcional.
// Potencia 4, como `rounding_power` en Hyprland; baja a 2.8 cuando la esquina
// ocupa toda la altura, que con 4 se ve cuadrada.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    float strokeWidth;
    vec2 size;
    vec4 color;
    vec4 strokeColor;
} ubuf;

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * ubuf.size;
    float h = 0.5 * min(ubuf.size.x, ubuf.size.y);
    float r = max(min(ubuf.radius, h), 0.001);
    float n = mix(4.0, 2.8, smoothstep(0.6, 1.0, r / max(h, 0.001)));
    vec2 e = abs(p) - 0.5 * ubuf.size + r;
    vec2 q = max(e, 0.0) / r;

    // Distancia al borde: norma n dividida por su gradiente.
    float d = max(e.x, e.y) - r;
    if (q.x > 0.0 && q.y > 0.0) {
        float m = pow(pow(q.x, n) + pow(q.y, n), 1.0 / n);
        d = (m - 1.0) * r / length(pow(q / m, vec2(n - 1.0)));
    }

    // En pixeles de pantalla, para que siga nitido mientras escala.
    d /= max(fwidth(p.x), 0.0001);
    float fill = clamp(0.5 - d, 0.0, 1.0);
    float band = clamp(min(0.0, d + 0.5) - max(-ubuf.strokeWidth, d - 0.5), 0.0, 1.0);

    vec4 c = ubuf.color * fill;
    vec4 s = ubuf.strokeColor * band;
    fragColor = (s + c * (1.0 - s.a)) * ubuf.qt_Opacity;
}
