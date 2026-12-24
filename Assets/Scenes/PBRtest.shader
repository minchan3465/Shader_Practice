Shader "Custom/PBRtest"
{
    Properties
    {
        _MainTex ("Albedo (RGB)", 2D) = "white" {}

        _RoughMap("Roughness", 2D) =  "gray" {}
        _Smoothness("smoothness", Range(0,1)) = 0.5

        _Metallic ("Metallic", Range(0,1)) = 0.0

        _BumpMap("Normal", 2D) = "bump" {}
        _BumpPower("Power", float) = 1.0

        _Occulsion("AO", 2D) = "white" {}

        _Emission("Emission", 2D) = "white" {}
        _EmissPower("Emission Power", float) = 1.0
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
       
        CGPROGRAM
        #pragma surface surf Standard fullforwardshadows
        #pragma target 3.0

        sampler2D _MainTex, _BumpMap, _RoughMap, _Occulsion, _Emission;

        float _Metallic, _Smoothness, _BumpPower, _EmissPower;

        struct Input
        {
            float2 uv_MainTex, uv_BumpMap, uv_RoughMap, uv_Emission;
        };

        void surf (Input IN, inout SurfaceOutputStandard o)
        {
            fixed4 c = tex2D (_MainTex, IN.uv_MainTex);
            fixed4 n = tex2D (_BumpMap, IN.uv_BumpMap);
            fixed4 r = tex2D (_RoughMap, IN.uv_RoughMap);
            fixed4 ao = tex2D (_Occulsion, IN.uv_MainTex);
            o.Albedo = c.rgb;
            o.Metallic = _Metallic;
            o.Smoothness = (1-r) * _Smoothness;
            o.Normal = UnpackNormal(n);
            o.Occlusion = ao.r;
            o.Emission = c.a * _EmissPower;
            o.Alpha = c.a;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
