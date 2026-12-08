Includes = {
	"ffu2_ww1_map.fxh"
}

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
	MainCode PixelShaderNight
	[[
		void AddArtillerySiteNight(
			float2 uv, float2 sitePos, float seed, float t,
			inout float3 accumRGB, inout float smokeAlpha, inout float3 smokeCol, inout float3 groundGlow)
		{
			float cycle = frac(t * 0.34 + seed);
			float2 gd = float2((uv.x - sitePos.x) * ASPECT_XY, uv.y - sitePos.y);
			float dist2 = dot(gd, gd);
			float emberHalo = exp(-dist2 / 0.0014);

			if (cycle < 0.44)
			{
				float life = cycle / 0.44;
				float fade = sin(life * PI);
				groundGlow += float3(1.0, 0.42, 0.10) * emberHalo * fade * 0.65;

				float scale = 0.024 + 0.024 * pow(max(life, 0.0001), 0.55);
				float2 d = gd / scale;
				if (abs(d.x) < 0.49 && abs(d.y) < 0.49)
				{
					float4 ex = tex2D(MapTexture, FxToAtlasUV(d + 0.5, float2(0.0, 0.0)));
					float intensity = fade * (1.55 - 0.5 * life);
					accumRGB += ex.rgb * ex.a * intensity * float3(1.25, 0.92, 0.62);
				}
			}
			else
			{
				groundGlow += float3(0.75, 0.24, 0.05) * emberHalo * (0.14 + 0.08 * sin(t * 5.0 + seed * 12.0));
			}

			float sCycle = frac(t * 0.22 + seed * 1.37 + 0.15);
			float2 smokeOrigin = sitePos + float2(0.004 * sCycle, -0.016 * sCycle);
			float sScale = 0.031 + 0.025 * sCycle;
			float2 sd = float2((uv.x - smokeOrigin.x) * ASPECT_XY, uv.y - smokeOrigin.y) / sScale;
			if (abs(sd.x) < 0.49 && abs(sd.y) < 0.49)
			{
				float4 sm = tex2D(MapTexture, FxToAtlasUV(sd + 0.5, float2(1.0, 0.0)));
				float sFade = sin(sCycle * PI) * 0.50;
				float3 warmSmoke = sm.rgb * float3(0.85, 0.70, 0.58);
				smokeCol = lerp(smokeCol, warmSmoke, sm.a * sFade);
				smokeAlpha = max(smokeAlpha, sm.a * sFade);
			}
		}

		float4 main(VS_OUTPUT input) : PDX_COLOR
		{
			float t = Time;
			float2 rawUV = input.vTexCoord;
			float4 baseSide = tex2D(MapTexture, SideMaskToAtlasUV(rawUV));
			float2 uv = ComputeMapUV(rawUV, t, baseSide.r);

			float4 mapSample = tex2D(MapTexture, MapToAtlasUV(uv));
			float4 sideMask = tex2D(MapTexture, SideMaskToAtlasUV(uv));
			float4 arrows = tex2D(MapTexture, ArrowsToAtlasUV(uv));

			float frontGrad = mapSample.a;
			float landMask = smoothstep(0.05, 0.22, sideMask.r);
			float warzone = sideMask.g;
			float vignette = sideMask.b;

			float breathe = 0.93 + 0.07 * sin(t * 0.55);
			float lamp = saturate(vignette * breathe);
			float3 lampTint = lerp(float3(0.46, 0.54, 0.72), float3(1.26, 1.12, 0.92), lamp);
			float3 col = mapSample.rgb * lampTint;

			// 1. Glowing Ember Frontline Evolution
			float campaignPhase = 0.50 + 0.17 * sin(t * 0.19) + 0.05 * sin(t * 0.43);
			float frontDist = abs(frontGrad - campaignPhase);
			float frontRibbon = exp(-(frontDist * frontDist) / (0.011 * 0.011)) * landMask;
			float contestedGlow = exp(-(frontDist * frontDist) / (0.045 * 0.045)) * landMask;

			float frontNoise = tex2D(MapTexture, NoiseToAtlasUV(uv * 9.0 + float2(t * 0.02, -t * 0.015))).r;
			float dash = 0.75 + 0.25 * sin((uv.x + uv.y) * 220.0 - t * 2.2);
			col += float3(0.32, 0.09, 0.03) * contestedGlow * 0.45;
			float3 emberLine = lerp(float3(0.85, 0.22, 0.08), float3(1.00, 0.55, 0.16), frontNoise);
			col = lerp(col, emberLine, saturate(frontRibbon * 0.88 * dash));

			// 2. Hand-Drawn Staff-Map Battleplan Arrows (Matte Pigment, Paper Grain, No Iridescent Glow)
			CompositeBattleplanArrows(MapTexture, uv, arrows, t, 1.0, col);

			// 2b. Sailing WW1 Warships & Naval Skirmishes (Open Sea Patrols)
			AddSailingShip(MapTexture, uv, float2(0.270, 0.340), float2(0.345, 0.385),  8.0, 0.054, 0.032, 0.12, t, 1.0, col); // North Sea Grand Fleet BB
			AddSailingShip(MapTexture, uv, float2(0.358, 0.405), float2(0.308, 0.378),  8.0, 0.050, 0.036, 0.62, t, 1.0, col); // North Sea High Seas Fleet BB
			AddSailingShip(MapTexture, uv, float2(0.300, 0.275), float2(0.365, 0.320),  9.0, 0.042, 0.045, 0.34, t, 1.0, col); // North Sea Patrol DD
			AddSailingShip(MapTexture, uv, float2(0.085, 0.480), float2(0.145, 0.560), 10.0, 0.040, 0.038, 0.78, t, 1.0, col); // Atlantic U-Boat
			AddSailingShip(MapTexture, uv, float2(0.135, 0.625), float2(0.195, 0.680),  9.0, 0.042, 0.042, 0.21, t, 1.0, col); // Bay of Biscay Escort DD
			AddSailingShip(MapTexture, uv, float2(0.535, 0.365), float2(0.580, 0.310),  9.0, 0.040, 0.040, 0.55, t, 1.0, col); // Baltic Cruiser/DD
			AddSailingShip(MapTexture, uv, float2(0.315, 0.840), float2(0.385, 0.810),  8.0, 0.050, 0.030, 0.41, t, 1.0, col); // Western Med Dreadnought
			AddSailingShip(MapTexture, uv, float2(0.545, 0.815), float2(0.598, 0.842),  9.0, 0.040, 0.044, 0.87, t, 1.0, col); // Ionian / Otranto DD
			AddSailingShip(MapTexture, uv, float2(0.805, 0.695), float2(0.895, 0.718),  8.0, 0.050, 0.031, 0.29, t, 1.0, col); // Black Sea Dreadnought
			AddSailingShip(MapTexture, uv, float2(0.885, 0.735), float2(0.815, 0.715), 10.0, 0.038, 0.039, 0.73, t, 1.0, col); // Black Sea Submarine
			AddNavalSkirmishBadge(MapTexture, uv, float2(0.326, 0.382), 0.18, t, 1.0, col); // Jutland clash
			AddNavalSkirmishBadge(MapTexture, uv, float2(0.850, 0.716), 0.64, t, 1.0, col); // Black Sea skirmish

			// 3. Drifting Night Fog & Illuminated War Smoke
			float nCloud = tex2D(MapTexture, NoiseToAtlasUV(uv * float2(1.6, 1.2) + float2(t * 0.011, -t * 0.006))).r;
			float nWar   = tex2D(MapTexture, NoiseToAtlasUV(uv * float2(3.8, 3.0) - float2(t * 0.018, t * 0.012))).g;
			float cloudAmt = smoothstep(0.45, 0.92, nCloud) * 0.08;
			float warSmokeAmt = smoothstep(0.35, 0.88, nWar) * warzone * 0.28;
			col = lerp(col, float3(0.28, 0.34, 0.44), cloudAmt);
			col = lerp(col, float3(0.22, 0.16, 0.14), warSmokeAmt);

			// 4. Native HoI4 Artillery Flashes, Ground Illumination, Smoke & Battle Markers
			float3 fxAdd = float3(0.0, 0.0, 0.0);
			float fxSmokeA = 0.0;
			float3 fxSmokeCol = float3(0.25, 0.20, 0.18);
			float3 groundGlow = float3(0.0, 0.0, 0.0);

			AddArtillerySiteNight(uv, float2(0.362, 0.530), 0.11, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.360, 0.563), 0.47, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.378, 0.607), 0.82, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.600, 0.360), 0.29, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.619, 0.426), 0.63, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.648, 0.505), 0.19, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.685, 0.523), 0.74, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.487, 0.668), 0.38, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.461, 0.680), 0.91, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.633, 0.742), 0.54, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);
			AddArtillerySiteNight(uv, float2(0.644, 0.829), 0.06, t, fxAdd, fxSmokeA, fxSmokeCol, groundGlow);

			col += groundGlow * landMask;
			col = lerp(col, fxSmokeCol, saturate(fxSmokeA));
			col += fxAdd;

			// 4b. Animated Frontline Division Assaults (Real FFU2 1914 Flags + HOI4 NATO Counters)
			AddDivisionSkirmish(MapTexture, uv, float2(0.326, 0.568), float2(0.376, 0.556), 2.0, 0.0, 0.12, 0.15, t, 1.0, col); // Somme: ENG vs GER
			AddDivisionSkirmish(MapTexture, uv, float2(0.390, 0.604), float2(0.340, 0.618), 0.0, 1.0, 0.48, 0.14, t, 1.0, col); // Verdun: GER vs FRA
			AddDivisionSkirmish(MapTexture, uv, float2(0.654, 0.352), float2(0.604, 0.374), 3.0, 0.0, 0.27, 0.13, t, 1.0, col); // Tannenberg: RUS vs GER
			AddDivisionSkirmish(MapTexture, uv, float2(0.598, 0.428), float2(0.650, 0.422), 0.0, 3.0, 0.73, 0.16, t, 1.0, col); // Poland: GER vs RUS
			AddDivisionSkirmish(MapTexture, uv, float2(0.690, 0.504), float2(0.638, 0.538), 3.0, 4.0, 0.05, 0.14, t, 1.0, col); // Galicia: RUS vs AUS
			AddDivisionSkirmish(MapTexture, uv, float2(0.450, 0.710), float2(0.498, 0.672), 5.0, 4.0, 0.61, 0.15, t, 1.0, col); // Isonzo: ITA vs AUS
			AddDivisionSkirmish(MapTexture, uv, float2(0.614, 0.714), float2(0.648, 0.766), 4.0, 7.0, 0.35, 0.13, t, 1.0, col); // Serbia: AUS vs SER
			AddDivisionSkirmish(MapTexture, uv, float2(0.708, 0.848), float2(0.752, 0.822), 2.0, 6.0, 0.84, 0.14, t, 1.0, col); // Gallipoli: ENG vs TUR

			// 5. Dynamic Ink-Drop Portals (EXCLUSIVELY on Night Map, Lossless 204x168 WW1 Video + Shadows)
			CompositeDynamicInkDrop(MapTexture, rawUV, 0.0, 0.0, t, 1.0, col);
			CompositeDynamicInkDrop(MapTexture, rawUV, 1.0, 4.5, t, 1.0, col);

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

Effect Up   { VertexShader = "VertexShader" PixelShader = "PixelShaderNight" }
Effect Down { VertexShader = "VertexShader" PixelShader = "PixelShaderNight" }
Effect Disable { VertexShader = "VertexShader" PixelShader = "PixelShaderNight" }
Effect Over { VertexShader = "VertexShader" PixelShader = "PixelShaderNight" }
