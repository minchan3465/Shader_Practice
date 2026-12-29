Shader "Custom/Outline_Test"
{
    Properties
    {
        _OutlineRange("Range", float) = 1
        _CeilPower("Range", float) = 1
        _MainTex ("Texture", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 200

        cull front
        CGPROGRAM
        #pragma surface surf Lambert vertex:vert
        #pragma target 3.0

        sampler2D _MainTex;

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
            o.Albedo = 0; //Black Outline
        }
        ENDCG

        cull back
        CGPROGRAM
        #pragma surface surf Test
        #pragma target 3.0

        sampler2D _MainTex;

        float _CeilPower;

        struct Input {
            float2 uv_MainTex;
        };

        void surf(Input IN, inout SurfaceOutput o) {
            fixed4 c = tex2D(_MainTex, IN.uv_MainTex);
            o.Albedo = c.rgb;

            o.Alpha = c.a;
        }

        float4 LightingTest(SurfaceOutput s, float3 lightDir, float atten) {
            float NdotL = saturate(dot(s.Normal, lightDir));

            /* if문의 연산은 최적화가 구림!
            if(NdotL > 0.6) {
                NdotL = 1;
            }

            else if (NdotL > 0.4) {
                NdotL = 0.5;
            }

            else {
                NdotL = 0.2;
            }
            
            return NdotL;
            */

            NdotL = ceil(NdotL * _CeilPower) / _CeilPower;

            float4 finalColor;
            finalColor.rgb = s.Albedo * NdotL * atten;
            finalColor.a = s.Alpha;

            return finalColor;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
