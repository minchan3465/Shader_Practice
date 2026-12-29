Shader "Custom/Warp"
{
    Properties
    {
        _MainTex ("Albedo (RGB)", 2D) = "white" {}
        _BumpMap("Normal", 2D) = "bump" {}
        _RampTex("Ramp Textrue", 2D) = "white" {}

        [HDR]
        _FspecCol("Fake Specular Color", Color) = (1,1,1,1)
        _FspecPow("Fake Specluar Power", float) = 50
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 200

        CGPROGRAM
        #pragma surface surf Ramp fullforwardshadows noambient
        #pragma target 3.0

        sampler2D _MainTex;
        sampler2D _BumpMap;
        sampler2D _RampTex; //Sampler만 가져온다.

        float4 _FspecCol;
        float _FspecPow;

        struct Input
        {
            float2 uv_MainTex;
        };

        void surf (Input IN, inout SurfaceOutput o)
        {
            fixed4 c = tex2D (_MainTex, IN.uv_MainTex);

            o.Normal = UnpackNormal(tex2D(_BumpMap, IN.uv_MainTex));
            o.Alpha = c.a;
        }

        float4 LightingRamp(SurfaceOutput s, float3 lightDir, float3 viewDir, float atten) {
            float NdotL = dot(s.Normal, lightDir) * 0.5 + 0.5;
            float NdotI = dot(s.Normal, viewDir);

            //Warped Diffuse
            float4 ramp = tex2D(_RampTex, float2(NdotL, NdotI)); //UV X좌표에 NdotL, Y좌표에 NdotI

            //Fake Specular
            float3 fspec = saturate(dot(viewDir, s.Normal));
            fspec = saturate(pow(fspec, _FspecPow) * _FspecCol.rgb);

            //Final
            float4 finalColor;
            finalColor.rgb = ramp + fspec;
            finalColor.a = s.Alpha;

            return finalColor;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
