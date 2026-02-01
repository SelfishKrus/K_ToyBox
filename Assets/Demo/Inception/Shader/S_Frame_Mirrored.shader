Shader "Unlit/Inception/Frame_Mirrored"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "RenderPipeline"="UniversalRenderPipeline" "Queue"="Geometry"}
        LOD 100

        Pass
        {
            // Additive
            Blend SrcAlpha OneMinusSrcAlpha
            ZTest LEqual
            ZWrite On

            Tags
            {
                "RenderPipeline"="UniversalPipeline"
                "RenderType"="Transparent"
                "UniversalMaterialType" = "Unlit"
                "Queue"="Transparent - 100"
            }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "KShaderLib.hlsl"
            #include "KWater.hlsl"

            #define WATER_HEIGHT 0.0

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
                float3 normalWS : TEXCOORD1;
                float3 posWS : TEXCOORD2;
            };

            CBUFFER_START(UnityPerMaterial)
            float4 _MainTex_ST;
            CBUFFER_END

            TEXTURE2D(_MainTex);    SAMPLER(sampler_MainTex);
            float3 _MainCamPos;

            Varyings vert (Attributes IN)
            {
                Varyings OUT;

                OUT.pos = TransformObjectToHClip(IN.posOS.xyz);
                OUT.uv = IN.uv;
                OUT.normalWS = TransformObjectToWorldNormal(IN.normalOS.xyz);
                OUT.posWS = TransformObjectToWorld(IN.posOS.xyz);
                return OUT;
            }

            half4 frag (Varyings IN) : SV_Target
            {
                half3 waterNormal = half3(0,1,0);

                half F = F_Schlick_Wrapped(IN.posWS, waterNormal, _WorldSpaceCameraPos);
                
                half3 col = 1;
                half alpha = smoothstep(-.1, .1, IN.posWS.y);
                return half4(col, alpha);
            }
            ENDHLSL
        }
    }
}
