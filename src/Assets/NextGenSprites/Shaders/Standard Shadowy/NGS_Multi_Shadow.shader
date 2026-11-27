// Upgrade NOTE: replaced '_Object2World' with 'unity_ObjectToWorld'
// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

// NextGenSprites (copyright) 2016 Ruben de la Torre, www.studio-delatorre.com
// Version 1.3.9

Shader "NextGenSprites/Standard Shadowy/Multi" {
	Properties {
		//Sprite Props
		[PerRendererData]_MainTex ("Sprite", 2D) = "white" {}
		_Color ("Sprite Tint", Color) = (1,1,1,1)

		//HSB Tinting
		_HSBC("HSB Tinting", Vector) = (0, 0.5, 0.5, 0.5)

		//Sprite Layers
		_StencilMask("Stencil Mask", 2D) = "white" {}
		_Layer0ScrollingX("Main Sprite X-Axis Scrolling", Range(-1, 1)) = 0
		_Layer0ScrollingY("Main Sprite Y-Axis Scrolling", Range(-1, 1)) = 0
		_Layer1("Layer 1", 2D) = "black" {}
		_Layer1Color ("Layer 1 Tint", Color) = (1,1,1,1)
		_Layer1Opacity("Layer 1 Opacity", Range(0, 1)) = 1
		_Layer1ScrollingX("Layer 1 X-Axis Scrolling", Range(-1, 1)) = 0
		_Layer1ScrollingY("Layer 1 Y-Axis Scrolling", Range(-1, 1)) = 0
		_Layer2("Layer 2", 2D) = "black" {}
		_Layer2Color("Layer 2 Tint", Color) = (1,1,1,1)
		_Layer2Opacity("Layer 2 Opacity", Range(0, 1)) = 1
		_Layer2ScrollingX("Layer 2 X-Axis Scrolling", Range(-1, 1)) = 0
		_Layer2ScrollingY("Layer 2 Y-Axis Scrolling", Range(-1, 1)) = 0
		_Layer3("Layer 3", 2D) = "black" {}
		_Layer3Color("Layer 3 Tint", Color) = (1,1,1,1)
		_Layer3Opacity("Layer 3 Opacity", Range(0, 1)) = 1
		_Layer3ScrollingX("Layer 3 X-Axis Scrolling", Range(-1, 1)) = 0
		_Layer3ScrollingY("Layer 3 Y-Axis Scrolling", Range(-1, 1)) = 0

		//Curvature Props
		[Normal]_BumpMap ("Curvature Normal", 2D) = "bump" {}
		_CurvatureDepth ("Curvature Depth", Range(-1, 1)) = 0.5
		_Specular ("Curvature Gloss", Range(0, 1)) = 0.2
		_SpecColor ("Curvature Highlight", Color) = (0.5,0.5,0.5,1)

		//Reflection Props
		_ReflectionTex ("Reflection Texture", 2D) = "white" {}
		_ReflectionBlur ("Reflection Blur", Range(0, 9)) = 0
		_ReflectionMask ("Reflection Mask", 2D) = "white" {}
		_ReflectionStrength ("Reflection Strength", Range(0, 1)) = 0
		_ReflectionScrollingX ("Scrolling Reflection X", Range(0, 5)) = 0.25
		_ReflectionScrollingY ("Scrolling Reflection Y", Range(0, 5)) = 0.25

		//Emission Props
		_Illum("Emission Mask", 2D) = "white" {}
		_EmissionStrength("Emission Strength", Range(0, 5)) = 0
		_EmissionTint("Emission Tint", Color) = (1,1,1,1)
		_EmissionBlendAnimation1("1# Blend Pulse Animation", Range(0, 1)) = 0
		_EmissionPulseSpeed1("1# Pulse Speed", Range(0, 10)) = 1
		_EmissionStrength2("2# Emission Strength", Range(0, 5)) = 0
		_EmissionTint2("2# Emission Tint", Color) = (1,1,1,1)
		_EmissionBlendAnimation2("2# Blend Pulse Animation", Range(0, 1)) = 0
		_EmissionPulseSpeed2("2# Pulse Speed", Range(0, 10)) = 1
		_EmissionStrength3("3# Emission Strength", Range(0, 5)) = 0
		_EmissionTint3("3# Emission Tint", Color) = (1,1,1,1)
		_EmissionBlendAnimation3("3# Blend Pulse Animation", Range(0, 1)) = 0
		_EmissionPulseSpeed3("3# Pulse Speed", Range(0, 10)) = 1

		//Transmission Props
		_TransmissionDensity ("Transmission Density", Range(0, 1)) = 0
		_TransmissionTex ("Transmission Texture", 2D) = "white" {}

		//Dissolve Props
		_DissolveTex ("Dissolve Texture", 2D) = "white" {}
		_DissolveBlend ("Dissolve Blending", Range(0, 1)) = 0
		_DissolveBorderWidth ("Dissolve Border width", Range(0, 100)) = 10
		_DissolveGlowColor ("Dissolve Glow color", Color) = (1,1,1,1)
		_DissolveGlowStrength ("Dissolve Glow strength", Range(0, 5)) = 1

		//Misc
		[HideInInspector]_Cutoff ("Alpha cutoff", Range(0,1)) = 0.5
		[MaterialToggle] PixelSnap ("Pixel snap", float) = 0
	}
	SubShader {
		Tags {
			"IgnoreProjector"="True"
			"Queue"="AlphaTest"
			"RenderPipeline"="UniversalPipeline"
			"RenderType"="Transparent"
			"CanUseSpriteAtlas"="True"
			"PreviewType"="Plane"
		}
		HLSLINCLUDE
		#include "../NGSLitInput.hlsl"
		ENDHLSL

		Pass {
			Name "FORWARD"
			Tags {
				"LightMode"="UniversalForward"
			}
			Blend SrcAlpha OneMinusSrcAlpha
			Cull Off

			HLSLPROGRAM
			#pragma vertex vert
			#pragma multi_compile_instancing
			#pragma fragment frag
			#pragma shader_feature PIXELSNAP_ON
			#pragma shader_feature HSB_TINT_ON
			#pragma shader_feature SPRITE_MULTILAYER_ON
			#pragma shader_feature SPRITE_SCROLLING_ON
			#pragma shader_feature SPRITE_STENCIL_ON
			#pragma multi_compile _ CURVATURE_ON
			#pragma shader_feature DOUBLESIDED_ON
			#pragma multi_compile _ DISSOLVE_ON
			#pragma shader_feature TRANSMISSION_ON
			#pragma multi_compile _ REFLECTION_ON
			#pragma multi_compile _ EMISSION_ON
			#pragma shader_feature EMISSION_PULSE_ON

			#pragma target 3.0
			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
			#pragma multi_compile _ _ADDITIONAL_LIGHTS
			#pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
			#pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH

			#define NGS_RECEIVE_SHADOWS
			#include "../NGSMultiForward.hlsl"
			ENDHLSL
		}
		Pass {
			Name "ShadowCaster"
			Tags {
				"LightMode"="ShadowCaster"
			}
			Cull Off
			Offset 1, 1
			ColorMask 0

			HLSLPROGRAM
			#pragma vertex vert
			#pragma multi_compile_instancing
			#pragma fragment frag
			#pragma shader_feature SPRITE_SCROLLING_ON
			#pragma multi_compile _ DISSOLVE_ON
			#pragma target 3.0
			#pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
			#include "../NGSSpriteShadowCaster.hlsl"
			ENDHLSL
		}
	}
	FallBack Off
	CustomEditor "NGSMaterialInspector"
}
