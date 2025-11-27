//
//  Utilities.metal
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/14/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#include <metal_stdlib>
using namespace metal;

// https://github.com/glslify/glsl-easings
float sineIn(float t) {
    return sin((t - 1.0) * M_PI_F / 2.0) + 1.0;
}

float sineOut(float t) {
    return sin(t * M_PI_F / 2.0);
}

float sineInOut(float t) {
    return -0.5 * (cos(M_PI_F * t) - 1.0);
}

float sdCircle(float2 p, float r) {
    return length(p) - r;
}

// float sdOrientedBox(float2 p, float2 a, float2 b, float th) {
//     float l = length(b - a);
//     float2 d = (b - a) / l;
//     float2 q = (p - (a + b) * 0.5);
//     q = float2(dot(float2(d.x, -d.y), q), dot(float2(d.y, d.x), q));
//     q = abs(q) - float2(l, th) * 0.5;
//     return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
// }

float sdOrientedBox(float2 p, float2 a, float2 b, float th) {
    float l = length(b - a);
    float2 d = (b - a) / l;
    float2 q = (p - (a + b) * 0.5);
    q = float2x2(d.x, -d.y, d.y, d.x) * q;
    q = abs(q) - float2(l, th) * 0.5;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
}

float sdSegment(float2 p, float2 a, float2 b) {
    float2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h);
}

float opSmoothUnion(float d1, float d2, float k) {
    float h = clamp(0.5 + 0.5 * (d2 - d1) / k, 0.0, 1.0);
    return mix(d2, d1, h) - k * h * (1.0 - h);
}

float opSmoothSubtraction(float d1, float d2, float k) {
    float h = clamp(0.5 - 0.5 * (d2 + d1) / k, 0.0, 1.0);
    return mix(d2, -d1, h) + k * h * (1.0 - h);
}

float opSmoothIntersection(float d1, float d2, float k) {
    float h = clamp(0.5 - 0.5 * (d2 - d1) / k, 0.0, 1.0);
    return mix(d2, d1, h) + k * h * (1.0 - h);
}
