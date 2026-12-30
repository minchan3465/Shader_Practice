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

        [HDR]
        _RimCol("Specular Color", Color) = (1,1,1,1)
        _RimPow("Specular Power", float) = 50
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" }

        GrabPass{}

        LOD 200

        CGPROGRAM
        #pragma surface surf Standard alpha:blend vertex:vert noambient
        #pragma target 3.0

        sampler2D _MainTex;
        sampler2D _BumpMap;
        sampler2D _GrabTexture;
        samplerCUBE _Cube;

        float _BumpPower;
        float _TimeCount1;
        float _TimeCount2;
        float _WaveHeight;
        float _WaveTime;

        float4 _RimCol;
        float _RimPow;

        struct Input
        {
            float2 uv_MainTex;
            float2 uv_BumpMap;
            float3 worldRefl;
            float3 viewDir;
            float4 screenPos;

            INTERNAL_DATA
        };

        void vert(inout appdata_full v) {
            // v.vertex.y += cos(abs((v.texcoord.x * 50) * 2 - 1) + _Time.y * _WaveTime) * _WaveHeight;
            // v.vertex.y += cos(abs((v.texcoord.y * 50) * 2 - 1) + _Time.y * _WaveTime) * _WaveHeight;
            float wave1 = cos(v.texcoord.x * 6.28318 * 2 + _Time.y * _WaveTime);
            float wave2 = cos(v.texcoord.y * 6.28318 * 2 + _Time.y * _WaveTime * 0.8);
            // 6.28318 = 파이 2

            v.vertex.y += (wave1 + wave2) * _WaveHeight * 0.05;
        }

        void surf (Input IN, inout SurfaceOutputStandard o)
        {
            fixed4 c = tex2D (_MainTex, IN.uv_MainTex);

            //Normal
            fixed3 n1 = UnpackNormal(tex2D(_BumpMap, IN.uv_BumpMap + (_Time.y * _TimeCount1)));
            fixed3 n2 = UnpackNormal(tex2D(_BumpMap, (IN.uv_BumpMap - (_Time.y * _TimeCount2)) * 2));
            n1 = float3(n1.r * _BumpPower, n1.g * _BumpPower, n1.b);
            n2 = float3(n2.r * _BumpPower, n2.g * _BumpPower, n2.b);
            float3 n = (n1 + n2) * 0.5;
            o.Normal = normalize(n);
            //o.Normal = n;

            //Rim (Fresnel)
            float rim = saturate(dot(o.Normal, IN.viewDir));
            rim = 1 - rim;
            rim = pow(rim, 3);

            //Rim (SunLight)
            float rim2 = saturate(dot(o.Normal, IN.viewDir));
            rim2 = 1 - rim;
            rim2 = pow(rim, _RimPow);

            //CubeMap
            float3 refltex = texCUBE(_Cube, WorldReflectionVector(IN, o.Normal));

            //ScreenPosition (Autographic)
            float2 screenPos = IN.screenPos.xyz / IN.screenPos.w;

            //GrabPass Textrue
            float3 grabtex = tex2D(_GrabTexture, screenPos.xy + o.Normal * 0.2);

            o.Albedo = (rim2 * _RimCol);

            //Result (투명은 grabtex, 불투명은 refltex)
            o.Emission = lerp(grabtex, refltex, rim);
            o.Alpha = rim + 0.5;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
