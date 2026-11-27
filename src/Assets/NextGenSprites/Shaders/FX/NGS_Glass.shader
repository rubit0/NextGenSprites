// Upgrade NOTE: replaced '_Object2World' with 'unity_ObjectToWorld'
// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

// NextGenSprites (copyright) 2016 Ruben de la Torre, www.studio-delatorre.com
// Version 1.3.7

Shader "NextGenSprites/FX/Glass" {
	Properties{
		//Sprite Props
		[PerRendererData]_MainTex("Sprite", 2D) = "white" {}
		_Color("Sprite Tint", Color) = (1,1,1,0.2)
		_SpriteBlending("Sprite Color Blend", Range(0, 1)) = 0
		_EmissionStrength("Emission Strength", Range(0, 5)) = 0

		//Refraction Props
		[Normal]_RefractionNormal("Refraction Normal", 2D) = "bump" {}
		_RefractionStrength("Refraction Strength", Range(-1, 1)) = 0.5

		[HideInInspector]_Cutoff("Alpha cutoff", Range(0,1)) = 0.5
		[MaterialToggle] PixelSnap("Pixel snap", Float) = 0
	}
	SubShader{
		Tags {
			"IgnoreProjector" = "True"
			"Queue" = "Transparent"
			"RenderPipeline"="UniversalPipeline"
			"RenderType" = "Transparent"
			"CanUseSpriteAtlas" = "True"
			"PreviewType" = "Plane"
		}
		HLSLINCLUDE
		#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
		#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
		#include "Packages/com.unity.render-pipelines.universal/Shaders/2D/Include/Core2D.hlsl"
		#include "../NGS.cginc"

		TEXTURE2D_X(_NGSSceneColor);
		sampler2D _MainTex;
		sampler2D _RefractionNormal;

		CBUFFER_START(UnityPerMaterial)
			float4 _MainTex_ST;
			float4 _Color;
			float _SpriteBlending;
			float _EmissionStrength;
			float4 _RefractionNormal_ST;
			float _RefractionStrength;
		CBUFFER_END

		#include "../NGSSprite.hlsl"
		ENDHLSL

		Pass {
			Name "FORWARD"
			Tags {
				"LightMode" = "NextGenSpritesRefraction"
			}
			Blend SrcAlpha OneMinusSrcAlpha
			Cull Off
			ZWrite Off

			HLSLPROGRAM
			#pragma vertex vert
			#pragma multi_compile_instancing
			#pragma fragment frag

			#pragma multi_compile _ PIXELSNAP_ON

			#pragma target 3.0
			#pragma multi_compile _ _ADDITIONAL_LIGHTS

			struct VertexInput {
				float4 vertex : POSITION;
				float3 normal : NORMAL;
				float4 tangent : TANGENT;
				float2 texcoord0 : TEXCOORD0;
				float4 vertexColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};
			struct VertexOutput {
				float4 pos : SV_POSITION;
				float2 uv0 : TEXCOORD0;
				float4 posWorld : TEXCOORD1;
				float3 normalDir : TEXCOORD2;
				float3 tangentDir : TEXCOORD3;
				float3 bitangentDir : TEXCOORD4;
				float4 vertexColor : COLOR;
			};
			VertexOutput vert(VertexInput v) {
				UNITY_SETUP_INSTANCE_ID(v);
				SetUpSpriteInstanceProperties();
				v.vertex.xyz = UnityFlipSprite(v.vertex.xyz, unity_SpriteProps.xy);
				v.vertexColor *= unity_SpriteColor;
				VertexOutput o = (VertexOutput)0;
				o.uv0 = v.texcoord0;
				o.vertexColor = v.vertexColor;
				o.normalDir = TransformObjectToWorldNormal(v.normal);
				o.tangentDir = normalize(mul(unity_ObjectToWorld, float4(v.tangent.xyz, 0.0)).xyz);
				o.bitangentDir = normalize(cross(o.normalDir, o.tangentDir) * v.tangent.w);
				o.posWorld = mul(unity_ObjectToWorld, v.vertex);

				o.pos = TransformObjectToHClip(v.vertex.xyz);
				#ifdef PIXELSNAP_ON
					o.pos = SnapToPixel(o.pos);
				#endif
				return o;
			}
			float4 frag(VertexOutput i) : SV_Target {

				i.normalDir = normalize(i.normalDir);
				half2 UVtoTex = (i.uv0*1.0);
				half3 _RefractionNormal_var = UnpackNormal(tex2D(_RefractionNormal,TRANSFORM_TEX(UVtoTex, _RefractionNormal)));
				half2 sceneUVs = GetNormalizedScreenSpaceUV(i.pos) + (_RefractionNormal_var.rgb.rg*(_RefractionStrength*0.2));
				half3x3 tangentTransform = half3x3(i.tangentDir, i.bitangentDir, i.normalDir);
				half3 viewDirection = normalize(_WorldSpaceCameraPos.xyz - i.posWorld.xyz);
				half3 normalLocal = lerp(half3(0,0,1),_RefractionNormal_var.rgb,_RefractionStrength);
				half3 normalDirection = normalize(mul(normalLocal, tangentTransform));
				half3 lightDirection = GetMainLight().direction;

				half3 halfDirection = normalize(viewDirection + lightDirection);

				half attenuation = 1;
				half3 attenColor = attenuation * GetMainLight().color;

				// Specular
				half gloss = 0.5;
				half specPow = exp2(gloss * 10.0 + 1.0);
				half NdotL = max(0, dot(normalDirection, lightDirection));
				half3 specularColor = half3(_RefractionNormal_var.r,_RefractionNormal_var.r,_RefractionNormal_var.r);
				half3 directSpecular = (floor(attenuation) * GetMainLight().color) * pow(max(0,dot(halfDirection,normalDirection)),specPow)*specularColor;
				half3 specular = directSpecular;

				// Diffuse
				NdotL = max(0.0,dot(normalDirection, lightDirection));
				half3 directDiffuse = max(0.0, NdotL) * attenColor;
				half3 ambience = SampleSH(i.normalDir);

				half4 _MainTex_var = tex2D(_MainTex, i.uv0.rg);
				_MainTex_var.rgb *= (_Color.rgb * i.vertexColor.rgb);
				half3 diffuse = _MainTex_var.rgb * (directDiffuse + ambience);

				// Emission
				half3 emissive = (_EmissionStrength * _MainTex_var.rgb);

				// Final diffuse Color
				half3 finalDiffuseColor = diffuse + specular + emissive;
				#if defined(_ADDITIONAL_LIGHTS)
					uint lightCount = GetAdditionalLightsCount();
					LIGHT_LOOP_BEGIN(lightCount)
						Light light = GetAdditionalLight(lightIndex, i.posWorld.xyz);
						half incidence = saturate(dot(i.normalDir, light.direction));
						finalDiffuseColor += _MainTex_var.rgb * incidence * light.color * light.distanceAttenuation;
					LIGHT_LOOP_END
				#endif
				//Grab Scene Frame to Texture and tint it
				half3 sceneColor = SAMPLE_TEXTURE2D_X(_NGSSceneColor, sampler_LinearClamp, sceneUVs).rgb;
				sceneColor *= (_Color.rgb * i.vertexColor.rgb);

				half alphaCombined = (_MainTex_var.a * _Color.a * i.vertexColor.a);
				return half4(lerp(sceneColor.rgb, finalDiffuseColor, _SpriteBlending), alphaCombined);
			}
			ENDHLSL
		}
	}
	FallBack Off
	CustomEditor "NGSMaterialInspectorGeneric"
}
