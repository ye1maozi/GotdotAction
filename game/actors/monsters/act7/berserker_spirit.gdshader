shader_type canvas_item;
render_mode blend_add;
// 古代狂战士灵魂形态的光边（46 第七节；特效例外，程序画）：叠在身体图上面的一层，用同一张灵魂图。
// 只在身体轮廓外面 1～2 像素描一圈淡青的光，按行左右错一两个像素、往上一格一格地窜，像冷火；
// 身体里面有一道亮带从下往上扫。错位都是整像素，保持像素感。
// 自己采样贴图（COLOR 默认已经乘了贴图，这里整个替换掉，不再乘）。

uniform vec4 col : source_color = vec4(0.5, 0.95, 1.0, 1.0);
uniform float strength = 1.0;
uniform float band = 0.35;          // 身体里那道往上扫的亮带有多亮（0 = 不扫）

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	float row = floor(UV.y / px.y);
	float wob = floor(sin(row * 0.7 + TIME * 9.0) * 1.5 + 0.5);
	float lick = floor(mod(TIME * 12.0 + row * 0.3, 3.0));
	vec2 uv = UV + vec2(wob * px.x, lick * px.y);
	float a = 0.0;
	for (int dx = -2; dx <= 2; dx++) {
		for (int dy = -2; dy <= 2; dy++) {
			if (abs(dx) + abs(dy) > 2 || (dx == 0 && dy == 0)) {
				continue;
			}
			a = max(a, texture(TEXTURE, uv + vec2(float(dx), float(dy)) * px).a);
		}
	}
	float own = texture(TEXTURE, UV).a;
	float edge = a * (1.0 - own);
	float pulse = 0.6 + 0.4 * sin(TIME * 7.0 + row * 0.5);
	float sweep = step(fract(row / 48.0 + TIME * 0.7), 0.08) * own * band;
	COLOR = vec4(col.rgb, (edge * pulse + sweep) * strength);
}
