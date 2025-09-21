#ifndef K_WATER
#define K_WATER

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

float SphereMask(float2 uv, float2 center, float radius, float range)
{
    float dist = distance(uv, center);
    float mask = smoothstep(radius + range, radius - range, dist);
    return mask;
}

#endif