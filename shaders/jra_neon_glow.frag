#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec4 uColor;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 centered = uv - vec2(0.5);
  float radius = length(centered);
  float pulse = 0.5 + 0.5 * sin(uTime * 1.7);
  float edge = 1.0 - smoothstep(0.12, 0.78, radius);
  float ring = exp(-abs(radius - (0.32 + pulse * 0.025)) * 34.0);
  float alpha = clamp((edge * 0.12 + ring * 0.13) * uColor.a, 0.0, 0.22);
  fragColor = vec4(uColor.rgb, alpha);
}
