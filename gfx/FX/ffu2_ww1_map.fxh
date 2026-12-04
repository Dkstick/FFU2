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

Code
[[
	#define ASPECT_XY 1.3333333
	#define PI 3.14159265
	#define ATLAS_W 2048.0
	#define ATLAS_H 1984.0
	#define MAP_U_SCALE (1920.0 / ATLAS_W)
	#define MAP_V_SCALE (1440.0 / ATLAS_H)

	float2 ComputeMapUV(float2 uv, float t, float elev)
	{
		float2 centered = (uv - 0.5) * 0.945 + 0.5;
		float2 drift = float2(
			sin(t * 0.11) * 0.013 + cos(t * 0.07) * 0.005,
			cos(t * 0.09) * 0.010 + sin(t * 0.05) * 0.004
		);
		float2 parallax = drift * (1.0 + elev * 0.22);
		return clamp(centered + parallax, 0.002, 0.997);
	}

	float2 MapToAtlasUV(float2 uv)
	{
		return float2(clamp(uv.x, 0.001, 0.998) * MAP_U_SCALE, clamp(uv.y, 0.001, 0.998) * MAP_V_SCALE);
	}

	float2 SideMaskToAtlasUV(float2 uv)
	{
		return float2((1921.0 + clamp(uv.x, 0.0, 1.0) * 126.0) / ATLAS_W, clamp(uv.y, 0.001, 0.998) * MAP_V_SCALE);
	}

	float2 ArrowsToAtlasUV(float2 uv)
	{
		return float2((1.0 + clamp(uv.x, 0.0, 1.0) * 510.0) / ATLAS_W, (1441.0 + clamp(uv.y, 0.0, 1.0) * 542.0) / ATLAS_H);
	}

	float2 NoiseToAtlasUV(float2 p)
	{
		return float2((513.0 + frac(p.x) * 254.0) / ATLAS_W, (1441.0 + frac(p.y) * 254.0) / ATLAS_H);
	}

	float2 FxToAtlasUV(float2 localUV, float2 quadIdx)
	{
		float2 c = clamp(localUV, 0.02, 0.98);
		return float2((768.0 + (quadIdx.x + c.x) * 128.0) / ATLAS_W, (1440.0 + (quadIdx.y + c.y) * 128.0) / ATLAS_H);
	}

	float2 InkFieldToAtlasUV(float2 localUV, float useB)
	{
		float baseX = (useB > 0.5) ? 704.0 : 512.0;
		return float2(
			(baseX + 1.0 + clamp(localUV.x, 0.0, 1.0) * 190.0) / ATLAS_W,
			(1697.0 + clamp(localUV.y, 0.0, 1.0) * 190.0) / ATLAS_H
		);
	}

	// Slots 0..7 = FFU2 Division Counters, 8..10 = WW1 Warships, 11 = Naval Combat Badge
	float2 UnitStripToAtlasUV(float2 localUV, float slotIdx)
	{
		float2 c = clamp(localUV, 0.02, 0.98);
		return float2(
			(512.0 + (slotIdx + c.x) * 128.0) / ATLAS_W,
			(1888.0 + c.y * 96.0) / ATLAS_H
		);
	}

	// 60 lossless 204x148 WW1 video frames (3 clips x 20 frames) packed across 5 cols x 3 rows x 4 channels (R,G,B,A)
	float2 NightInkVideoTileUV(float2 uv, float tileIdx)
	{
		float colIdx = fmod(tileIdx, 5.0);
		float rowIdx = floor(tileIdx / 5.0);
		float2 c = clamp(uv, 0.015, 0.985);
		return float2(
			(1024.0 + colIdx * 204.0 + c.x * 204.0) / ATLAS_W,
			(1440.0 + rowIdx * 148.0 + c.y * 148.0) / ATLAS_H
		);
	}
]]

PixelShader =
{
	Code
	[[
		// --- Hand-Drawn Staff-Map Battleplan Arrows (matte wax-pencil/ink pigment, paper grain, ZERO iridescent glow) ---
		void CompositeBattleplanArrows(in sampler2D atlas, float2 uv, float4 arrows, float t, float isNight, inout float3 col)
		{
			// Subtle paper/pencil texture grain sampled from our noise tile
			float paperRough = tex2D(atlas, NoiseToAtlasUV(uv * 15.0)).r;
			float fineGrain  = tex2D(atlas, NoiseToAtlasUV(uv * 36.0)).g;

			// Trench corridor (low range) vs matte hand-drawn dashed offensive objective arcs (high range)
			if (arrows.a > 0.52)
			{
				float objMask = smoothstep(0.55, 0.74, arrows.a) * (0.76 + 0.24 * fineGrain);
				float3 objInk = (isNight > 0.5) ? float3(0.76, 0.66, 0.48) : float3(0.28, 0.22, 0.16);
				col = lerp(col, objInk, objMask * (isNight > 0.5 ? 0.54 : 0.60));
			}
			else if (arrows.a > 0.01)
			{
				float trenchAmt = saturate(arrows.a / 0.44);
				if (isNight > 0.5)
					col += float3(0.24, 0.08, 0.03) * trenchAmt * 0.36;
				else
					col = lerp(col, float3(0.20, 0.14, 0.11), trenchAmt * 0.28);
			}

			// Hand-drawn matte grease-pencil / watercolor-ink Battleplan Arrows
			if (arrows.r > 0.04)
			{
				// Organic hand-sketched edge roughness (like ink soaking into parchment fibers)
				float rInk = arrows.r + (paperRough - 0.5) * 0.085;
				float bodyAlpha = smoothstep(0.09, 0.22, rInk);
				float outline = bodyAlpha * (1.0 - smoothstep(0.27, 0.42, rInk));
				float centerDist = saturate(1.0 - (rInk - 0.30) / 0.70);

				// Historical matte grease-pencil / chalk pigments (crisp on dark terrain, zero neon/iridescence)
				float3 cEntBlue = (isNight > 0.5) ? float3(0.42, 0.62, 0.84) : float3(0.36, 0.58, 0.82);
				float3 cEntTeal = (isNight > 0.5) ? float3(0.42, 0.72, 0.56) : float3(0.38, 0.68, 0.52);
				float3 cCpRed   = (isNight > 0.5) ? float3(0.84, 0.30, 0.24) : float3(0.80, 0.26, 0.20);
				float3 cCpAmber = (isNight > 0.5) ? float3(0.86, 0.62, 0.28) : float3(0.82, 0.56, 0.22);

				float3 inkCol = cEntBlue;
				if (arrows.b > 0.75)      inkCol = cCpAmber;
				else if (arrows.b > 0.48) inkCol = cCpRed;
				else if (arrows.b > 0.22) inkCol = cEntTeal;

				// Subtle matte hand-drawn directional ink hatching (slow steady flow, NO shimmering/gold glow)
				float chevCoord = frac(arrows.g * 7.5 + centerDist * 0.40 - t * 0.26);
				float chevStroke = smoothstep(0.16, 0.26, chevCoord) * (1.0 - smoothstep(0.38, 0.48, chevCoord));

				// Dry-brush / colored-pencil paper grain so terrain softly shows through like drawn chalk/ink
				float pencilTex = 0.82 + 0.18 * fineGrain;
				float3 fillCol = inkCol * (0.94 + 0.12 * paperRough);
				// Drawn chevron strokes are slightly darker, denser ink strokes (matte, zero glow!)
				fillCol = lerp(fillCol, inkCol * 0.64, chevStroke * 0.62);

				// Hand-drawn dark charcoal/ink contour border
				float3 contourCol = inkCol * (isNight > 0.5 ? 0.38 : 0.30);

				float3 drawnCol = lerp(fillCol, contourCol, saturate(outline * 1.15));
				float fillOpacity = (0.58 + 0.20 * chevStroke) * pencilTex;
				float finalAlpha = bodyAlpha * max(fillOpacity, outline * (0.90 * pencilTex));

				col = lerp(col, drawnCol, saturate(finalAlpha * (isNight > 0.5 ? 0.88 : 0.86)));
			}
		}

		// --- Animated Frontline Division Skirmish (HOI4 Division Counters + Tactical Attack Arrow) ---
		void DrawDivisionCounter(
			in sampler2D atlas, float2 uv, float2 pos, float slotIdx,
			float atkGlow, float isNight, inout float3 col)
		{
			// 128x96 tile -> aspect 4:3 (compact tactical map counter)
			float wScale = 0.036;
			float hScale = 0.027;
			float2 d = float2((uv.x - pos.x) * ASPECT_XY / wScale, (uv.y - pos.y) / hScale);
			if (abs(d.x) < 0.49 && abs(d.y) < 0.49)
			{
				float4 sp = tex2D(atlas, UnitStripToAtlasUV(d + 0.5, slotIdx));
				if (sp.a > 0.02)
				{
					float3 tint = (isNight > 0.5) ? float3(1.06, 1.00, 0.94) : float3(1.0, 1.0, 1.0);
					float3 unitCol = sp.rgb * tint + float3(1.0, 0.48, 0.22) * atkGlow * 0.24;
					col = lerp(col, unitCol, sp.a * 0.96);
				}
			}
		}

		void AddDivisionSkirmish(
			in sampler2D atlas, float2 uv,
			float2 posA, float2 posB, float slotA, float slotB,
			float seed, float speed, float t, float isNight, inout float3 col)
		{
			// Quick bounding-box reject for entire skirmish pair
			float2 mid = (posA + posB) * 0.5;
			if (abs(uv.x - mid.x) > 0.085 || abs(uv.y - mid.y) > 0.075) return;

			float cyc = frac(t * speed + seed);
			float lungeA = 0.0;
			float lungeB = 0.0;
			float activeAtk = 0.0;
			float2 fromPos = posA;
			float2 toPos = posB;

			if (cyc < 0.48)
			{
				float ph = cyc / 0.48;
				activeAtk = sin(ph * PI);
				lungeA = activeAtk * 0.22;
				lungeB = -activeAtk * 0.04;
				fromPos = posA;
				toPos = posB;
			}
			else if (cyc >= 0.58 && cyc < 0.92)
			{
				float ph = (cyc - 0.58) / 0.34;
				activeAtk = sin(ph * PI);
				lungeB = activeAtk * 0.20;
				lungeA = -activeAtk * 0.04;
				fromPos = posB;
				toPos = posA;
			}

			float2 curA = lerp(posA, posB, lungeA);
			float2 curB = lerp(posB, posA, lungeB);

			// 1. Tactical Red/Amber HOI4 Division Attack Arrow between attacking & defending counters
			if (activeAtk > 0.04)
			{
				float2 segVec = float2((toPos.x - fromPos.x) * ASPECT_XY, toPos.y - fromPos.y);
				float segLen = max(length(segVec), 0.0001);
				float2 dir = segVec / segLen;
				float2 perp = float2(-dir.y, dir.x);
				float2 rel = float2((uv.x - fromPos.x) * ASPECT_XY, uv.y - fromPos.y);
				float along = dot(rel, dir) / segLen;
				float across = abs(dot(rel, perp));

				if (along > 0.14 && along < 0.84)
				{
					float halfW = (along < 0.62)
						? 0.0028
						: (0.0078 * saturate((0.84 - along) / 0.22));
					float mask = 1.0 - smoothstep(halfW - 0.0011, halfW + 0.0008, across);
					if (mask > 0.01)
					{
						float pulse = frac(along * 5.0 - t * 2.6);
						float streak = smoothstep(0.15, 0.55, pulse) * (1.0 - smoothstep(0.65, 0.95, pulse));
						float3 atkCol = lerp(float3(0.92, 0.18, 0.12), float3(1.0, 0.82, 0.34), streak * 0.65);
						col = lerp(col, atkCol, mask * activeAtk * 0.88);
					}
				}

				// Subtle muzzle/clash flash right at the contact point during peak attack
				float2 clashD = float2((uv.x - mid.x) * ASPECT_XY, uv.y - mid.y);
				float clashGlow = exp(-dot(clashD, clashD) / 0.000095) * activeAtk * (0.65 + 0.35 * sin(t * 14.0 + seed * 19.0));
				col += float3(1.0, 0.52, 0.18) * clashGlow * (isNight > 0.5 ? 0.65 : 0.42);
			}

			// 2. Render both HOI4 division counters cleanly on top
			DrawDivisionCounter(atlas, uv, curA, slotA, max(lungeA * 4.0, 0.0), isNight, col);
			DrawDivisionCounter(atlas, uv, curB, slotB, max(lungeB * 4.0, 0.0), isNight, col);
		}

		// --- Sailing WW1 Warships with Foamy V-Wake Trails ---
		void AddSailingShip(
			in sampler2D atlas, float2 uv,
			float2 p0, float2 p1, float slotIdx, float shipScale,
			float speed, float seed, float t, float isNight, inout float3 col)
		{
			float cyc = frac(t * speed + seed);
			float goingFwd = step(cyc, 0.5);
			float seg = (goingFwd > 0.5) ? (cyc * 2.0) : ((1.0 - cyc) * 2.0);
			float prog = seg * seg * (3.0 - 2.0 * seg);
			float turnFade = sin(seg * PI);

			float2 pos = lerp(p0, p1, prog);
			// Gentle wave bobbing
			pos.y += sin(t * 2.3 + seed * 13.0) * 0.0008;

			float2 rel = float2((uv.x - pos.x) * ASPECT_XY, uv.y - pos.y);
			if (abs(rel.x) > 0.095 || abs(rel.y) > 0.075) return;

			float2 vec = float2((p1.x - p0.x) * ASPECT_XY, p1.y - p0.y);
			float2 dir = normalize(vec) * (goingFwd > 0.5 ? 1.0 : -1.0);
			float2 perp = float2(-dir.y, dir.x);

			// 1. Procedural foamy V-shaped wake behind the stern
			float along = dot(rel, -dir);
			float across = abs(dot(rel, perp));
			float wakeLen = shipScale * 1.45;
			if (along > 0.004 && along < wakeLen)
			{
				float wt = along / wakeLen;
				float halfW = 0.0012 + along * 0.21;
				float vArm = exp(-pow((across - halfW) / (0.0016 + along * 0.05), 2.0));
				float centerChurn = exp(-pow(across / (halfW * 0.62), 2.0)) * 0.45 * (1.0 - wt);
				float ripple = 0.72 + 0.28 * sin(along * 420.0 - t * 5.2 + seed * 8.0);
				float fade = (1.0 - wt) * (1.0 - wt) * smoothstep(0.004, 0.011, along) * saturate(turnFade * 1.4);
				float wakeMask = saturate((vArm * 0.85 + centerChurn) * ripple * fade);

				float3 foamCol = (isNight > 0.5) ? float3(0.46, 0.60, 0.74) : float3(0.88, 0.95, 0.99);
				col = lerp(col, foamCol, wakeMask * (isNight > 0.5 ? 0.52 : 0.62));
			}

			// 2. Native FFU2 WW1 Warship Silhouette (all source sprites face +X right)
			float2 d = float2(rel.x / shipScale, rel.y / (shipScale * 0.75));
			if (abs(d.x) < 0.49 && abs(d.y) < 0.49)
			{
				float2 localUV = d + 0.5;
				if (dir.x < 0.0) localUV.x = 1.0 - localUV.x;
				float4 sp = tex2D(atlas, UnitStripToAtlasUV(localUV, slotIdx));
				if (sp.a > 0.02)
				{
					float3 shipCol = (isNight > 0.5)
						? (sp.rgb * float3(0.84, 0.90, 1.00) + float3(0.06, 0.08, 0.11))
						: (sp.rgb * float3(0.96, 0.98, 1.02));
					col = lerp(col, shipCol, sp.a * 0.94);
				}
			}
		}

		void AddNavalSkirmishBadge(
			in sampler2D atlas, float2 uv, float2 pos, float seed, float t, float isNight, inout float3 col)
		{
			float cyc = frac(t * 0.16 + seed);
			if (cyc > 0.46) return;
			float life = sin((cyc / 0.46) * PI);
			float pulse = 1.0 + 0.06 * sin(t * 3.2 + seed * 7.0);
			float sc = 0.027 * pulse;
			float2 d = float2((uv.x - pos.x) * ASPECT_XY / sc, (uv.y - pos.y) / (sc * 0.75));
			if (abs(d.x) < 0.49 && abs(d.y) < 0.49)
			{
				float4 sp = tex2D(atlas, UnitStripToAtlasUV(d + 0.5, 11.0));
				if (sp.a > 0.02)
				{
					float3 bCol = (isNight > 0.5) ? (sp.rgb * 1.12) : sp.rgb;
					col = lerp(col, bCol, sp.a * life * 0.92);
				}
			}
		}

		// --- Dynamic Ink-Drop Portals (EXCLUSIVELY on Night Map, 4-channel lossless 204x168 video + shadows) ---
		float2 GetInkDropCenter(float channelId, float locIdx)
		{
			if (channelId < 0.5)
			{
				if (locIdx < 0.5) return float2(0.175, 0.425); // Western Approaches / Britain flank
				if (locIdx < 1.5) return float2(0.245, 0.675); // Southern France / Biscay
				if (locIdx < 2.5) return float2(0.325, 0.255); // North Sea / Jutland
				return float2(0.150, 0.625);                   // Atlantic / Western Iberia
			}
			else
			{
				if (locIdx < 0.5) return float2(0.835, 0.455); // Ukrainian Steppes
				if (locIdx < 1.5) return float2(0.785, 0.265); // Baltics / Northern Front
				if (locIdx < 2.5) return float2(0.820, 0.705); // Black Sea / Anatolia
				return float2(0.755, 0.560);                   // Belarus / Galicia Rear
			}
		}

		float SampleNightInkLuma(in sampler2D atlas, float2 uv, float frameIdx)
		{
			float tileIdx = floor(frameIdx * 0.25);
			float chIdx   = fmod(frameIdx, 4.0);
			float4 s = tex2D(atlas, NightInkVideoTileUV(uv, tileIdx));
			if (chIdx < 0.5) return s.r;
			if (chIdx < 1.5) return s.g;
			if (chIdx < 2.5) return s.b;
			return s.a;
		}

		void CompositeDynamicInkDrop(
			in sampler2D atlas, float2 rawUV, float channelId, float timeOffset,
			float t, float isNight, inout float3 col)
		{
			float safeT = max(t, 0.0) + timeOffset;
			float cycleDur = 9.0;
			float cycleIdx = floor(safeT / cycleDur);
			float phase = frac(safeT / cycleDur);
			if (phase > 0.96) return;

			float locIdx = fmod(cycleIdx, 4.0);
			float2 centerUV = GetInkDropCenter(channelId, locIdx);
			float radius = 0.34;

			float2 d = float2((rawUV.x - centerUV.x) * ASPECT_XY, rawUV.y - centerUV.y) / radius;
			if (abs(d.x) < 0.56 && abs(d.y) < 0.56)
			{
				float spreadIn = smoothstep(0.0, 0.30, phase);
				spreadIn = 1.0 - (1.0 - spreadIn) * (1.0 - spreadIn);
				float seep = spreadIn * (0.93 + 0.07 * smoothstep(0.30, 0.72, phase));
				float fadeOut = 1.0 - smoothstep(0.72, 0.96, phase);
				float thr = 1.0 - seep * 0.80;

				float ang = cycleIdx * 1.18 + channelId * 2.15;
				float ca = cos(ang);
				float sa = sin(ang);
				float useB = fmod(cycleIdx + channelId, 2.0);

				// 1. Directional Cast Drop Shadow (top-left light -> down-right soft shadow)
				float2 dSh = d - float2(0.042, 0.048);
				if (abs(dSh.x) < 0.49 && abs(dSh.y) < 0.49)
				{
					float2 rotSh = float2(dSh.x * ca - dSh.y * sa, dSh.x * sa + dSh.y * ca);
					float2 shUV = rotSh + 0.5;
					if (shUV.x > 0.0 && shUV.x < 1.0 && shUV.y > 0.0 && shUV.y < 1.0)
					{
						float shPres = tex2D(atlas, InkFieldToAtlasUV(shUV, useB)).r;
						float shMask = smoothstep(thr - 0.22, thr + 0.10, shPres) * smoothstep(0.008, 0.14, shPres);
						float shDiss = smoothstep(0.0, 0.48, shPres - (1.0 - fadeOut) * 0.45);
						float shAlpha = shMask * fadeOut * lerp(0.50, 1.0, shDiss);
						col *= (1.0 - shAlpha * 0.62);
					}
				}

				// 2. Main Ink Drop + Ambient Contact Shadow + Lossless 204x168 WW1 Video (3 clips x 20 frames)
				if (abs(d.x) < 0.49 && abs(d.y) < 0.49)
				{
					float2 rotD = float2(d.x * ca - d.y * sa, d.x * sa + d.y * ca);
					float2 inkUV = rotD + 0.5;
					if (inkUV.x <= 0.0 || inkUV.x >= 1.0 || inkUV.y <= 0.0 || inkUV.y >= 1.0) return;

					float presence = tex2D(atlas, InkFieldToAtlasUV(inkUV, useB)).r;
					float inkMask = smoothstep(thr - 0.14, thr + 0.13, presence);
					inkMask *= smoothstep(0.015, 0.11, presence);
					float dissolveEdge = smoothstep(0.0, 0.45, presence - (1.0 - fadeOut) * 0.45);
					float alpha = inkMask * fadeOut * lerp(0.55, 1.0, dissolveEdge);

					float ambMask = smoothstep(thr - 0.24, thr + 0.02, presence) * smoothstep(0.008, 0.11, presence);
					float ambAlpha = ambMask * fadeOut * lerp(0.50, 1.0, dissolveEdge) * (1.0 - alpha);
					col *= (1.0 - ambAlpha * 0.42);

					if (alpha > 0.005)
					{
						float clipIdx = fmod(cycleIdx + channelId, 3.0);
						float clipBase = clipIdx * 20.0;
						float fFloat = saturate(phase / 0.96) * 19.0;
						float f0 = floor(fFloat);
						float f1 = min(f0 + 1.0, 19.0);
						float fFrac = frac(fFloat);
						float fSmooth = fFrac * fFrac * (3.0 - 2.0 * fFrac);

						float2 filmUV = float2(d.x / 1.3784, d.y) * 0.88 + 0.5;
						float lumaA = SampleNightInkLuma(atlas, filmUV, clipBase + f0);
						float lumaB = SampleNightInkLuma(atlas, filmUV, clipBase + f1);
						float luma = lerp(lumaA, lumaB, fSmooth);
						float3 film = saturate(float3(luma * 1.04, luma * 0.99, luma * 0.90));

						float wetHalo = saturate(alpha * (1.0 - alpha) * 2.4);
						float3 inkTint = float3(0.16, 0.03, 0.03);
						col = lerp(col, inkTint, wetHalo * 0.48);

						col = lerp(col, film, alpha * 0.88);
					}
				}
			}
		}
	]]
}
