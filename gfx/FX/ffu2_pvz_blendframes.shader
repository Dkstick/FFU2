Includes = {
	"buttonstate.fxh"
}

PixelShader =
{
	Samplers =
	{
		MapTexture =
		{
			Index = 0
			MagFilter = "linear"
			MinFilter = "linear"
			MipFilter = "None"
			AddressU = "Wrap"
			AddressV = "Clamp"
		}
	}
}


VertexStruct VS_OUTPUT
{
	float4  vPosition : PDX_POSITION;
	float2  vTexCoord1 : TEXCOORD0;
	float2	vTexCoord2 : TEXCOORD1;
};


VertexShader =
{
	MainCode VertexShader
	[[
		VS_OUTPUT main(const VS_INPUT v )
		{
		    VS_OUTPUT Out;
		    Out.vPosition  = mul( WorldViewProjectionMatrix, float4( v.vPosition.xyz, 1 ) );
		
		    Out.vTexCoord1 = v.vTexCoord;
			Out.vTexCoord1 += Offset;
		    Out.vTexCoord2 = v.vTexCoord;
			Out.vTexCoord2 += NextOffset;
		    return Out;
		}
	]]
}

PixelShader =
{
	MainCode PixelShaderUp
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
   float2 uv0 = v.vTexCoord1;
   float2 uv1 = v.vTexCoord2;
   uv0.x = frac(uv0.x); uv1.x = frac(uv1.x);
   float4 a = tex2D(MapTexture, uv0);
   float4 b = tex2D(MapTexture, uv1);
   // Blend premultiplied colors, then restore straight alpha for the GUI blend state.
   float t = saturate(AnimationTime);
   float alpha = lerp(a.a, b.a, t);
   float3 rgb = lerp(a.rgb * a.a, b.rgb * b.a, t) / max(alpha, 0.00001);
   return float4(rgb, alpha) * Color;
		}
	]]

	MainCode PixelShaderDown
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
   float2 uv0 = v.vTexCoord1;
   float2 uv1 = v.vTexCoord2;
   uv0.x = frac(uv0.x); uv1.x = frac(uv1.x);
   float4 a = tex2D(MapTexture, uv0);
   float4 b = tex2D(MapTexture, uv1);
   // Blend premultiplied colors, then restore straight alpha for the GUI blend state.
   float t = saturate(AnimationTime);
   float alpha = lerp(a.a, b.a, t);
   float3 rgb = lerp(a.rgb * a.a, b.rgb * b.a, t) / max(alpha, 0.00001);
   return float4(rgb, alpha) * Color;
		}
	]]

	MainCode PixelShaderDisable
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
   float2 uv0 = v.vTexCoord1;
   float2 uv1 = v.vTexCoord2;
   uv0.x = frac(uv0.x); uv1.x = frac(uv1.x);
   float4 a = tex2D(MapTexture, uv0);
   float4 b = tex2D(MapTexture, uv1);
   // Blend premultiplied colors, then restore straight alpha for the GUI blend state.
   float t = saturate(AnimationTime);
   float alpha = lerp(a.a, b.a, t);
   float3 rgb = lerp(a.rgb * a.a, b.rgb * b.a, t) / max(alpha, 0.00001);
   return float4(rgb, alpha) * Color;
		}
	]]

	MainCode PixelShaderOver
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
   float2 uv0 = v.vTexCoord1;
   float2 uv1 = v.vTexCoord2;
   uv0.x = frac(uv0.x); uv1.x = frac(uv1.x);
   float4 a = tex2D(MapTexture, uv0);
   float4 b = tex2D(MapTexture, uv1);
   // Blend premultiplied colors, then restore straight alpha for the GUI blend state.
   float t = saturate(AnimationTime);
   float alpha = lerp(a.a, b.a, t);
   float3 rgb = lerp(a.rgb * a.a, b.rgb * b.a, t) / max(alpha, 0.00001);
   return float4(rgb, alpha) * Color;
		}
	]]
}


BlendState BlendState
{
	BlendEnable = yes
	SourceBlend = "src_alpha"
	DestBlend = "inv_src_alpha"
}


Effect Up
{
	VertexShader = "VertexShader"
	PixelShader = "PixelShaderUp"
}

Effect Down
{
	VertexShader = "VertexShader"
	PixelShader = "PixelShaderDown"
}

Effect Disable
{
	VertexShader = "VertexShader"
	PixelShader = "PixelShaderDisable"
}

Effect Over
{
	VertexShader = "VertexShader"
	PixelShader = "PixelShaderOver"
}

