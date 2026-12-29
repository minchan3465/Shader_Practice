Shader "Custom/rimLight"
{
    Properties
    {
        [HDR] _RimColor("Rim Color", color) = (1,1,1,1)
        _RimPower("Rim Power", float) = 1
        _BumpMap("Normal Map", 2D) = "bump" {}

        _LineTime("Line Time", float) = 1
        _LineCount("Line Count", float) = 1
        _LineThickness("Line Thickness", float) = 1

        _LineTex("Albedo (RGB)", 2D) = "white" {}
        _LineTime2("Sub Line Time", float) = 1

        _Blinking("Blinking", float) = 1
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" "Opaque" = "Transparent" }
        LOD 200

        CGPROGRAM
        #pragma surface surf Lambert alpha:blend noambient
        #pragma target 3.0

        sampler2D _LineTex;
        sampler2D _AlphaTex;
        sampler2D _BumpMap;

        struct Input
        {
            float2 uv_LineTex;
            float2 uv_AlphaTex;
            float2 uv_BumpMap;

            float3 viewDir;
            float3 worldPos;
            float3 secWorldPos;
        };

        float4 _RimColor;
        float _RimPower, _RimBold;
        float _LineTime, _LineCount, _LineThickness;
        float _LineTime2, _Blinking;

        void surf (Input IN, inout SurfaceOutput o)
        {
            o.Normal = UnpackNormal(tex2D(_BumpMap, IN.uv_BumpMap));

            float grad = saturate(IN.worldPos.y); // 필요 시 (IN.worldPos.y * 0.5 + 0.5)
            float secWorldPos = pow(grad, 4);
            //float3 secWorldPos = pow((IN.worldPos.y * 0.5 + 0.5), 4);

            //Rim Light
            float rim = dot(normalize(o.Normal), normalize(IN.viewDir));    //Saturation 대신 각각의 Vectro들을
            rim = pow(1 - rim, _RimPower);                                //normalize 해주며 (각 벡터들을 정규화 값으로)

            //Hologram
            float holo = pow(frac(IN.worldPos.y * _LineCount + _Time.y * _LineTime), _LineThickness);
                //Hologram의 경우 각각 라인 수와 라인에 내려오는 시간, 라인의 두께를 조정할 수 있도록 설정해뒀다.
            float holo2 = tex2D(_LineTex, IN.uv_LineTex + _Time.y * _LineTime2);
            
            o.Emission = _RimColor.rgb;

            o.Alpha = (rim + holo + holo2) * abs(sin(_Time.y * _Blinking)) * secWorldPos;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
