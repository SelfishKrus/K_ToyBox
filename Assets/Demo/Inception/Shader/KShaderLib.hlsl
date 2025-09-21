#ifndef K_SHADER_LIB
#define K_SHADER_LIB

void Unity_RotateAboutAxis_Degrees(float3 In, float3 Axis, float Rotation, out float3 Out)
{
    Rotation = radians(Rotation);
    float s = sin(Rotation);
    float c = cos(Rotation);
    float one_minus_c = 1.0 - c;

    Axis = normalize(Axis);
    float3x3 rot_mat = 
    {   one_minus_c * Axis.x * Axis.x + c, one_minus_c * Axis.x * Axis.y - Axis.z * s, one_minus_c * Axis.z * Axis.x + Axis.y * s,
        one_minus_c * Axis.x * Axis.y + Axis.z * s, one_minus_c * Axis.y * Axis.y + c, one_minus_c * Axis.y * Axis.z - Axis.x * s,
        one_minus_c * Axis.z * Axis.x - Axis.y * s, one_minus_c * Axis.y * Axis.z + Axis.x * s, one_minus_c * Axis.z * Axis.z + c
    };
    Out = mul(rot_mat,  In);
}

float3 KUnpackNormalScale(float3 normalTS, float scale)
{
    normalTS.xy *= scale;
    return normalize(normalTS);
}

float3 Lerp3Color(float3 color1, float3 color2, float3 color3, float a)
{
    float3 lerp0 = lerp(color1, color2, saturate(a * 2));
    float3 lerp1 = lerp(lerp0, color3, saturate(a * 2 - 1));

    return lerp1;
}

#endif