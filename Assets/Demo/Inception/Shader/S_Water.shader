Shader "Unlit/Inception/Water"
{
    Properties
    {
        [Header(Water Settings)]
        _WaterNormalMap ("Water Normal Map", 2D) = "" {}
        _NormalScale ("Normal Scale", Range(0,5)) = 1.0
        _UvScale ("UV Scale", Float) = 1.0

        [Header(Sphere Mask)]
        _Radius("Radius", Range(0,1)) = 0.3
        _Range("Range", Range(0,1)) = 0.1
        
        [Header(Render Settings)]
        [Enum(UnityEngine.Rendering.CullMode)] _Cull("Cull Mode", Float) = 2.0
        
        [Header(Stencil Settings)]
        [IntRange] _StencilRef("Stencil Reference", Range(0, 255)) = 0
        [Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp("Stencil Compare", Float) = 8
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilPass("Stencil Pass", Float) = 0
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilFail("Stencil Fail", Float) = 0
        [Enum(UnityEngine.Rendering.StencilOp)] _StencilZFail("Stencil ZFail", Float) = 0
        [IntRange] _StencilReadMask("Stencil Read Mask", Range(0, 255)) = 255
        [IntRange] _StencilWriteMask("Stencil Write Mask", Range(0, 255)) = 255

    }
    SubShader
    {
        LOD 100

        Pass
        {
            Tags
            {
                "RenderPipeline"="UniversalPipeline"
                "RenderType"="Transparent"
                "UniversalMaterialType" = "Unlit"
                "Queue"="Transparent"
            }
            
            // Render States
            Cull[_Cull]
            Blend SrcAlpha OneMinusSrcAlpha
            ZTest LEqual
            ZWrite On
            
            Stencil
            {
                Ref [_StencilRef]
                Comp [_StencilComp]
                Pass [_StencilPass]
                Fail [_StencilFail]
                ZFail [_StencilZFail]
                ReadMask [_StencilReadMask]
                WriteMask [_StencilWriteMask]
            }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #pragma shader_feature_local _NORMALMAP

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Shaders/LitInput.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Shaders/LitGBufferPass.hlsl"
            #include "KShaderLib.hlsl"
            #include "KWater.hlsl"

            struct AttributesWater
            {
                float4 posOS : POSITION;
                float2 uv : TEXCOORD0;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
            };

            struct VaryingsWater
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
                float3 posWS : TEXCOORD1;
                float3 vertexNormalWS : TEXCOORD2;
                float4 vertexTangentWS : TEXCOORD3;
            };

            CBUFFER_START(UnityPerMaterial)
            float _Rotation;
            float _Radius;
            float _Range;
            float _NormalScale;
            float _UvScale;
            CBUFFER_END

            TEXTURE2D(_WaterNormalMap);    SAMPLER(sampler_WaterNormalMap);

            VaryingsWater vert (AttributesWater IN)
            {
                VaryingsWater OUT;
                OUT.pos = TransformObjectToHClip(IN.posOS.xyz);
                OUT.uv = IN.uv;
                OUT.posWS = TransformObjectToWorld(IN.posOS.xyz);
                OUT.vertexNormalWS = TransformObjectToWorldNormal(IN.normalOS.xyz);
                OUT.vertexTangentWS = float4(TransformObjectToWorldDir(IN.tangentOS.xyz).xyz, IN.tangentOS.w);
                return OUT;
            }

            half4 frag (VaryingsWater IN) : SV_Target
            {   
                // shading variables 
                half3 camDir = normalize(_WorldSpaceCameraPos - IN.posWS);
                float2 uv = IN.uv * _UvScale;
                // normal 
                // normal - tangent 
                half3 normalTS = SAMPLE_TEXTURE2D(_WaterNormalMap, sampler_WaterNormalMap, uv).xyz * 2 - 1;
                normalTS = KUnpackNormalScale(normalTS, _NormalScale);
                // normal - world 
                float sgn = IN.vertexTangentWS.w;
                float3 bitangent = sgn * cross(IN.vertexNormalWS.xyz, IN.vertexTangentWS.xyz);
                half3x3 m_worldToTangent = half3x3(IN.vertexTangentWS.xyz, bitangent.xyz, IN.vertexNormalWS.xyz);
                half3x3 m_tangentToWorld = transpose(m_worldToTangent);
                float3 pixelNormalWS  = mul(m_tangentToWorld, normalTS);
                // shading variables 
                half NoV = saturate(dot(pixelNormalWS, camDir));
                
                // env specular 
                half3 reflectDir = reflect(-camDir, pixelNormalWS);
                half3 envSpecular = GlossyEnvironmentReflection(reflectDir, 0, 1.0);

                // sphere mask 
                half sphereMask = SphereMask(IN.uv, float2(0.5,0.5), _Radius, _Range);

                // fresnel 
                half F = F_Schlick(0.08, 1.0, NoV);
                
                half3 col = envSpecular;
                half alpha = sphereMask * F;
                return half4(col, alpha);
            }
            ENDHLSL
        }
    }
}
