shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float strength : hint_range(0.0,1.0) = 0.24;
uniform float grain : hint_range(0.0,1.0) = 0.18;
float noise(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void fragment() {
 vec2 p=SCREEN_UV*2.0-1.0;
 vec2 uv=(p*(1.0+0.08*strength*dot(p,p)))*0.5+0.5;
 if (uv.x<0.0 || uv.y<0.0 || uv.x>1.0 || uv.y>1.0) { COLOR=vec4(0.012,0.018,0.022,1.0); } else {
 vec2 px=SCREEN_PIXEL_SIZE;
 vec3 col=texture(screen_texture,uv).rgb;
 // Unsharp local contrast preserves faces instead of reducing sprite resolution.
 vec3 near_col=(texture(screen_texture,uv+vec2(px.x,0.0)).rgb+texture(screen_texture,uv-vec2(px.x,0.0)).rgb+texture(screen_texture,uv+vec2(0.0,px.y)).rgb+texture(screen_texture,uv-vec2(0.0,px.y)).rgb)*0.25;
 col+=clamp(col-near_col,vec3(-0.08),vec3(0.08))*strength*0.65;
 float lines=sin(uv.y/px.y*3.14159265)*0.5+0.5;
 col*=1.0-lines*strength*0.075;
 float speck=noise(floor(uv/px/1.5)+floor(TIME*6.0));
 col+=(speck-0.5)*grain*0.055;
 float edge=dot((uv-0.5)*vec2(0.9,0.7),(uv-0.5)*vec2(0.9,0.7));
 col*=1.0-smoothstep(0.02,0.38,edge)*strength*0.85;
 col=mix(col,col*vec3(1.025,1.0,0.97),strength*0.4);
 COLOR=vec4(clamp(col,0.0,1.0),1.0);
 }
}
