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
   // Four static frames encode clipping at the muzzle and the target, not animation poses.
   float mode = floor(Offset.x * 4.0 + 0.5);
   // The GUI vertex UV is frame-local; Offset selects the clipping mode.
   float2 localUV = float2((v.vTexCoord1.x - Offset.x) * 4.0, v.vTexCoord1.y - Offset.y);
   float mask = 1.0;
   if (mode == 1.0 || mode == 3.0) mask *= step(30.0 / 72.0, localUV.x);
   if (mode == 2.0 || mode == 3.0) mask *= step(localUV.x, 0.5);
   float2 uv = float2(frac(localUV.x - Time * 2.0) * 0.25, localUV.y);
   float4 color = tex2D(MapTexture, uv) * Color;
   color.a *= mask;
   return color;
		}
	]]

	MainCode PixelShaderDown
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
   // Four static frames encode clipping at the muzzle and the target, not animation poses.
   float mode = floor(Offset.x * 4.0 + 0.5);
   // The GUI vertex UV is frame-local; Offset selects the clipping mode.
   float2 localUV = float2((v.vTexCoord1.x - Offset.x) * 4.0, v.vTexCoord1.y - Offset.y);
   float mask = 1.0;
   if (mode == 1.0 || mode == 3.0) mask *= step(30.0 / 72.0, localUV.x);
   if (mode == 2.0 || mode == 3.0) mask *= step(localUV.x, 0.5);
   float2 uv = float2(frac(localUV.x - Time * 2.0) * 0.25, localUV.y);
   float4 color = tex2D(MapTexture, uv) * Color;
   color.a *= mask;
   return color;
		}
	]]

	MainCode PixelShaderDisable
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
   // Four static frames encode clipping at the muzzle and the target, not animation poses.
   float mode = floor(Offset.x * 4.0 + 0.5);
   // The GUI vertex UV is frame-local; Offset selects the clipping mode.
   float2 localUV = float2((v.vTexCoord1.x - Offset.x) * 4.0, v.vTexCoord1.y - Offset.y);
   float mask = 1.0;
   if (mode == 1.0 || mode == 3.0) mask *= step(30.0 / 72.0, localUV.x);
   if (mode == 2.0 || mode == 3.0) mask *= step(localUV.x, 0.5);
   float2 uv = float2(frac(localUV.x - Time * 2.0) * 0.25, localUV.y);
   float4 color = tex2D(MapTexture, uv) * Color;
   color.a *= mask;
   return color;
		}
	]]

	MainCode PixelShaderOver
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
   // Four static frames encode clipping at the muzzle and the target, not animation poses.
   float mode = floor(Offset.x * 4.0 + 0.5);
   // The GUI vertex UV is frame-local; Offset selects the clipping mode.
   float2 localUV = float2((v.vTexCoord1.x - Offset.x) * 4.0, v.vTexCoord1.y - Offset.y);
   float mask = 1.0;
   if (mode == 1.0 || mode == 3.0) mask *= step(30.0 / 72.0, localUV.x);
   if (mode == 2.0 || mode == 3.0) mask *= step(localUV.x, 0.5);
   float2 uv = float2(frac(localUV.x - Time * 2.0) * 0.25, localUV.y);
   float4 color = tex2D(MapTexture, uv) * Color;
   color.a *= mask;
   return color;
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

