Shader "KrusShader/NewUnlitShader"
{
    Properties
    {
        _MaskTex1 ("Mask Texture 1", 2D) = "white" {}
        _MaskTex2 ("Mask Texture 2", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "RenderPipeline"="UniversalRenderPipeline" "Queue"="Geometry"}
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

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "BitMask.hlsl"

            struct Attributes
            {
                float4 posOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
            };

            CBUFFER_START(UnityPerMaterial)
            CBUFFER_END

            TEXTURE2D(_MaskTex1);    SAMPLER(sampler_MaskTex1);
            TEXTURE2D(_MaskTex2);    SAMPLER(sampler_MaskTex2);

            Varyings vert (Attributes IN)
            {
                Varyings OUT;
                OUT.pos = TransformObjectToHClip(IN.posOS.xyz);
                OUT.uv = IN.uv;
                return OUT;
            }

            half4 frag (Varyings IN) : SV_Target
            {
                half4 MaskTex1 = SAMPLE_TEXTURE2D(_MaskTex1, sampler_MaskTex1, IN.uv);
                half4 MaskTex2 = SAMPLE_TEXTURE2D(_MaskTex2, sampler_MaskTex2, IN.uv);

                float encoded = EncodeVectorsToBitMask(MaskTex1, MaskTex2);
                
                return half4(encoded, 0, 0, 1);
            }
            ENDHLSL
        }
    }
}
