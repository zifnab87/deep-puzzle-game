shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float tint = 1.0;
float rounded(vec2 p, vec2 d, float r) {
	vec2 v = abs(p)-d+r;
	return min(max(v.x,v.y),0.0)+length(max(v,0.0))-r;
}
void fragment() {
	vec2 p = (UV-0.5)*vec2(0.76,1.62);
	float edge = rounded(p,vec2(0.38,0.81),0.085);
	if (edge>0.0) discard;
	vec3 sky = vec3(0.08,0.105,0.29);
	vec3 dusk = mix(vec3(0.07,0.78,0.77),vec3(0.97,0.33,0.51),tint/4.0);
	if (tint==2.0) dusk=vec3(1.0,0.53,0.21);
	vec3 color=mix(sky,dusk,smoothstep(-0.67,0.23,p.y));
	float sun = length(p-vec2(0.0,-0.06));
	color += 0.14*exp(-5.0*sun);
	if (sun<0.223) color=mix(vec3(1.0,0.95,0.7),dusk,smoothstep(-0.21,0.2,p.y));
	for(int i=0;i<5;i++){
		float j=float(i);
		float y = 0.13 + 0.097*j+0.082*sin(p.x*7.0+j*2.7+tint*0.6)+0.029*sin(12.0*p.x+j*3.4);
		if (p.y>y) color=mix(dusk,sky,0.42+j*0.16);
	}
	if(p.y< -0.36 && fract(sin(dot(floor(p*70.),vec2(44.6,18.1)))*4531.6)>0.991) color=vec3(0.9);
	if (edge>-0.027 || rounded(p+vec2(0,0.72),vec2(0.102,0.027),0.025)<0.0) color=vec3(0.02,0.025,0.05);
	if (abs(p.y-0.73)<0.007 && abs(p.x)<0.097) color=vec3(1.);
	ALBEDO = color;
}
