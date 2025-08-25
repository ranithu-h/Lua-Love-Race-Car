-- invert_shader.glsl
vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec4 texcolor = Texel(texture, texture_coords);
    return vec4(1.0 - texcolor.r, 1.0 - texcolor.g, 1.0 - texcolor.b, texcolor.a) * color;
}
