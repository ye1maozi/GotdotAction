shader_type canvas_item;
// 浅水滩的水面（第七幕水魔王，46 第五节；照搬英雄之战第二关 water.gdshader）：盖在池底图上面、高台图下面，整张地图大小。
// 一层很淡的水色 + 慢慢漂动的波光亮纹（两层噪声相减取接近 0 的地方）+ 偶尔一闪的亮点。
// 按像素取整计算，和像素画对齐；颜色只有几级，不做平滑渐变。
// flood（暗黑之神加的，淹没那一招）：0 = 平时的浅水，1 = 水涨满了：水色变深、盖住池底，波纹变大、流得更急。

uniform vec2 size_px = vec2(1472.0, 928.0);   // 地图多大（像素），由关卡脚本填
uniform vec4 tint : source_color = vec4(0.06, 0.22, 0.26, 0.20);
uniform vec4 line_color : source_color = vec4(0.42, 0.70, 0.72, 0.30);
uniform vec4 line_soft : source_color = vec4(0.34, 0.60, 0.64, 0.14);
uniform vec4 sparkle_color : source_color = vec4(0.86, 0.96, 0.96, 0.85);
uniform float scale = 70.0;        // 波纹多大（像素）
uniform float speed = 1.0;         // 漂多快
uniform float width = 0.014;       // 亮纹多细
uniform float flood = 0.0;
uniform vec4 deep : source_color = vec4(0.04, 0.17, 0.22, 0.86);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 px = floor(UV * size_px);
	float t = TIME * speed * (1.0 + flood * 1.5);
	vec2 p = px / (scale * (1.0 + flood * 0.4));
	p.y *= 1.6;                    // 俯视：竖着压扁一点
	float a = noise(p + vec2(t * 0.11, t * 0.04)) + 0.5 * noise(p * 2.1 + vec2(-t * 0.07, t * 0.09));
	float b = noise(p * 1.2 + vec2(-t * 0.06, -t * 0.08) + 7.3) + 0.5 * noise(p * 2.3 + vec2(t * 0.09, -t * 0.05) + 3.1);
	float d = abs(a - b);
	// 水色按 flood 分四级变深（不做平滑渐变）
	vec4 c = mix(tint, deep, floor(flood * 4.0 + 0.5) / 4.0);
	bool checker = mod(px.x + px.y, 2.0) < 1.0;
	if (d < width) {
		c = line_color;
	} else if (d < width * 2.2 && checker) {
		c = line_soft;
	}
	// 亮纹上偶尔闪一下
	float s = hash(px + floor(t * 5.0) * vec2(17.0, 31.0));
	if (d < width * 1.5 && s > 0.985) {
		c = sparkle_color;
	}
	COLOR = c;
}
