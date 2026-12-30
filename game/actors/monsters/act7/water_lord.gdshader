shader_type canvas_item;
// 水魔王的身体（第七幕第二关，46 第五节；照搬英雄之战第二关的水魔君，程序化动画）。TEXTURE 是身体 water_lord.png。
// 两件事合在一个着色器里：
//   1. 和所有角色一样的身体变形（actor_body.gdshader 的那套：前倾、晃、拉伸、受击闪白），BodyAnimator 填参数
//   2. 身上的流水：flow_map 是英雄之战 tools/art/monsters/hero_war_bosses.py 生成的流水源图（water_lord_flow.png）
//        R = 水纹往下流得有多明显，G = 轮廓边缘（左右晃 1 像素），B = 水沫（一闪一闪地翻）
// 像素风：坐标取整，时间按 fps 跳格，颜色只在几级之间换。
// solidity：1 = 正常；降到 0 = 散掉（从上往下变透明、碎成水点；出场、分身、死亡时用）。

// —— 身体变形（和 actor_body.gdshader 一样） ——
uniform float art_height = 112.0;
uniform float feet_rows = 24.0;
uniform float lean = 0.0;
uniform float sway = 0.0;
uniform float feet = 0.0;
uniform float stretch = 0.0;
uniform float flash = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0);
uniform vec4 tint : source_color = vec4(1.0);

// —— 流水 ——
uniform sampler2D flow_map : filter_nearest;
uniform float speed = 26.0;          // 水往下流多快（像素/秒）
uniform float fps = 12.0;
uniform float wobble = 1.0;          // 轮廓晃几像素
uniform float solidity = 1.0;
uniform vec4 streak_color : source_color = vec4(0.34, 0.62, 0.68, 1.0);
uniform vec4 shine_color : source_color = vec4(0.62, 0.86, 0.85, 1.0);
uniform vec4 foam_color : source_color = vec4(0.91, 0.97, 0.96, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 px = floor(UV * size);
	float t = floor(TIME * fps) / fps;

	// 1. 身体变形：这一格对应原图的哪一格
	float h = size.y - 1.0 - px.y;
	float src_h = floor(h * art_height / max(art_height + stretch, 1.0) + 0.5);
	float k = clamp(src_h / art_height, 0.0, 1.0);
	float upper = clamp((src_h - feet_rows) / max(art_height - feet_rows, 1.0), 0.0, 1.0);
	float off = floor(lean * k + sway * upper + 0.5);
	if (src_h < feet_rows) {
		off += floor(feet + 0.5);
	}
	vec2 q = vec2(px.x - off, size.y - 1.0 - src_h);

	// 2. 轮廓边缘一圈左右晃（每几行一起晃，像水面在动）
	vec4 f0 = texture(flow_map, (q + 0.5) / size);
	if (f0.g > 0.5) {
		float w = noise(vec2(floor(q.y / 3.0) * 0.7, t * 2.2));
		q.x += floor((w - 0.5) * 2.0 * wobble + 0.5);
	}
	if (q.x < 0.0 || q.x >= size.x || q.y < 0.0) {
		COLOR = vec4(0.0);
	} else {
		vec4 c = texture(TEXTURE, (q + 0.5) / size);
		vec4 f = texture(flow_map, (q + 0.5) / size);
		if (c.a > 0.01) {
			// 往下流的水纹：细细的竖条，一段段往下滑
			float n = noise(vec2(q.x * 0.55 + sin(q.y * 0.18) * 0.8, (q.y - t * speed) * 0.11));
			float r = f.r;
			if (r > 0.1) {
				if (n > 0.87 - r * 0.04) {
					c.rgb = shine_color.rgb;
					c.a = max(c.a, 0.95);
				} else if (n > 0.79 - r * 0.05) {
					c.rgb = mix(c.rgb, streak_color.rgb, 0.55);
				}
			}
			// 水沫：一部分像素一闪一闪
			if (f.b > 0.5) {
				float s = hash(q + floor(t * 8.0) * vec2(7.0, 13.0));
				if (s > 0.6) {
					c.rgb = foam_color.rgb;
				} else if (s < 0.2) {
					c.a = 0.0;
				}
			}
		}
		// 散掉：从上往下一行行化开，边上碎成一颗颗水点（solidity < 1 时）
		if (solidity < 0.999) {
			float row = q.y / size.y;                  // 0 = 顶，1 = 底
			float edge = (1.0 - solidity) * 1.5 - 0.3;
			float grain = hash(floor(q / 2.0) + floor(t * 6.0) * vec2(3.0, 5.0)) * 0.25;
			if (row < edge + grain - 0.12) {
				c.a = 0.0;
			} else if (row < edge + grain) {
				c.rgb = foam_color.rgb;
				c.a *= step(0.5, hash(q + floor(t * 10.0)));
			}
			c.a *= clamp(solidity * 1.6, 0.0, 1.0);
		}
		c.rgb = mix(c.rgb * tint.rgb, flash_color.rgb, flash);
		c.a *= tint.a;
		COLOR = c;
	}
}
