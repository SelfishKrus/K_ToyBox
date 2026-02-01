#ifndef K_WATER
#define K_WATER

#define WATER_SPEED 0.75
float _WaterF0;

float Pow5(float x)
{
    float x2 = x * x;
    return x2 * x2 * x;
}

float3 F_Schlick(float3 F0, float3 F90, float VoH)
{
	float Fc = Pow5(1 - VoH);
	return F90 * Fc + (1 - Fc) * F0;
}

float F_Schlick_Wrapped(float3 posWS, half3 normalWS, float3 camPosWS)
{
    half3 camDirWS = normalize(camPosWS - posWS);
    half NoV = saturate(dot(normalWS, camDirWS));

    return F_Schlick(_WaterF0, 1.0, NoV);
}

float SphereMask(float2 uv, float2 center, float radius, float range)
{
    float dist = distance(uv, center);
    float mask = smoothstep(radius + range, radius - range, dist);
    return mask;
}

#endif