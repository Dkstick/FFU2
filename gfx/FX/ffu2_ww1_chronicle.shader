VertexStruct VS_INPUT
{
	float3 vPosition : POSITION;
	float2 vTexCoord : TEXCOORD0;
};

ConstantBuffer( 0, 0 )
{
	float4x4 WorldViewProjectionMatrix;
	float4 Color;
	float2 Offset;
	float2 NextOffset;
	float Time;
	float AnimationTime;
};

VertexStruct VS_OUTPUT
{
	float4 vPosition : PDX_POSITION;
	float2 vTexCoord : TEXCOORD0;
};

PixelShader =
{
	Samplers =
	{
		MapTexture =
		{
			Index = 0
			MagFilter = "Linear"
			MinFilter = "Linear"
			MipFilter = "None"
			AddressU = "Clamp"
			AddressV = "Clamp"
		}
	}
}

VertexShader =
{
	MainCode VertexShader
	[[
		VS_OUTPUT main(const VS_INPUT v)
		{
			VS_OUTPUT Out;
			Out.vPosition = mul(WorldViewProjectionMatrix, float4(v.vPosition.xyz, 1.0));
			Out.vTexCoord = v.vTexCoord;
			return Out;
		}
	]]
}

PixelShader =
{
	Code
	[[
		// 572 unique 312x176 (16:9) frames (4 chapters x 143 frames) packed across 13 cols x 22 rows x 2 DXT5 channels (G, A) in 4056x3872 DDS (14.98 MB)
		float SampleChronicleFrame(float2 uv, float frameIdx)
		{
			float tileIdx = floor(frameIdx * 0.5);
			float chIdx   = fmod(frameIdx, 2.0);
			float colIdx  = fmod(tileIdx, 13.0);
			float rowIdx  = floor(tileIdx / 13.0);
			float2 c = clamp(uv, float2(0.004, 0.006), float2(0.996, 0.994));
			float2 atlasUV = float2(
				(colIdx + c.x) / 13.0,
				(rowIdx + c.y) / 22.0
			);
			float4 s = tex2D(MapTexture, atlasUV);
			return (chIdx < 0.5) ? s.g : s.a;
		}

		float SampleChapterFrame(float2 uv, float chapIdx, float fFloat)
		{
			float chapBase = chapIdx * 143.0;
			float fClamped = clamp(fFloat, 0.0, 142.0);
			float f0 = floor(fClamped);
			float f1 = min(f0 + 1.0, 142.0);
			float fFrac = frac(fClamped);
			// True 48 FPS source + linear sub-frame interpolation for 60-240 Hz displays
			float l0 = SampleChronicleFrame(uv, chapBase + f0);
			float l1 = SampleChronicleFrame(uv, chapBase + f1);
			return lerp(l0, l1, fFrac);
		}

		float HashGrain(float2 p, float tStep)
		{
			float h = dot(p, float2(127.1, 311.7)) + tStep * 74.7;
			return frac(sin(h) * 43758.5453);
		}
	]]

	MainCode PixelShaderChronicle
	[[
		float4 main(VS_OUTPUT input) : PDX_COLOR
		{
			float t = max(Time, 0.0);
			float2 rawUV = input.vTexCoord;

			// Map the visible 16:9 viewport (v in [0.125..0.875] of 1920x1440) 1:1 onto our 312x176 (16:9) cinema frame
			float v169 = (rawUV.y - 0.125) / 0.75;
			float inFrame = step(0.0, v169) * step(v169, 1.0);
			float2 vidUV = float2(rawUV.x, saturate(v169));

			// 4 distinct chapters x 143 real frames @ true 48.0 FPS (10.6s loop) with 16-frame (0.33s) live-motion cross-dissolve
			float totalFrames = t * 48.0;
			float stepFrames = 127.0;
			float chapTotal = floor(totalFrames / stepFrames);
			float inChapFrame = fmod(totalFrames, stepFrames);
			float curChap = fmod(chapTotal, 4.0);
			float nextChap = fmod(chapTotal + 1.0, 4.0);

			float curFrame = 16.0 + inChapFrame;
			float luma = SampleChapterFrame(vidUV, curChap, curFrame);

			// Live-motion cross-dissolve: incoming chapter advances frames 0..16 seamlessly into frame 16 on chapter flip
			if (curFrame > 127.0)
			{
				float nextFrame = curFrame - 127.0;
				float xfade = smoothstep(0.0, 16.0, nextFrame);
				float nextLuma = SampleChapterFrame(vidUV, nextChap, nextFrame);
				luma = lerp(luma, nextLuma, xfade);
			}

			// Crisp, authentic 35mm silver-nitrate archival grading + fine 60Hz film grain
			float tStep = floor(t * 60.0);
			float grain = (HashGrain(floor(rawUV * float2(960.0, 720.0)), tStep) - 0.5) * 0.045;
			float lumaGrained = saturate(luma + grain);

			// Warm monochrome archival WW1 newsreel palette
			float3 col = float3(
				lumaGrained * 1.04,
				lumaGrained * 0.98,
				lumaGrained * 0.87
			);

			// Subtle dark cinema vignette so UI buttons & title read with crisp contrast
			float2 vc = (vidUV - 0.5) * float2(1.18, 1.25);
			float vig = saturate(1.0 - dot(vc, vc) * 0.52);
			col *= lerp(0.42, 1.04, vig);

			// Soft cinema bars if displayed on a 4:3 monitor outside 16:9 area
			col *= lerp(0.06, 1.0, inFrame);

			return float4(saturate(col), 1.0) * Color;
		}
	]]
}

BlendState BlendState
{
	BlendEnable = yes
	SourceBlend = "src_alpha"
	DestBlend = "inv_src_alpha"
}

Effect Up      { VertexShader = "VertexShader" PixelShader = "PixelShaderChronicle" }
Effect Down    { VertexShader = "VertexShader" PixelShader = "PixelShaderChronicle" }
Effect Disable { VertexShader = "VertexShader" PixelShader = "PixelShaderChronicle" }
Effect Over    { VertexShader = "VertexShader" PixelShader = "PixelShaderChronicle" }
