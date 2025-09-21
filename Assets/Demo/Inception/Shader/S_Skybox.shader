Shader "Unlit/Inception/PanoramaSkybox"
{
    Properties
    {
        [Header(Skybox Settings)]
        [HDR]_MainTex ("Texture", Cube) = "white" {}
        _Rotation ("Rotation", Range(0,360)) = 0
        _TopColor ("Top Color", Color) = (1.0, 1.0, 1.0, 1)
        _HorizonColor ("Horizon Color", Color) = (1.0, 1.0, 1.0, 1)
        _BottomColor ("Bottom Color", Color) = (1.0, 1.0, 1.0, 1)
        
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
                "RenderType"="Opaque"
                "UniversalMaterialType" = "Unlit"
                "Queue"="Background"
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

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/UnityInput.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/EntityLighting.hlsl"
            #include "KShaderLib.hlsl"

            struct Attributes
            {
                float4 posOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
                float3 posWS : TEXCOORD1;
                float3 posOS : TEXCOORD2;
            };

            CBUFFER_START(UnityPerMaterial)
            float4 _MainTex_ST;
            float _Rotation;
            float4 _TopColor;
            float4 _HorizonColor;
            float4 _BottomColor;
            CBUFFER_END

            TEXTURECUBE(_MainTex);    SAMPLER(sampler_MainTex);

            Varyings vert (Attributes IN)
            {
                Varyings OUT;
                OUT.pos = TransformObjectToHClip(IN.posOS.xyz);
                OUT.uv = IN.uv;
                OUT.posWS = TransformObjectToWorld(IN.posOS.xyz);
                OUT.posOS = IN.posOS.xyz;
                return OUT;
            }

            half4 frag (Varyings IN) : SV_Target
            {
                // env specular
                float3 dir = normalize(_WorldSpaceCameraPos - IN.posWS) * float3(1,-1,1);
                Unity_RotateAboutAxis_Degrees(dir, float3(0,1,0), _Rotation, dir);
                half4 envSpecular = SAMPLE_TEXTURECUBE(_MainTex, sampler_MainTex, dir);

                // gradient color 
                half3 gradient = Lerp3Color(_BottomColor.rgb, _HorizonColor.rgb, _TopColor.rgb, normalize(IN.posOS).y);

                half3 col = envSpecular * gradient;
                return half4(col, 1);
            }
            ENDHLSL
        }
    }
}
