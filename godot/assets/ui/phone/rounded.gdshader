shader_type canvas_item;
uniform vec2 box_size = vec2(412.0, 866.0);
uniform float radius = 34.0;
varying vec2 local_point;
void vertex() { local_point=VERTEX; }
void fragment() {
 vec4 sample_color = texture(TEXTURE, UV) * COLOR;
 vec2 point = local_point - box_size*0.5;
 vec2 q = abs(point) - (box_size * 0.5 - vec2(radius));
 float distance = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
 sample_color.a *= 1.0 - smoothstep(-0.7, 0.7, distance);
 COLOR = sample_color;
}
