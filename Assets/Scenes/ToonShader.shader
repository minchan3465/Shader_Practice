Shader "Custom/ToonShader"
{
    Properties
    {
        _MainTex ("Albedo (RGB)", 2D) = "white" {}
        
        _BumpMap ("Normal", 2D) = "bump" {}
        _BumpPower("Normal Power",float) = 1

        [HDR] 
        _RimCol("Rim Color", Color) = (1,1,1,1)
        _RimPow("Rim Power", float) = 2

        [HDR] 
        _SpecCol("Specular Color", Color) = (1,1,1,1)
        _SpecPow("Specular Size", float) = 50

        [HDR] 
        _FspecCol("Fake Specular Power", Color) = (1,1,1,1)
        _FspecPow("Fake Specular Size", float) = 50
        
        [HDR]
        _OutlineColor("Outline Color", Color) = (1,1,1,1)
        _OutlineRange("Outline Range", float) = 1

        _CeilPower("Ceil Range", float) = 1
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "Queue" = "Geometry" }
        LOD 200

        cull front  //1 Pass, 뒷면 (Outline)
        CGPROGRAM
        #pragma surface surf Lambert vertex:vert
        #pragma target 3.0

        sampler2D _MainTex;

        float4 _OutlineColor;
        float _OutlineRange;

        void vert(inout appdata_full v) {
            v.vertex.xyz = v.vertex.xyz + v.normal * _OutlineRange;
        }


        struct Input
        {
            float2 uv_MainTex;
        };

        void surf (Input IN, inout SurfaceOutput o)
        {
            o.Emission = _OutlineColor;
        }
        ENDCG

        cull back
        CGPROGRAM
        #pragma surface surf Test
        #pragma target 3.0

        sampler2D _MainTex;
        sampler2D _BumpMap;

        float4 _RimCol;
        float4 _SpecCol;
        float4 _FspecCol;

        float _BumpPower;
        float _RimPow;
        float _SpecPow;
        float _FspecPow;
        float _CeilPower;

        struct Input {
            float2 uv_MainTex;
            float3 viewDir;
            float3 lightDir;
        };

        void surf(Input IN, inout SurfaceOutput o) {
            fixed4 c = tex2D (_MainTex, IN.uv_MainTex);

            //normal
            fixed3 n = UnpackNormal(tex2D(_BumpMap, IN.uv_MainTex));
            n = float3(n.r * _BumpPower, n.g * _BumpPower, n.b);
            o.Normal = normalize(n);

            // Rim Light
            float rim = saturate(pow((1 - dot(o.Normal, IN.viewDir)), _RimPow));

            // Final
            o.Emission = rim * _RimCol.rgb;
            o.Albedo = c.rgb;
            o.Alpha = c.a;
        }

        float4 LightingTest(SurfaceOutput s, float3 lightDir, float3 viewDir, float atten) {
            float NdotL = saturate(dot(s.Normal, lightDir));

            //Toon Shading
            NdotL = pow(saturate((ceil(NdotL * _CeilPower) / _CeilPower) * 0.5 + 0.5), 5);

            //Specular
            float3 h = normalize(viewDir + lightDir);
            float spec = saturate(dot(s.Normal, h));
            spec = saturate(pow(spec, _SpecPow));
            spec = ceil(spec) / 5;  //임의. 더 좋은 방법 나중에 더 찾기.

            float4 finalColor;
            finalColor.rgb = s.Albedo * (NdotL + spec * _SpecCol.rgb);
            finalColor.a = s.Alpha;

            return finalColor;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
