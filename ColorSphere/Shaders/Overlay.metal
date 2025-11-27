//
//  Overlay.metal
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/13/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#include <metal_stdlib>
#include "Structs.h"
#include "NewColors.h"
#include "Utilities.h"

using namespace metal;

vertex VertexOut overlayVertex(uint vertexID [[vertex_id]]) {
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

fragment float4 overlayFragment(VertexOut in [[stage_in]], constant BackingCircle *circles [[buffer(0)]], constant BackingUniforms &uniforms [[buffer(1)]]) {
    float aspectRatio = (uniforms.canvasSize.x / uniforms.canvasSize.y);

    // (0, 0) bottom left
    // (1, 1) top right
    float2 st = in.texCoord;
    st = (st + 1.0) / 2.0;
    st.x = st.x * aspectRatio;

    float minSdf = INFINITY;
    float morphFactor = 1.5;

    for (uint i = 0; i < uniforms.circleCount; i++) {
        // get circle SDF
        BackingCircle circle = circles[i];
        float mergeActiveProgressMorph = sineInOut(min(1.0, circle.mergeActiveProgress * morphFactor));

        float2 circleCenter = circle.center;
        circleCenter.x *= aspectRatio;
        float2 circleCenterFinal = circle.mergeFinalCenter;
        circleCenterFinal.x *= aspectRatio;
        circleCenter = mix(circleCenter, circleCenterFinal, mergeActiveProgressMorph);

        float2 circleSize = circle.size;
        circleSize = mix(circleSize, circle.mergeFinalSize, mergeActiveProgressMorph);

        // shrink the circle a bit at the end
        float circleRadius = circleSize.y / 2.0;
        float thresholdA = 0.65;
        float thresholdB = 0.9;
        if (circle.mergeActiveProgress > thresholdA) {
            float percent = (circle.mergeActiveProgress - thresholdA) / (thresholdB - thresholdA);
            percent = min(percent, 1.0);
            circleRadius = mix(circleRadius, circleRadius * 0.97, percent);
        }

        float circleSdf = sdCircle(st - circleCenter, circleRadius);

        // get strip SDF
        uint nextIndex = (i + 1) % uniforms.circleCount;
        BackingCircle nextCircle = circles[nextIndex];
        float2 nextCircleCenter = nextCircle.center;
        nextCircleCenter.x *= aspectRatio;

        if (minSdf == INFINITY) {
            minSdf = circleSdf;
        } else {
            float smoothing = mix(0.08, 0.02, circle.mergeActiveProgress);
            minSdf = opSmoothUnion(minSdf, circleSdf, smoothing);
        }
    }

    if (minSdf < 0.0) {
        float totalInfluence = 0.0;
        float4 finalColor = float4(0.0);

        for (uint i = 0; i < uniforms.circleCount; i++) {
            BackingCircle circle = circles[i];
            float mergeActiveProgressMorph = sineInOut(min(1.0, circle.mergeActiveProgress * morphFactor));

            float2 circleCenter = circle.center;
            circleCenter.x *= aspectRatio;
            float2 circleCenterFinal = circle.mergeFinalCenter;
            circleCenterFinal.x *= aspectRatio;
            circleCenter = mix(circleCenter, circleCenterFinal, mergeActiveProgressMorph);

            float2 circleSize = circle.size;
            circleSize = mix(circleSize, circle.mergeFinalSize, mergeActiveProgressMorph);

            float2 distance = st - circleCenter;
            float2 radiusVec = circleSize.y * 0.5;

            float2 normalizedDist = distance / radiusVec;
            float distanceSquared = dot(normalizedDist, normalizedDist);

            // Calculate the influence of this metaball
            float influence = 1.0 / (distanceSquared + 1.0);
            totalInfluence += influence;

            // color gradient
            float x = normalizedDist.x;
            float y = normalizedDist.y;

            //            // add swirl effect
            //            float effectRadius = .5;
            //            float effectAngle = 2. * M_PI_F;
            //
            //            float2 uv = float2(x, y);
            //            float len = length(uv);
            //            float distortAngle = atan2(uv.y, uv.x) + effectAngle * smoothstep(effectRadius, 0.0, len);
            //            float radius = length(uv);
            //
            //            float2 coordinates = float2(radius * cos(distortAngle), radius * sin(distortAngle));
            //            x = coordinates.x;
            //            y = coordinates.y;

            float angle = M_PI_F * (uniforms.time - circle.timeAtMergeActiveStart) * 0.39;
            angle *= circle.mergeActiveProgress * 6.0;
            if (circle.isMergeSource) {
                angle *= -1;
            }

            float xPrime = x * cos(angle) - y * sin(angle);
            float yPrime = x * sin(angle) - y * cos(angle);
            x = xPrime;
            y = yPrime;

            float z = sqrt(max(0.0, 1.0 - distanceSquared));

            float cosX = cos(circle.uRotationX);
            float sinX = sin(circle.uRotationX);
            float newY = y * cosX - z * sinX;
            float newZ = y * sinX + z * cosX;

            float cosY = cos(circle.uRotationY);
            float sinY = sin(circle.uRotationY);
            float finalX = x * cosY + newZ * sinY;
            float finalZ = -x * sinY + newZ * cosY;

            float h = (atan2(finalX, finalZ) + M_PI_F) / (2.0 * M_PI_F);
            float s = min(length(float2(finalX, finalZ)), 1.0);
            float l = clamp((newY + 1.0) * 0.5, 0.0, 1.0);

            // interpolate between l and 0.6 based on circle.mergeActiveProgress
            float smoothProgress = smoothstep(0.0, 1.0, circle.mergeActiveProgress);
            float finalL = mix(l, 0.7, smoothProgress);

            float3 rgb = okhsl_to_srgb(float3(h, s, finalL));
            rgb = srgb_transfer_function(rgb);

            float4 c = float4(rgb, 1.0) * influence;

            float threshold = 0.72;
            if (circle.mergeActiveProgress < threshold) {
                c.w *= min(1.0, circle.mergeActiveProgress * 8.0);
            } else {
                float remaining = (1.0 - circle.mergeActiveProgress) / (1.0 - threshold);
                c.w *= remaining;
            }

            finalColor += c;
        }

        return finalColor;
    }

    return float4(0.2, 0.2, 0.2, 0.0);
}

// fragment float4 overlayFragment(VertexOut in [[stage_in]], constant BackingCircle *circles [[buffer(0)]], constant BackingUniforms &uniforms [[buffer(1)]]) {
//     float2 pixelPos = in.texCoord;
//
//     // fix y between [-1,1]
//     // x cover more
//     pixelPos.x = pixelPos.x * (uniforms.canvasSize.x / uniforms.canvasSize.y);
//
//     float4 finalColor = float4(0.0);
//     float smoothK = 0.2;
//
//     float minSdf = INFINITY;
//
//     for (uint i = 0; i < uniforms.circleCount; i++) {
//         // get circle SDF
//         BackingCircle circle = circles[i];
//         float2 circleCenter = normalize(circle.center, uniforms.canvasSize);
//
//         float2 distance = pixelPos - circleCenter;
//
//         // no need to divide by 2 because size is relative to [0,1] while canvas is [-1,1]
//         float radius = circle.size.y;
//         float circleSdf = sdCircle(distance, radius);
//
//         // get strip SDF
//         uint nextIndex = (i + 1) % uniforms.circleCount;
//         BackingCircle nextCircle = circles[nextIndex];
//         float2 nextCircleCenter = normalize(nextCircle.center, uniforms.canvasSize);
//
////        float stripSdf = sdSegment(pixelPos, circleCenter, nextCircleCenter);
//        float stripSdf = sdSegment(pixelPos, circleCenter, nextCircleCenter);
//
//        if (minSdf == INFINITY) {
//            minSdf = stripSdf;
//        } else {
//            minSdf = opSmoothUnion(minSdf, stripSdf, smoothK);
//        }
//
//        // Smooth union of circle and strip
////        float shapeSdf = opSmoothUnion(circleSdf, stripSdf, smoothK);
//
////        if (minSdf == INFINITY) {
////            minSdf = shapeSdf;
////        } else {
////            minSdf = opSmoothUnion(minSdf, shapeSdf, smoothK);
////        }
//    }
//
//    if (minSdf < 0.0) {
//        // purple color
//        finalColor = float4(0.5, 0.2, 0.8, 0.8);
//    }
//
//    return finalColor;
//}

// fragment float4 overlayFragment(VertexOut in [[stage_in]], constant BackingCircle *circles [[buffer(0)]], constant BackingUniforms &uniforms [[buffer(1)]]) {
//     float2 pixelPos = in.texCoord * uniforms.canvasSize;
////    float2 pixelPos = in.texCoord;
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
//        if (distanceSquared < 1.0) {
//            // Existing circle rendering code...
//            float x = normalizedDist.x;
//            float y = normalizedDist.y;
//            float z = sqrt(max(0.0, 1.0 - distanceSquared));
//
//            float cosX = cos(circle.uRotationX);
//            float sinX = sin(circle.uRotationX);
//            float newY = y * cosX - z * sinX;
//            float newZ = y * sinX + z * cosX;
//
//            float cosY = cos(circle.uRotationY);
//            float sinY = sin(circle.uRotationY);
//            float finalX = x * cosY + newZ * sinY;
//            float finalZ = -x * sinY + newZ * cosY;
//
//            float h = (atan2(finalX, finalZ) + M_PI_F) / (2.0 * M_PI_F);
//            float s = min(length(float2(finalX, finalZ)), 1.0);
//            float l = clamp((newY + 1.0) * 0.5, 0.0, 1.0);
//
//            float3 rgb = okhsl_to_srgb(float3(h, s, l));
//            rgb = srgb_transfer_function(rgb);
//
//            finalColor = float4(rgb, 1.0);
//            break;
//        }
//    }
//
//    return finalColor;
//}
