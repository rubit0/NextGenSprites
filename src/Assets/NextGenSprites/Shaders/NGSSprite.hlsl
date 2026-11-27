#ifndef NGS_SPRITE_INCLUDED
#define NGS_SPRITE_INCLUDED

float4 SnapToPixel(float4 positionCS)
{
	float2 halfResolution = _ScreenParams.xy * 0.5;
	float2 pixel = round(positionCS.xy / positionCS.w * halfResolution);
	positionCS.xy = pixel / halfResolution * positionCS.w;
	return positionCS;
}

#endif
