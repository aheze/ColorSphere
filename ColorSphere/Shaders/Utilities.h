//
//  Utilities.h
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/14/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

#ifndef Utilities_h
#define Utilities_h

float sineIn(float t);
float sineOut(float t);
float sineInOut(float t);
float sdCircle(float2 p, float r);
float sdOrientedBox(float2 p, float2 a, float2 b, float th);
float sdSegment(float2 p, float2 a, float2 b);
float opSmoothUnion(float d1, float d2, float k);
float opSmoothSubtraction(float d1, float d2, float k);
float opSmoothIntersection(float d1, float d2, float k);

#endif /* Utilities_h */
