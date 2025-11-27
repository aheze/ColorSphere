//
//  Shaders.metal
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/9/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#include <metal_stdlib>
#include "Structs.h"
#include "NewColors.h"

using namespace metal;

vertex VertexOut vertexShader(uint vertexID [[vertex_id]]) {
    const float3 vertices[6] = {
        float3(-1.0, -1.0, 0.0),
        float3(1.0, -1.0, 0.0),
        float3(-1.0, 1.0, 0.0),
        float3(1.0, -1.0, 0.0),
        float3(1.0, 1.0, 0.0),
        float3(-1.0, 1.0, 0.0)};

    VertexOut out;
    out.position = float4(vertices[vertexID], 1.0);
    out.texCoord = (vertices[vertexID].xy + 1.0) * 0.5;
    return out;
}

fragment float4 fragmentShader(VertexOut in [[stage_in]],
                               constant Uniforms& uniforms [[buffer(0)]]) {
    float2 st = in.texCoord;
    float2 center(0.5, 0.5);
    float radius = 0.5;

    float2 toCenter = st - center;

    // Calculate 3D sphere coordinates
    float x = toCenter.x / radius;
    float y = toCenter.y / radius;
    float z = sqrt(1.0 - x * x - y * y);

    // Rotate around x-axis
    float cosX = cos(uniforms.uRotationX);
    float sinX = sin(uniforms.uRotationX);
    float newY = y * cosX - z * sinX;
    float newZ = y * sinX + z * cosX;

    // Rotate around y-axis
    float cosY = cos(uniforms.uRotationY);
    float sinY = sin(uniforms.uRotationY);
    float finalX = x * cosY + newZ * sinY;
    float finalZ = -x * sinY + newZ * cosY;

    // Calculate color parameters
    float h = (atan2(finalX, finalZ) + M_PI_F) / (2.0 * M_PI_F);
    float s = length(float2(finalX, finalZ));
    float l = (newY + 1.0) * 0.5;

    float3 rgb = okhsl_to_srgb(float3(h, s, l));
    rgb = srgb_transfer_function(rgb);

    return float4(rgb, 1.0);
//    return float4(0.0);
}
