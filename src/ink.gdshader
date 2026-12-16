shader_type canvas_item;
render_mode unshaded;
uniform vec3 sunlight;
uniform float lamp;
uniform vec2 lamp_at;
uniform float radius;
varying vec2 canvas;
void vertex() {
	canvas = (MODEL_MATRIX * vec4(VERTEX,0.,1.)).xy;
}
void fragment() {
	vec2 dist = (canvas - lamp_at) / radius;
	float pool = lamp / (1.0 + dot(dist,dist)*3.0);
	COLOR.rgb *= sunlight + vec3(1.33,.79,.34)*pool;
}
