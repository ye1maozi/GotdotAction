shader_type canvas_item;

// 角色身体的程序化变形。美术只画一张朝右的静态图，动作全部在这里做：
// 每一行像素按自己的高度算出偏移，再取整到整像素——所以变形是"一条一条"错开的，像素画不会糊。
// 朝左时由节点整体翻转（scale.x = -1），这里的"前"永远指角色面朝的方向。

uniform float art_height = 26.0;  // 美术从最底行往上的实际高度（像素）
uniform float feet_rows = 6.0;    // 最下面几行算"脚"
uniform float lean = 0.0;         // 前倾：顶部相对脚底的水平偏移（像素，正 = 朝前）
uniform float sway = 0.0;         // 上半身左右晃（像素，越往上越大）
uniform float feet = 0.0;         // 脚下几行的前后错动（像素）
uniform float stretch = 0.0;      // 纵向拉伸（像素，正 = 变高，负 = 压扁）
uniform float hat_row = 999.0;    // 帽尖从脚底往上第几行（原图行）以上算"帽尖"；999 = 没有
uniform float hat = 0.0;          // 帽尖上下颠（整像素，正 = 往上）：帽尖下面那一行拉长或吃掉一行
uniform float flash = 0.0;        // 1 = 整个身体变成 flash_color（受击闪白）
uniform vec4 flash_color : source_color = vec4(1.0);
uniform vec4 tint : source_color = vec4(1.0);
// 站在水里（第七幕水魔王的浅水滩，46 第五节；照搬英雄之战第二关）：最下面 wade 行被水色盖住，
// 最上面一行是亮的水线，一格一格地微微起伏。0 = 不在水里（别的地图都是 0，什么都不变）。Wading 每帧填
uniform float wade = 0.0;
uniform vec4 wade_color : source_color = vec4(0.13, 0.40, 0.48, 0.55);
uniform vec4 wade_line : source_color = vec4(0.72, 0.92, 0.92, 0.75);

void fragment() {
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 px = floor(UV * tex_size);
	float h = tex_size.y - 1.0 - px.y;  // 0 = 最底下一行（脚底）

	// 纵向：拉伸/压扁时，按比例找到这一行对应的原图行
	float src_h = floor(h * art_height / max(art_height + stretch, 1.0) + 0.5);
	if (src_h > hat_row) {
		src_h = max(src_h - hat, hat_row);  // 帽尖整块上下挪，接缝那一行重复一次或少画一次
	}

	// 横向：越往上偏得越多；脚单独错动
	float t = clamp(src_h / art_height, 0.0, 1.0);
	float upper = clamp((src_h - feet_rows) / max(art_height - feet_rows, 1.0), 0.0, 1.0);
	float off = floor(lean * t + sway * upper + 0.5);
	if (src_h < feet_rows) {
		off += floor(feet + 0.5);
	}

	vec2 src = vec2(px.x - off, tex_size.y - 1.0 - src_h);
	if (src.x < 0.0 || src.x >= tex_size.x || src.y < 0.0) {
		COLOR = vec4(0.0);
	} else {
		vec4 c = texture(TEXTURE, (src + 0.5) / tex_size);
		c.rgb = mix(c.rgb * tint.rgb, flash_color.rgb, flash);
		if (wade > 0.0 && c.a > 0.0) {
			float wl = floor(wade + 0.5) + floor(sin(px.x * 0.8 + TIME * 3.0) * 0.6 + 0.5);
			if (h < wl - 1.0) {
				c.rgb = mix(c.rgb, wade_color.rgb, wade_color.a);
			} else if (h < wl) {
				c.rgb = mix(c.rgb, wade_line.rgb, wade_line.a);
			}
		}
		c.a *= tint.a;
		COLOR = c;
	}
}
