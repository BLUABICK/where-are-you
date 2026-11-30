shader_type canvas_item;
uniform vec2 centre=vec2(0.5);
uniform float zoom=1.15;
uniform float grid_amount=0.28;
void fragment() {
 vec2 uv=clamp((UV-vec2(0.5))/zoom+centre,vec2(0.0),vec2(1.0));
 vec4 c=texture(TEXTURE,uv);
 float grid=min(abs(UV.x-0.3333),abs(UV.x-0.6667));
 grid=min(grid,min(abs(UV.y-0.3333),abs(UV.y-0.6667)));
 c.rgb=mix(c.rgb,vec3(0.95),grid_amount*(1.0-smoothstep(0.0,0.003,grid)));
 COLOR=c;
}
