//
//  Backing.metal
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/12/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#include <metal_stdlib>
#include "Structs.h"
#include "Utilities.h"

using namespace metal;

vertex VertexOut backingVertex(uint vertexID [[vertex_id]]) {
    const float3 vertices[6] = {
        float3(-1.0, -1.0, 0.0),
        float3(1.0, -1.0, 0.0),
        float3(-1.0, 1.0, 0.0),
        float3(1.0, -1.0, 0.0),
        float3(1.0, 1.0, 0.0),
        float3(-1.0, 1.0, 0.0)};

    VertexOut out;
    out.position = float4(vertices[vertexID], 1.0);
    out.texCoord = vertices[vertexID].xy;
    return out;
}

fragment float4 backingFragment(VertexOut in [[stage_in]], constant BackingCircle *circles [[buffer(0)]], constant BackingUniforms &uniforms [[buffer(1)]]) {
    float aspectRatio = (uniforms.canvasSize.x / uniforms.canvasSize.y);

    // (0, 0) bottom left
    // (1, 1) top right
    float2 st = in.texCoord;
    st = (st + 1.0) / 2.0;
    st.x = st.x * aspectRatio;

    float minSdf = INFINITY;
    float smoothK = 0.04;

    for (uint i = 0; i < uniforms.circleCount; i++) {
        // get circle SDF
        BackingCircle circle = circles[i];

        float2 circleCenter = circle.center;
        circleCenter.x *= aspectRatio;

        float radiusMultiplier = mix(0.5, 0.53, circle.mergePotentialProgress);
        float circleSdf = sdCircle(st - circleCenter, circle.size.y * radiusMultiplier);

        // get strip SDF
        uint nextIndex = (i + 1) % uniforms.circleCount;
        BackingCircle nextCircle = circles[nextIndex];
        float2 nextCircleCenter = nextCircle.center;
        nextCircleCenter.x *= aspectRatio;

        if (minSdf == INFINITY) {
            minSdf = circleSdf;
        } else {
            minSdf = opSmoothUnion(minSdf, circleSdf, smoothK);
        }
    }

    if (minSdf < 0.0) {
        float totalInfluence = 0.0;
        float4 finalColor = float4(0.0);

        for (uint i = 0; i < uniforms.circleCount; i++) {
            BackingCircle circle = circles[i];

            float2 circleCenter = circle.center;
            circleCenter.x *= aspectRatio;

            float2 distance = st - circleCenter;
            float2 radiusVec = circle.size.y * 0.5;

            float2 normalizedDist = distance / radiusVec;
            float distanceSquared = dot(normalizedDist, normalizedDist);

            // Calculate the influence of this metaball
            float influence = 1.0 / (distanceSquared + 1.0);
            totalInfluence += influence;

            float4 c = circle.color;
            c.w *= circle.mergePotentialProgress;

            // Accumulate color (weighted by influence)
            finalColor += c * influence;
        }

        // Normalize the accumulated color
        finalColor /= totalInfluence;

        // Apply a threshold for the metaball effect
        float threshold = 0.5;
        if (totalInfluence > threshold) {
            return finalColor;
        } else {
            return float4(0.0);
        }
    }

    return float4(0.2, 0.2, 0.2, 0.0);
}

// fragment float4 backingFragment(VertexOut in [[stage_in]], constant BackingCircle *circles [[buffer(0)]], constant BackingUniforms &uniforms [[buffer(1)]]) {
//     float aspectRatio = (uniforms.canvasSize.x / uniforms.canvasSize.y);
//
//     // (0, 0) bottom left
//     // (1, 1) top right
//     float2 st = in.texCoord;
//     st = (st + 1.0) / 2.0;
//     st.x = st.x * aspectRatio;
//
//     float totalInfluence = 0.0;
//     float4 finalColor = float4(0.0);
//
//     for (uint i = 0; i < uniforms.circleCount; i++) {
//         BackingCircle circle = circles[i];
//
//         float2 circleCenter = circle.center;
//         circleCenter.x *= aspectRatio;
//
//         float2 distance = st - circleCenter;
//         float2 radius = circle.size.y * 0.4;
//
//         // Calculate angle for the current pixel relative to the circle center
//         float angle = atan2(distance.y, distance.x);
//
//         // Create a wavy edge effect
//         float waveAmount = 0.01;    // Adjust this to control the wave intensity
//         float waveFrequency = 8.0;  // Adjust this to control the number of waves
//         float timeScale = 0.1;      // Adjust this to control the wave speed
////        float waveOffset = sin(angle * waveFrequency + float(uniforms.time) * timeScale) * waveAmount;
//        float waveOffset = 0.0;
//
//        // Adjust the radius based on the wave
//        float2 adjustedRadiusVec = radius * (1.0 + waveOffset);
//
//        // Normalize the distance based on the adjusted ellipse's dimensions
//        float2 normalizedDist = distance / adjustedRadiusVec;
//        float distanceSquared = dot(normalizedDist, normalizedDist);
//
//        // Calculate the influence of this metaball
//        float influence = 1.0 / (distanceSquared + 1.0);
//        totalInfluence += influence;
//
//        float4 c = circle.color;
//        c.w *= circle.mergePotentialProgress;
////        c.w *= 0.9;
//
//        // Accumulate color (weighted by influence)
//        finalColor += c * influence;
//    }
//
//    // Normalize the accumulated color
//    finalColor /= totalInfluence;
//
//    // Distortion effect for opacity modulation
//    float time = float(uniforms.time) * 0.04;
//    float distortion = sin(st.x * 5.0 + time) * cos(st.y * 5.0 - time) * 0.5 + 0.5;
//
////    // Apply a smoother transition for the metaball effect
////    float threshold = 0.5;
////    float smoothness = 0.1; // Adjust this value to control the smoothness of the edge
////    float smoothStep = smoothstep(threshold - smoothness, threshold + smoothness, totalInfluence);
////
////    if (smoothStep > 0.0) {
////        float modulatedOpacity = finalColor.a * (distortion * 0.5 + 0.5);
////        finalColor.w = modulatedOpacity * smoothStep;
////        finalColor.w = max(0.0, finalColor.w - 0.3 * smoothStep);
////
////        return finalColor;
////    } else {
////        return float4(0.0);
////    }
//
//    // Apply a threshold for the metaball effect
//    float threshold = 0.5;
//    if (totalInfluence > threshold) {
//        float modulatedOpacity = finalColor.a * (distortion * 0.5 + 0.5);
//        finalColor.w = modulatedOpacity;
//        finalColor.w = max(0.0, modulatedOpacity - 0.3);
//
//        return finalColor;
//    } else {
//        return float4(0.0);
//    }
//}

// new simplified version
// fragment float4 backingFragment(VertexOut in [[stage_in]], constant BackingCircle *circles [[buffer(0)]], constant BackingUniforms &uniforms [[buffer(1)]]) {
//    float aspectRatio = (uniforms.canvasSize.x / uniforms.canvasSize.y);
//
//    // (0, 0) bottom left
//    // (1, 1) top right
//    float2 st = in.texCoord;
//    st = (st + 1.0) / 2.0;
//    st.x = st.x * aspectRatio;
//
//    float totalInfluence = 0.0;
//    float4 finalColor = float4(0.0);
//
//    for (uint i = 0; i < uniforms.circleCount; i++) {
//        BackingCircle circle = circles[i];
//
//        float2 circleCenter = circle.center;
//        circleCenter.x *= aspectRatio;
//
//        float2 distance = st - circleCenter;
//        float2 radiusVec = circle.size.y * 0.5;
//
//        float2 normalizedDist = distance / radiusVec;
//        float distanceSquared = dot(normalizedDist, normalizedDist);
//
//        // Calculate the influence of this metaball
//        float influence = 1.0 / (distanceSquared + 1.0);
//        totalInfluence += influence;

//        // Accumulate color (weighted by influence)
//        finalColor += circle.color * influence;
//    }
//
//    // Normalize the accumulated color
//    finalColor /= totalInfluence;
//
//    // Apply a threshold for the metaball effect
//    float threshold = 0.5;
//    if (totalInfluence > threshold) {
//        return finalColor;
//    } else {
//        return float4(0.0);
//    }
//}

// simplified version
// fragment float4 backingFragment(VertexOut in [[stage_in]], constant BackingCircle *circles [[buffer(0)]], constant BackingUniforms &uniforms [[buffer(1)]]) {
//    float2 pixelPos = in.texCoord;
//    float totalInfluence = 0.0;
//    float4 finalColor = float4(0.0);
//
//    for (uint i = 0; i < uniforms.circleCount; i++) {
//        BackingCircle circle = circles[i];
//
//        float2 distance = pixelPos - circle.center;
//        float2 radiusVec = circle.size * 0.5;
//
//        float2 normalizedDist = distance / radiusVec;
//        float distanceSquared = dot(normalizedDist, normalizedDist);
//
//        // Calculate the influence of this metaball
//        float influence = 1.0 / (distanceSquared + 1.0);
//        totalInfluence += influence;
//
//        // Accumulate color (weighted by influence)
//        finalColor += circle.color * influence;
//    }
//
//    // Normalize the accumulated color
//    finalColor /= totalInfluence;
//
//    // Apply a threshold for the metaball effect
//    float threshold = 0.5;
//    if (totalInfluence > threshold) {
//        return finalColor;
//    } else {
//        return float4(0.0);
//    }
//}
