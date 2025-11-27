//
//  NewColors.h
//  ColorSphere
//  
//  Created by Andrew Zheng (github.com/aheze) on 7/10/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#ifndef NewColors_h
#define NewColors_h

// Function prototypes
float3 linear_srgb_to_oklab(float3 c);
float3 oklab_to_linear_srgb(float3 c);
float toe(float x);
float toe_inv(float x);
float2 get_ST_max(float a_, float b_);
float2 get_ST_mid(float a_, float b_);
float3 get_Cs(float L, float a_, float b_);
float3 okhsl_to_srgb(float3 hsl);
float3 srgb_transfer_function(float3 rgb);

#endif /* NewColors_h */
