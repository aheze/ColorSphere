//
//  NewColors.metal
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#include <metal_stdlib>
#include "NewColors.h"

using namespace metal;

constant float PI = 3.14159265358979323846;

float3 linear_srgb_to_oklab(float3 c) {
    float l = 0.4122214708 * c.r + 0.5363325363 * c.g + 0.0514459929 * c.b;
    float m = 0.2119034982 * c.r + 0.6806995451 * c.g + 0.1073969566 * c.b;
    float s = 0.0883024619 * c.r + 0.2817188376 * c.g + 0.6299787005 * c.b;

    float l_ = pow(l, 1.0 / 3.0);
    float m_ = pow(m, 1.0 / 3.0);
    float s_ = pow(s, 1.0 / 3.0);

    return float3(
        0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
        1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
        0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_);
}

float3 oklab_to_linear_srgb(float3 c) {
    float l_ = c.x + 0.3963377774 * c.y + 0.2158037573 * c.z;
    float m_ = c.x - 0.1055613458 * c.y - 0.0638541728 * c.z;
    float s_ = c.x - 0.0894841775 * c.y - 1.2914855480 * c.z;

    float l = l_ * l_ * l_;
    float m = m_ * m_ * m_;
    float s = s_ * s_ * s_;

    return float3(
        +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s);
}

float toe(float x) {
    float k_1 = 0.206;
    float k_2 = 0.03;
    float k_3 = (1.0 + k_1) / (1.0 + k_2);
    return 0.5 * (k_3 * x - k_1 + sqrt((k_3 * x - k_1) * (k_3 * x - k_1) + 4.0 * k_2 * k_3 * x));
}

float toe_inv(float x) {
    float k_1 = 0.206;
    float k_2 = 0.03;
    float k_3 = (1.0 + k_1) / (1.0 + k_2);
    return (x * x + k_1 * x) / (k_3 * (x + k_2));
}

float2 get_ST_max(float a_, float b_) {
    // Vector direction
    float S = 0.11516993 + 1.0 / (7.44778970 + 4.15901240 * b_ + a_ * (-2.19557347 + 1.75198401 * b_ + a_ * (-2.13704948 - 10.02301043 * b_ + a_ * (-4.24894561 + 5.38770819 * b_ + 4.69891013 * a_))));

    float T = 0.11239642 + 1.0 / (1.61320320 - 0.68124379 * b_ + a_ * (0.40370612 + 0.90148123 * b_ + a_ * (-0.27087943 + 0.61223990 * b_ + a_ * (0.00299215 - 0.45399568 * b_ - 0.14661872 * a_))));

    return float2(S, T);
}

float2 get_ST_mid(float a_, float b_) {
    float S = 0.11516993 + 1.0 / (+7.44778970 + 4.15901240 * b_ + a_ * (-2.19557347 + 1.75198401 * b_ + a_ * (-2.13704948 - 10.02301043 * b_ + a_ * (-4.24894561 + 5.38770819 * b_ + 4.69891013 * a_))));

    float T = 0.11239642 + 1.0 / (+1.61320320 - 0.68124379 * b_ + a_ * (+0.40370612 + 0.90148123 * b_ + a_ * (-0.27087943 + 0.61223990 * b_ + a_ * (+0.00299215 - 0.45399568 * b_ - 0.14661872 * a_))));

    return float2(S, T);
}

float3 get_Cs(float L, float a_, float b_) {
    float2 ST_max = get_ST_max(a_, b_);
    float S_max = ST_max.x;
    float T_max = ST_max.y;

    //    float C_max = L * S_max;
    // use this to avoid sharper edges:
    float C_max = min(L * S_max, (1.0 - L) * T_max);

    float C_mid;
    {
        float2 ST_mid = get_ST_mid(a_, b_);
        float S_mid = ST_mid.x;
        float T_mid = ST_mid.y;
        float C_a = L * S_mid;
        float C_b = (1.0 - L) * T_mid;
        C_mid = 0.9 * sqrt(sqrt(1.0 / (1.0 / (C_a * C_a * C_a * C_a) + 1.0 / (C_b * C_b * C_b * C_b))));
    }
    float C_0;
    {
        float C_a = L * 0.4;
        float C_b = (1.0 - L) * 0.8;
        C_0 = sqrt(1.0 / (1.0 / (C_a * C_a) + 1.0 / (C_b * C_b)));
    }
    return float3(C_0, C_mid, C_max);
}

float3 okhsl_to_srgb(float3 hsl) {
    float h = hsl.x;
    float s = hsl.y;
    float l = hsl.z;

    if (l == 1.0) {
        return float3(1.0, 1.0, 1.0);
    } else if (l == 0.0) {
        return float3(0.0, 0.0, 0.0);
    }

    float a_ = cos(2.0 * PI * h);
    float b_ = sin(2.0 * PI * h);
    float L = toe_inv(l);

    float3 cs = get_Cs(L, a_, b_);
    float C_0 = cs.x;
    float C_mid = cs.y;
    float C_max = cs.z;

    float mid = 0.8;
    float mid_inv = 1.25;

    float C, t, k_0, k_1, k_2;

    if (s < mid) {
        t = mid_inv * s;
        k_1 = mid * C_0;
        k_2 = (1.0 - k_1 / C_mid);
        C = t * k_1 / (1.0 - k_2 * t);
    } else {
        t = (s - mid) / (1.0 - mid);
        k_0 = C_mid;
        k_1 = (1.0 - mid) * C_mid * C_mid * mid_inv * mid_inv / C_0;
        k_2 = (1.0 - (k_1) / (C_max - C_mid));
        C = k_0 + t * k_1 / (1.0 - k_2 * t);
    }

    float3 rgb = oklab_to_linear_srgb(float3(L, C * a_, C * b_));
    return rgb;
}

float3 srgb_transfer_function(float3 rgb) {
    float3 result;
    for (int i = 0; i < 3; ++i) {
        if (rgb[i] <= 0.0031308) {
            result[i] = 12.92 * rgb[i];
        } else {
            result[i] = 1.055 * pow(rgb[i], 1.0 / 2.4) - 0.055;
        }
    }
    return result;
}
