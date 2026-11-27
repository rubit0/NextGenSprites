#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
#include "Packages/com.unity.render-pipelines.universal/Shaders/2D/Include/Core2D.hlsl"
#include "NGS.cginc"

sampler2D _MainTex;
sampler2D _Layer1;
sampler2D _Layer2;
sampler2D _Layer3;
sampler2D _StencilMask;
sampler2D _BumpMap;
sampler2D _ReflectionMask;
sampler2D _ReflectionTex;
sampler2D _DissolveTex;

CBUFFER_START(UnityPerMaterial)
	float4 _MainTex_ST;
	float4 _Layer1_ST;
	float4 _Layer2_ST;
	float4 _Layer3_ST;
	float4 _StencilMask_ST;
	half _Layer0ScrollingX;
	half _Layer0ScrollingY;
	half _Layer1Opacity;
	half4 _Layer1Color;
	half _Layer1ScrollingX;
	half _Layer1ScrollingY;
	half _Layer2Opacity;
	half4 _Layer2Color;
	half _Layer2ScrollingX;
	half _Layer2ScrollingY;
	half _Layer3Opacity;
	half4 _Layer3Color;
	half _Layer3ScrollingX;
	half _Layer3ScrollingY;
	half4 _Color;
	half4 _HSBC;
	float4 _BumpMap_ST;
	half _CurvatureDepth;
	half _Specular;
	half4 _SpecColor;
	float4 _ReflectionMask_ST;
	half _ReflectionStrength;
	half _ReflectionBlur;
	float4 _ReflectionTex_ST;
	float4 _DissolveTex_ST;
	half _DissolveBlend;
	half _ReflectionScrollingX;
	half _ReflectionScrollingY;
	half _DissolveBorderWidth;
	half4 _DissolveGlowColor;
	half _DissolveGlowStrength;
CBUFFER_END

#include "NGSSprite.hlsl"
