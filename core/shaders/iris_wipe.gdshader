shader_type canvas_item;
// Transisi "iris wipe" — lihat obsidian-vault/Plan Visual Besar - Board, BG
// Modul, Transisi.md §3. Area di DALAM radius (jarak dari `origin`, titik
// tap) transparan (nembus ke scene di belakang), area di LUAR radius diisi
// penuh `accent_color`. `GameFlow` animasikan `radius` dari besar->0 (iris
// menutup, scene lama ketutup warna aksen tujuan) lalu 0->besar lagi
// (iris membuka, scene baru "muncul dari dalam lingkaran yang membesar")
// — bukan fade rata seperti sebelumnya.
//
// `aspect_ratio` WAJIB dikalikan ke sumbu X sebelum hitung jarak, supaya
// bentuknya tetap LINGKARAN di layar non-persegi (device nyata beda rasio
// HP/tablet) — tanpa ini elips, kelihatan aneh/tidak presisi.

uniform vec4 accent_color : source_color = vec4(1.0, 0.85, 0.3, 1.0);
uniform vec2 origin = vec2(0.5, 0.5);
uniform float radius : hint_range(0.0, 3.0) = 1.5;
uniform float aspect_ratio = 1.0;

void fragment() {
	vec2 uv = UV;
	uv.x *= aspect_ratio;
	vec2 o = origin;
	o.x *= aspect_ratio;
	float d = distance(uv, o);
	// Smoothstep tipis (bukan hard cutoff) biar tepi iris tidak bergerigi.
	float edge = 0.01;
	float alpha = smoothstep(radius - edge, radius + edge, d);
	COLOR = accent_color;
	COLOR.a = alpha;
}
