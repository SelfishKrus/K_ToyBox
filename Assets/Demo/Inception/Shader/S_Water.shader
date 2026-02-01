Shader "Unlit/Inception/Water"
{
    Properties
    {
        [Header(Water Settings)]
        _WaterNormalMap ("Water Normal Map", 2D) = "" {}
        _NormalScale ("Normal Scale", Range(0,5)) = 1.0
        _UvScale ("UV Scale", Float) = 1.0
        _SpeedU ("Speed U", Float) = 0.0
        _SpeedV ("Speed V", Float) = 0.0
        
        [Header(Sphere Mask)]
        _Radius("Radius", Range(0,1)) = 0.3
        _Range("Range", Range(0,1)) = 0.1

        [Header(Reflection)]
        _ReflectionTexture("Reflection Texture", 2D) = "white" {}
        _DstThreshold("Distance Threshold", Float) = 50.0

        [Header(Foam)]
        _FoamRange("Foam Range", Float) = 5.0
        _FoamSmoothness("Foam Smoothness", Float) = 1.0
        _FoamColor("Foam Color", Color) = (1,1,1,1)
        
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
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"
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
            float _SpeedU;
            float _SpeedV;
            float _DstThreshold;
            float _FoamRange;
            float _FoamSmoothness;
            half4 _FoamColor;
            CBUFFER_END

            TEXTURE2D(_WaterNormalMap);    SAMPLER(sampler_WaterNormalMap);
            TEXTURE2D(_ReflectionTexture);    SAMPLER(sampler_ReflectionTexture);
            TEXTURE2D(_WaterHeightMap);    SAMPLER(sampler_WaterHeightMap);
            float3 _MainCamPos;
            float _IsPlanarReflectionEnabled;
            float _HeightIntensity;
            float _DetailHeightIntensity;
            float _HeightMapTiling;
            float _DetailHeightMapTiling;
            float _WaterSpeedX;
            float _WaterSpeedY;
            float _PlanarReflectionDistortionIntensity;
            float _PlanarReflectionOffsetX;
            float _PlanarReflectionOffsetY;
            TEXTURE2D(_WaterDetailHeightMap);    SAMPLER(sampler_WaterDetailHeightMap);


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
                float2 uvTemp = (IN.uv + float2(_WaterSpeedX, _WaterSpeedY) * _Time.x);
                float2 uv = uvTemp * _HeightMapTiling;
                float2 detailUV = uvTemp * _DetailHeightMapTiling;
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
                half height = SAMPLE_TEXTURE2D(_WaterHeightMap, sampler_WaterHeightMap, uv).r * _HeightIntensity;
                half detailHeight = SAMPLE_TEXTURE2D(_WaterDetailHeightMap, sampler_WaterDetailHeightMap, detailUV).r;

                // planar reflection 
                float2 screenUV = IN.pos.xy / _ScaledScreenParams.xy;
                float2 screenMirroredUV = float2(1.0 - screenUV.x, screenUV.y);
                screenMirroredUV += lerp(-1, 1, height) * _PlanarReflectionDistortionIntensity + float2(_PlanarReflectionOffsetX, _PlanarReflectionOffsetY);
                half3 planarSpecular = SAMPLE_TEXTURE2D(_ReflectionTexture, sampler_ReflectionTexture, screenMirroredUV).rgb;
                
                // env specular 
                half3 normalOffsetWS = normalize(IN.vertexNormalWS + (height) * half3(1,0,1));
                half3 reflectDir = reflect(-camDir, normalOffsetWS);
                half3 envSpecular = GlossyEnvironmentReflection(reflectDir, 0, 1.0);

                // final specular 
                float distanceToCamera = length(_MainCamPos.xyz - IN.posWS.xyz);
                // half3 finalReflectionCol = lerp(planarSpecular, envSpecular, smoothstep(_DstThreshold, _DstThreshold + 10, distanceToCamera));
                half3 finalReflectionCol = planarSpecular;

                // sphere mask 
                half sphereMask = SphereMask(IN.uv, float2(0.5,0.5), _Radius, _Range);

                // fresnel 
                half F = F_Schlick_Wrapped(IN.posWS, normalOffsetWS, _WorldSpaceCameraPos);

                // depth 
                float sceneDepth = SampleSceneDepth(screenUV);
                sceneDepth = LinearEyeDepth(sceneDepth, _ZBufferParams);
                float3 posVS = TransformWorldToView(IN.posWS);
                float pixelDepth = sceneDepth - abs(posVS.z);
                float threshold = _FoamRange - (height + detailHeight *_DetailHeightIntensity) * 2;
                half foamMask = 1 - smoothstep(threshold, threshold + _FoamSmoothness, pixelDepth);

                half3 foam = _FoamColor.rgb * foamMask;
                
                // half3 col = envSpecular;
                half3 col = finalReflectionCol + foam;
                half alpha = sphereMask * lerp(F, 1.0, foamMask);

                return half4(col, alpha);
            }
            ENDHLSL
        }
    }
}
