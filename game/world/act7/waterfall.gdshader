shader_type canvas_item;
// 浅水滩的瀑布（第七幕水魔王，46 第五节；照搬英雄之战第二关）：fall.png 是瀑布的形状和竖条纹，这里让一段段亮、暗的水往下流，
// 底下的水沫一闪一闪地翻。按像素取整，颜色只在图里那几级之间换。

uniform float body_px = 66.0;      // 瀑布从顶到水面多高（像素），由关卡脚本填；再往下是水沫
uniform vec2 tex_px = vec2(34.0, 78.0);
uniform float speed = 70.0;        // 往下流多快（像素/秒）
uniform float phase = 0.0;         // 每道瀑布错开一点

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
	vec4 src = texture(TEXTURE, UV);
	vec2 px = floor(UV * tex_px);
	float t = TIME + phase;
	if (src.a < 0.5) {
		discard;
	}
	vec4 c = src;
	if (px.y < body_px) {
		// 往下流的亮段、暗段
		float n = noise(vec2(px.x * 0.45, (px.y - t * speed) * 0.09));
		float l = dot(src.rgb, vec3(0.3, 0.5, 0.2));
		if (n > 0.66) {
			c.rgb = mix(src.rgb, vec3(0.9, 0.97, 0.97), 0.7);
		} else if (n < 0.3 && l > 0.5) {
			c.rgb = src.rgb * 0.82;
		}
	} else {
		// 水沫：一部分像素一闪一闪
		float s = hash(px + floor(t * 8.0) * vec2(5.0, 9.0));
		if (s > 0.7) {
			c.rgb = vec3(0.9, 0.97, 0.97);
		} else if (s < 0.25) {
			discard;
		}
	}
	COLOR = c;
}
