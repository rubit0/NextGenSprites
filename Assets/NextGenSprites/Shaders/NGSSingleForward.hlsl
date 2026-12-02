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
VertexOutput vert (VertexInput v) {
	UNITY_SETUP_INSTANCE_ID(v);
	SetUpSpriteInstanceProperties();
	v.vertex.xyz = UnityFlipSprite(v.vertex.xyz, unity_SpriteProps.xy);
	v.vertexColor *= unity_SpriteColor;
	VertexOutput o = (VertexOutput)0;
	o.uv0 = v.texcoord0;

	//Scroll UV
	#if SPRITE_SCROLLING_ON
		o.uv0 = ScrollUV(o.uv0, _Layer0ScrollingX, _Layer0ScrollingY);
	#endif

	o.normalDir = TransformObjectToWorldNormal(v.normal);

	o.posWorld = mul(unity_ObjectToWorld, v.vertex);
	o.pos = TransformObjectToHClip(v.vertex.xyz);

	//Flip Normals if double sided
	#if DOUBLESIDED_ON
		half3 viewDirection = normalize(_WorldSpaceCameraPos.xyz - o.posWorld.xyz);
		half nSign = sign(dot(viewDirection, o.normalDir));
		o.normalDir *= nSign;
	#endif

	//Tangents for Normal mapping
	#if CURVATURE_ON
		o.tangentDir = normalize( mul( unity_ObjectToWorld, float4( v.tangent.xyz, 0.0 ) ).xyz );
		o.bitangentDir = normalize(cross(o.normalDir, o.tangentDir) * v.tangent.w);
	#endif

	//Vertex Lighting
	half3 lightDirection = GetMainLight().direction;
	half NdotL = max(0, dot(o.normalDir, lightDirection));
	float3 diffuse = 1 * GetMainLight().color * NdotL;
	float3 surface = diffuse + SampleSH(o.normalDir);
	o.vertexColor = v.vertexColor * float4(surface * _Color.rgb, _Color.a);

	#ifdef PIXELSNAP_ON
		o.pos = SnapToPixel(o.pos);
	#endif

	return o;
}

float4 frag(VertexOutput i) : SV_Target {
	#if defined(NGS_RECEIVE_SHADOWS)
		half shadowAttenuation = GetMainLight(TransformWorldToShadowCoord(i.posWorld.xyz)).shadowAttenuation;
	#else
		const half shadowAttenuation = 1;
	#endif
	//Define empty variables to reduce conditional logic
	half3 emissive = 0;
	half3 specular = 0;
	half3 normalDirection = normalize(i.normalDir);

	//Texture to RGBA
	#if SPRITE_MULTILAYER_ON
		half _time = _Time.w;

		half2 layer1UV = ScrollUV(i.uv0, _Layer1ScrollingX, _Layer1ScrollingY);
		half2 layer2UV = ScrollUV(i.uv0, _Layer2ScrollingX, _Layer2ScrollingY);
		half2 layer3UV = ScrollUV(i.uv0, _Layer3ScrollingX, _Layer3ScrollingY);

		//Layer 0 / Main Sprite
		half4 _MainTex_var = tex2D(_MainTex, TRANSFORM_TEX(i.uv0, _MainTex));

		//Use MainTex as canvas for the additional layers
		half3 canvas = _MainTex_var.rgb * i.vertexColor.rgb;

		//Layer 1
		half4 layer1Tex = tex2D(_Layer1, TRANSFORM_TEX(layer1UV, _Layer1));
		layer1Tex.rgb = BlendWithCanvas(layer1Tex, canvas, _Layer1Color.rgb);

		//Apply stencil by the Red channel
		#if SPRITE_STENCIL_ON
			half3 stencil = tex2D(_StencilMask, TRANSFORM_TEX(i.uv0, _StencilMask)).rgb;
			layer1Tex.rgb = lerp(canvas, layer1Tex.rgb, stencil.r);
		#endif

		canvas = lerp(canvas, layer1Tex.rgb, _Layer1Opacity);

		//Layer2
		half4 layer2Tex = tex2D(_Layer2, TRANSFORM_TEX(layer2UV, _Layer2));
		layer2Tex.rgb = BlendWithCanvas(layer2Tex, canvas, _Layer2Color.rgb);

		//Apply stencil by the Green channel
		#if SPRITE_STENCIL_ON
			layer2Tex.rgb = lerp(canvas, layer2Tex.rgb, stencil.g);
		#endif

		canvas = lerp(canvas, layer2Tex.rgb, _Layer2Opacity);

		//Layer3
		half4 layer3Tex = tex2D(_Layer3, TRANSFORM_TEX(layer3UV, _Layer3));
		layer3Tex.rgb = BlendWithCanvas(layer3Tex, canvas, _Layer3Color.rgb);

		//Apply stencil by the Blue channel
		#if SPRITE_STENCIL_ON
			layer3Tex.rgb = lerp(canvas, layer3Tex.rgb, stencil.b);
		#endif

		canvas = lerp(canvas, layer3Tex.rgb, _Layer3Opacity);

		#if HSB_TINT_ON
			canvas = ConvertToHSB(canvas, _HSBC);
		#endif

		//Result
		half3 diffuseColor = canvas * i.vertexColor.rgb * shadowAttenuation;
	#else
		//Just tint
		half4 _MainTex_var = tex2D(_MainTex, TRANSFORM_TEX(i.uv0, _MainTex));

		#if HSB_TINT_ON
			_MainTex_var.rgb = ConvertToHSB(_MainTex_var.rgb, _HSBC);
		#endif

		half3 diffuseColor = _MainTex_var.rgb * i.vertexColor.rgb  * shadowAttenuation;
	#endif

	//Get Viewdirection
	#if CURVATURE_ON ||  REFLECTION_ON || DOUBLESIDED_ON || TRANSMISSION_ON
		half3 viewDirection = normalize(_WorldSpaceCameraPos.xyz - i.posWorld.xyz);
		half3 lightDirection = GetMainLight().direction;
	#endif

	//Curvature
	#if CURVATURE_ON
		half3 _BumpMap_var = UnpackNormal(tex2D (_BumpMap, TRANSFORM_TEX(i.uv0, _BumpMap)));
		half3 normalLocal = lerp(half3 (0, 0, 1), _BumpMap_var.rgb, _CurvatureDepth);
		half3x3 tangentTransform = half3x3(i.tangentDir, i.bitangentDir, i.normalDir);
		normalDirection = normalize(mul (normalLocal, tangentTransform));
		half gloss = (_Specular * -1.0 + 1.0);
		half specPow = exp2(gloss * 10.0 + 1.0);
		half3 halfDirection = normalize (viewDirection + lightDirection);

		specular = (1 * GetMainLight().color) * pow(max (0, dot( halfDirection, normalDirection)), specPow) * _SpecColor.rgb;
	#endif

	//Apply perburted Normals if Curvature or Transmission on
	#if CURVATURE_ON || TRANSMISSION_ON
		half NdotL = max(0, dot(normalDirection, lightDirection));
		diffuseColor *= max(0.0, NdotL);
	#endif

	//Transmission
	#if TRANSMISSION_ON
		half4 _TransmissionTex_var = tex2D(_TransmissionTex, TRANSFORM_TEX(i.uv0, _TransmissionTex));
		half density = (_TransmissionDensity * -1) + 1;
		half3 backLight = ((-NdotL + 1) * 5) * lerp(diffuseColor, _TransmissionTex_var.rgb, density);
		//Multiply by _LightColor since in backlighting the MainTex is pure black
		diffuseColor += (backLight * GetMainLight().color);
	#endif

	//Reflection
	#if REFLECTION_ON
		half3 viewReflectDirection = reflect( -viewDirection, normalDirection );
		half4 objPos = mul ( unity_ObjectToWorld, half4(0, 0, 0, 1) );
		half2 ScrollUV = (half2((_ReflectionScrollingX * objPos.r * 0.05), (0.05 * objPos.g * _ReflectionScrollingY)) + (viewReflectDirection.rg * 0.5 + 0.5));
		half4 _ReflectionTex_var = tex2Dlod(_ReflectionTex, half4(TRANSFORM_TEX(ScrollUV, _ReflectionTex), 0.0, _ReflectionBlur));
		half4 _ReflectionMask_var = tex2D(_ReflectionMask, TRANSFORM_TEX(i.uv0, _ReflectionMask));
		half3 ReflectionMasked = _ReflectionStrength * _ReflectionMask_var.rgb;
		diffuseColor = lerp(diffuseColor, _ReflectionTex_var.rgb, ReflectionMasked);
		#if EMISSION_ON
			half4 _Illum_var = tex2D(_Illum, TRANSFORM_TEX(i.uv0, _Illum));
			emissive = (_EmissionStrength * diffuseColor * _EmissionTint.rgb) * _Illum_var.rgb;
		#endif
	#endif

	//Emission
	#if EMISSION_ON
		#if EMISSION_PULSE_ON
			half3 _IllumMask = tex2D(_Illum, TRANSFORM_TEX(i.uv0, _Illum)).rgb;
			half3 IllumLayer1 = _EmissionTint.rgb * (lerp(_IllumMask.r, _IllumMask.r * abs(sin(_Time.y * _EmissionPulseSpeed1)), _EmissionBlendAnimation1)) * _EmissionStrength;
			half3 IllumLayer2 = _EmissionTint2.rgb * (lerp(_IllumMask.g, _IllumMask.g * abs(sin(_Time.y * _EmissionPulseSpeed2)), _EmissionBlendAnimation2)) * _EmissionStrength2;
			half3 IllumLayer3 = _EmissionTint3.rgb * (lerp(_IllumMask.b, _IllumMask.b * abs(sin(_Time.y * _EmissionPulseSpeed3)), _EmissionBlendAnimation3)) * _EmissionStrength3;
			half3 IllumCol = IllumLayer1 + IllumLayer2 + IllumLayer3;
			emissive = (_MainTex_var.rgb * IllumCol);
		#else
			half3 _IllumMask = tex2D(_Illum, TRANSFORM_TEX(i.uv0, _Illum)).rgb;
			half3 IllumLayer1 = _EmissionTint.rgb * _IllumMask.r * _EmissionStrength;
			half3 IllumLayer2 = _EmissionTint2.rgb * _IllumMask.g * _EmissionStrength2;
			half3 IllumLayer3 = _EmissionTint3.rgb * _IllumMask.b * _EmissionStrength3;
			half3 IllumCol = IllumLayer1+ IllumLayer2 + IllumLayer3;
			emissive = (_MainTex_var.rgb * IllumCol);
		#endif
	#endif

	//Dissolve
	#if DISSOLVE_ON
		half4 _DissolveTex_var = tex2D(_DissolveTex, TRANSFORM_TEX(i.uv0, _DissolveTex));
		emissive += DissolveBlending(_DissolveTex_var.r, _DissolveBorderWidth, _DissolveBlend, _DissolveGlowColor.rgb, _DissolveGlowStrength);
	#endif

	//Final Color
	half3 finalColor = diffuseColor + specular + emissive;
	return half4(finalColor, (_MainTex_var.a * i.vertexColor.a));
}
