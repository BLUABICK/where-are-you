shader_type canvas_item;
varying vec4 vertex_tint;
void vertex() { vertex_tint=COLOR; }
void fragment() {
 vec4 tint=vertex_tint;
 vec2 px=TEXTURE_PIXEL_SIZE*mix(0.0,3.5,smoothstep(0.66,0.96,UV.y));
 vec4 c=texture(TEXTURE,UV)*0.4;
 c+=texture(TEXTURE,UV+vec2(px.x,0.0))*0.15;
 c+=texture(TEXTURE,UV-vec2(px.x,0.0))*0.15;
 c+=texture(TEXTURE,UV+vec2(0.0,px.y))*0.15;
 c+=texture(TEXTURE,UV-vec2(0.0,px.y))*0.15;
 COLOR=c*tint;
 COLOR.a*=1.0-smoothstep(0.73,0.98,UV.y);
}
