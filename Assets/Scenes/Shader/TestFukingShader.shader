Shader "Custom/TestFukingShader"
{
    Properties
    {
        _MainTex ("Albedo (RGB)", 2D) = "white" {}
        _BumpMap("Normal", 2D) = "bump" {}
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 200

        CGPROGRAM
        #pragma surface surf Test fullforwardshadows noambient
        #pragma target 3.0

        sampler2D _MainTex;
        sampler2D _BumpMap;

        struct Input
        {
            float2 uv_MainTex;
            float3 viewDir;
        };

        void surf (Input IN, inout SurfaceOutput o)
        {
            fixed4 c = tex2D (_MainTex, IN.uv_MainTex);
            fixed4 n = tex2D (_BumpMap, IN.uv_MainTex);
            o.Normal = UnpackNormal(n);

            float rim = pow((1 - dot(o.Normal, IN.viewDir)),3);

            o.Emission = rim;
            o.Albedo = c.rgb;

            o.Alpha = c.a;
        }

        float4 LightingTest(SurfaceOutput s, float3 lightDir, float viewDir, float atten) {

            float ndotL = saturate(dot(s.Normal, lightDir));

            float3 h = normalize(viewDir + lightDir);
            float spec = dot(s.Normal, h);
            spec = saturate(pow(spec, 70));

            float4 finalColor;
            finalColor.rgb = s.Albedo * ndotL + spec;
            finalColor.a = s.Alpha;

            return finalColor;
        }

        ENDCG
    }
    FallBack "Diffuse"
}
