Shader "Custom/TestShader"
{
    Properties
    {
        _MainTex("Albedo (RGB)", 2D) = "White" {}
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }


        CGPROGRAM
        #pragma surface surf Standard fullforwardshadows

        sampler2D _MainTex;

        struct Input
        {
            float2 uv_MainTex;
        };

        void surf (Input IN, inout SurfaceOutputStandard o)
        {
            float4 Tex = tex2D(_MainTex, IN.uv_MainTex);
            o.Emission = float3(IN.uv_MainTex.x, IN.uv_MainTex.y, 0);
            //o.Emission = IN.uv_MainTex.x;
            //o.Albedo = Tex.rgb;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
