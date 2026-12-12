shader_type spatial;

uniform vec3 bark : source_color = vec3(0.33,0.135,0.064);
varying vec3 plank;

float hash(vec2 p) {
	return fract(sin(dot(p,vec2(12.987,70.343))) * 43758.856);
}
float noise(vec2 p) {
	vec2 f = fract(p);
	f=f*f*(3.0-2.0*f);
	vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void vertex() {
	plank = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 p = vec2(plank.x,plank.z + plank.y);
	float w = p.y*31. + noise(p*1.5)*1.5 + noise(p*4.)*0.52;
	float grain = noise(vec2(p.x*0.83,w))*0.9 + noise(vec2(p.x*6.,w*4.))*0.35;
	ALBEDO = bark * (0.32 + grain*1.65);
	ROUGHNESS = 0.43 + grain*0.3;
}
