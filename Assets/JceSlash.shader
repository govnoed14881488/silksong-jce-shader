Shader "SilksongStyleMeter/JceSlash"
{
    Properties
    {
        _MainTex ("Mask (R = slash)", 2D) = "black" {}
        _Intensity ("Distortion Intensity", Float) = 0.08
        _InvertStrength ("Invert Strength", Float) = 1.0
        _Progress ("Progress (0..1)", Range(0,1)) = 0.0
        _LineColor ("Line Color", Color) = (1,1,1,1)
        _GlowColor ("Glow Color", Color) = (0.4,0.8,1,1)
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "IgnoreProjector"="True" }
        Cull Off ZWrite Off ZTest Always
        Blend SrcAlpha OneMinusSrcAlpha

        GrabPass { "_GrabTex" }

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            sampler2D _MainTex;
            sampler2D _GrabTex;
            float _Intensity;
            float _InvertStrength;
            float _Progress;
            fixed4 _LineColor;
            fixed4 _GlowColor;

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };
            struct v2f
            {
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 grabPos : TEXCOORD1;
            };

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.grabPos = ComputeGrabScreenPos(o.pos);
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 mask = tex2D(_MainTex, i.uv);

                // Маска расширяется по прогрессу: чем больше _Progress, тем больше видно
                float m = saturate(mask.r * 2.0 - (1.0 - _Progress) * 2.0);
                m = saturate(m);

                // Граб экрана с искажением по маске (сдвиг по нормали маски через производные)
                float2 grabUV = i.grabPos.xy / i.grabPos.w;
                float2 dx = ddx(grabUV);
                float2 dy = ddy(grabUV);
                float2 dist = (dx + dy) * _Intensity * m * 40.0;
                fixed4 scene = tex2D(_GrabTex, grabUV + dist);

                // Инверсия цвета там, где маска
                fixed3 inverted = 1.0 - scene.rgb;
                fixed3 col = lerp(scene.rgb, inverted, m * _InvertStrength);

                // Яркая линия по центру маски
                float line = saturate(mask.g * 1.5);
                col = lerp(col, _LineColor.rgb, line);

                // Глоу вокруг
                float glow = saturate(mask.b * 1.2 - line * 0.6);
                col += _GlowColor.rgb * glow * 0.7;

                return fixed4(col, 1.0);
            }
            ENDCG
        }
    }
    Fallback Off
}
