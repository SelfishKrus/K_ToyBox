Shader "Unlit/Inception/Portal"
{
    Properties
    {
        _InnerCameraRenderTarget ("Texture", 2D) = "white" {}
        _IsMirrored("Is Mirrored", Range(0,1)) = 0.0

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
        Tags { "RenderType"="Opaque" "RenderPipeline"="UniversalRenderPipeline" "Queue"="Geometry"}
        LOD 100
        Cull Off
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite On

        Pass
        {
            Tags
            {
                "RenderPipeline"="UniversalPipeline"
                "RenderType"="Opaque"
                "UniversalMaterialType" = "Unlit"
                "Queue"="Geometry"
            }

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
            #include "KWater.hlsl"

            struct Attributes
            {
                float4 posOS : POSITION;
                float2 uv : TEXCOORD0;
                float3 normalOS : NORMAL;
            };

            struct Varyings
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
                float3 posWS : TEXCOORD1;
                float3 normalWS : TEXCOORD2;
            };

            CBUFFER_START(UnityPerMaterial)
            float4 _InnerCameraRenderTarget_ST;
            float _IsMirrored;
            CBUFFER_END

            TEXTURE2D(_InnerCameraRenderTarget);    SAMPLER(sampler_InnerCameraRenderTarget);

            float3 _MainCamPos;
            float _IsFacingPortal;
            float _IsAtFrontOfPortal;

            Varyings vert (Attributes IN)
            {
                Varyings OUT;
                // add WPO if cam facing portal 
                float3 posWS = TransformObjectToWorld(IN.posOS.xyz);
                half3 camDirWS = normalize(_MainCamPos.xyz - posWS);
                posWS += step(0.5, _IsFacingPortal) * -camDirWS * 0.15;

                OUT.pos = TransformWorldToHClip(posWS);
                OUT.uv = IN.uv;
                OUT.posWS = posWS;
                OUT.normalWS = TransformObjectToWorldNormal(IN.normalOS);
                return OUT;
            }

            half4 frag (Varyings IN) : SV_Target
            {
                half2 screenUV = IN.pos / _ScaledScreenParams.xy;
                // screenUV.y = lerp(screenUV.y, 1.0 - screenUV.y, _IsMirrored);
                half3 col = SAMPLE_TEXTURE2D(_InnerCameraRenderTarget, sampler_InnerCameraRenderTarget, screenUV).rgb;

                half3 waterNormalWS = half3(0,1,0);
                half alpha = smoothstep(-.1, .1, IN.posWS.y);
                return half4(col, alpha);
            }
            ENDHLSL
        }
    }
}
