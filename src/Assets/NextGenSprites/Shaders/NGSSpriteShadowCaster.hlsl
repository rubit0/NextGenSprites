float3 _LightDirection;
float3 _LightPosition;

struct VertexInput {
	float4 vertex : POSITION;
	float3 normal : NORMAL;
	float2 texcoord0 : TEXCOORD0;
	float4 vertexColor : COLOR;
	UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct VertexOutput {
	float4 pos : SV_POSITION;
	float2 uv0 : TEXCOORD1;
	float4 vertexColor : COLOR;
};
VertexOutput vert (VertexInput v) {
	UNITY_SETUP_INSTANCE_ID(v);
	SetUpSpriteInstanceProperties();
	// Shadow draws can omit the sprite per-draw data in the Universal Renderer.
	if (all(abs(unity_SpriteProps.xy) > 0))
	{
		v.vertex.xyz = UnityFlipSprite(v.vertex.xyz, unity_SpriteProps.xy);
		v.vertexColor *= unity_SpriteColor;
	}
	VertexOutput o = (VertexOutput)0;
	o.uv0 = v.texcoord0;

	//Scroll UV
	#if SPRITE_SCROLLING_ON
		o.uv0 = ScrollUV(o.uv0, _Layer0ScrollingX, _Layer0ScrollingY);
	#endif

	o.vertexColor = v.vertexColor * float4(_Color.rgb, _Color.a);
	float3 positionWS = TransformObjectToWorld(v.vertex.xyz);
	float3 normalWS = TransformObjectToWorldNormal(v.normal);
	#if defined(_CASTING_PUNCTUAL_LIGHT_SHADOW)
		float3 lightDirection = normalize(_LightPosition - positionWS);
	#else
		float3 lightDirection = _LightDirection;
	#endif
	o.pos = ApplyShadowClamping(TransformWorldToHClip(ApplyShadowBias(positionWS, normalWS, lightDirection)));
	return o;
}
float4 frag(VertexOutput i) : SV_Target {
	#if DISSOLVE_ON
		half4 _DissolveTex_var = tex2D(_DissolveTex, TRANSFORM_TEX(i.uv0, _DissolveTex));
		clip(DissolveClip(_DissolveTex_var.r, _DissolveBlend));
	#endif
	half alpha = tex2D(_MainTex, TRANSFORM_TEX(i.uv0, _MainTex)).a * i.vertexColor.a;
	clip(alpha - 0.5);
	return 0;
}
