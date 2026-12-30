shader_type canvas_item;
// 火焰恶魔身上的火（程序化动画）。从英雄之战第一关的炎魔照搬（2026-11-13 用户定），贴图是那边 tools/art/monsters/hero_war_bosses.py 生成的火焰源图：
//   R = 这里往上冒火的强度，G = 岩浆裂缝，B = 身体（> 0.5 = 身体里面）
// 每个像素往下看 flame_length 像素，找下面有没有冒火的地方：越近越热。
// 热度再乘一层往上流动的噪声，切成几级颜色，就是一条条往上窜、左右摆的火苗。
// front = false：画在身体后面，只画身体外面的火苗；
// front = true ：画在身体前面，只画身体上最热的火苗，再让岩浆裂缝一明一暗地跳。
// 像素风：坐标取整，时间按 fps 跳格，颜色只有 5 级，不做半透明。
// heat：1 = 正常燃烧，降到 0 = 熄灭（火苗变短变暗，裂缝不再发光；死亡动画用）。

uniform bool front = false;
uniform float flame_length = 24.0;   // 火苗最长多少像素
uniform float speed = 1.0;           // 火往上窜的速度
uniform float fps = 12.0;            // 动画每秒跳几格
uniform float heat = 1.0;            // 火有多旺：0 = 灭了

const vec4 C0 = vec4(0.43, 0.09, 0.02, 1.0);
const vec4 C1 = vec4(0.77, 0.23, 0.05, 1.0);
const vec4 C2 = vec4(0.95, 0.48, 0.10, 1.0);
const vec4 C3 = vec4(1.00, 0.75, 0.25, 1.0);
const vec4 C4 = vec4(1.00, 0.94, 0.69, 1.0);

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
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 px = floor(UV * size);
	float t = floor(TIME * fps) / fps * speed;
	vec4 here = texture(TEXTURE, (px + 0.5) / size);
	bool inside = here.b > 0.5;

	// 往下找火源。每一列的火苗长短不一样，还会左右摆
	float len = max(flame_length * heat, 1.0) * (0.6 + 0.6 * noise(vec2(px.x * 0.3, t * 1.5)));
	float h = 0.0;
	for (int k = 0; k < 32; k++) {
		float fk = float(k);
		if (fk > len) {
			break;
		}
		float sway = (noise(vec2(px.y * 0.12 - t * 2.0, px.x * 0.07)) - 0.5) * 4.0 * fk / len;
		vec2 q = vec2(px.x + floor(sway + 0.5), px.y + fk);
		float s = texture(TEXTURE, (q + 0.5) / size).r;
		h = max(h, s * (1.0 - fk / len));
	}
	float n = noise(vec2(px.x * 0.35, px.y * 0.22 + t * 6.0)) * 0.6 + noise(vec2(px.x * 0.8, px.y * 0.5 + t * 10.0)) * 0.4;
	float v = h * (0.5 + n) * (0.3 + 0.7 * heat);

	vec4 col = vec4(0.0);
	if (heat <= 0.02) {
		col = vec4(0.0);
	} else if (!front) {
		if (!inside) {
			if (v > 0.85) col = C4;
			else if (v > 0.66) col = C3;
			else if (v > 0.48) col = C2;
			else if (v > 0.32) col = C1;
			else if (v > 0.22 && mod(px.x + px.y, 2.0) < 1.0) col = C0;
		}
	} else if (inside) {
		if (v > 0.9) col = C3;
		else if (v > 0.76) col = C2;
		// 岩浆裂缝：一道亮光沿着身体慢慢扫过去
		if (here.g > 0.5 && heat > 0.15) {
			float pulse = sin(TIME * 2.5 - px.y * 0.25 + px.x * 0.1);
			if (pulse > 0.55 && heat > 0.6) col = C4;
			else if (pulse > 0.0) col = heat > 0.4 ? C3 : C1;
		}
	}
	COLOR = col;
}
