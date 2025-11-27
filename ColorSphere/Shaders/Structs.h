//
//  Structs.h
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#ifndef Structs_h
#define Structs_h

// MARK: - Backing

struct VertexOut {
    float4 position [[position]];
    float2 texCoord;
};

struct BackingCircle {
    float2 center;
    float2 size;
    float4 color;
    float uRotationX;
    float uRotationY;
    float mergePotentialProgress;
    float mergeActiveProgress;
    float timeAtMergeActiveStart;
    bool isMergeSource;
    float2 mergeFinalCenter;
    float2 mergeFinalSize;
};

struct BackingUniforms {
    float time;
    uint circleCount;
    float2 canvasSize;
};

// MARK: - Sphere
struct InstanceConstants {
    metal::float4x4 modelViewProjectionMatrix;
    metal::float4x4 normalMatrix;
    float4 color;
};

struct BackgroundVertex {
    float4 position [[position]];
    float2 texCoord;
};

struct VertexIn {
    float3 position [[attribute(0)]];
    float3 normal [[attribute(1)]];
};

struct Uniforms {
    float uRotationX;
    float uRotationY;
};

#endif /* Structs_h */
