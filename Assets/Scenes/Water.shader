Shader "Custom/Water"
{
    Properties
    {
        _BumpMap ("Normal", 2D) = "bump" {}
        _BumpPower ("Bump Power", float) = 1

        _TimeCount1 ("Time Count 1", float) = 1
        _TimeCount2 ("Time Count 2", float) = 1

        _Cube("Cube Map", cube) = ""{}

        _WaveHeight("Wave Height", float) = 1
        _WaveTime("Wave Time", float) = 1
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" }
        LOD 200

        CGPROGRAM
        #pragma surface surf Standard alpha:blend vertex:vert
        #pragma target 3.0

        sampler2D _MainTex;
        samplerCUBE _Cube;
        sampler2D _BumpMap;

        float _BumpPower;
        float _TimeCount1;
        float _TimeCount2;
        float _WaveHeight;
        float _WaveTime;

        struct Input
        {
            float2 uv_MainTex;
            float2 uv__BumpMap;
            float3 worldRefl;
            float3 viewDir;

            INTERNAL_DATA
        };

        void vert(inout appdata_full v) {
            v.vertex.z = cos(abs(v.texcoord.x * 2 - 1) * _WaveHeight + _Time.y * _WaveTime);
        }

        void surf (Input IN, inout SurfaceOutputStandard o)
        {
            fixed4 c = tex2D (_MainTex, IN.uv_MainTex);

            //Normal
            fixed3 n1 = UnpackNormal(tex2D(_BumpMap, IN.uv_MainTex + (_Time.y * _TimeCount1)));
            fixed3 n2 = UnpackNormal(tex2D(_BumpMap, (IN.uv_MainTex - (_Time.y * _TimeCount2)) * 2));
            n1 = float3(n1.r * _BumpPower, n1.g * _BumpPower, n1.b);
            n2 = float3(n2.r * _BumpPower, n2.g * _BumpPower, n2.b);
            float3 n = (n1 + n2) * 0.5;
            o.Normal = normalize(n);
            o.Normal = n;

            //Rim
            float rim = saturate(dot(o.Normal, IN.viewDir));
            rim = 1-rim;
            rim = pow(rim, 3);

            float3 ref = texCUBE(_Cube, WorldReflectionVector(IN, o.Normal));

            o.Emission = ref;
            o.Alpha = rim;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
