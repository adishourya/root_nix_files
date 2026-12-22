// A GUI-style caret: the cursor itself glides between cells, in any direction,
// with no trail. It draws the cursor, so the terminal's own has to be hidden:
//
//     cursor-opacity          = 0
//     custom-shader           = shaders/cursor_caret.glsl
//     custom-shader-animation = false
//
// The animation can stay off: runeterm keeps drawing for a second after the
// cursor moves, which is longer than a glide, and then goes idle.

// --- CONFIGURATION ---
const float DURATION  = 0.10;  // seconds for one glide
const float MAX_LINES = 12.0;  // a jump of more lines than this lands at once
const float BLOCK_OPACITY = 0.9;

// Colour uniforms are sRGB; iChannel0 and the output are linear.
vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

// How much of the pixel around p the box covers, 0 to 1. Exact, so a caret
// between two pixels is shared by both: it moves smoothly and rests sharp.
float boxCoverage(vec2 p, vec2 lo, vec2 hi) {
    vec2 c = clamp(min(p + 0.5, hi) - max(p - 0.5, lo), 0.0, 1.0);
    return c.x * c.y;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    if (iCursorVisible == 0) return;

    // Cursors are (left, top, width, height) with y up. Work with the top-left
    // corner and the size.
    vec4 cur  = iCurrentCursor;
    vec4 prev = iPreviousCursor;

    // Nearly every pixel is outside the box around the whole move: done.
    vec2 lo = min(vec2(cur.x, cur.y - cur.w), vec2(prev.x, prev.y - prev.w)) - 1.0;
    vec2 hi = max(vec2(cur.x + cur.z, cur.y), vec2(prev.x + prev.z, prev.y)) + 1.0;
    if (any(lessThan(fragCoord, lo)) || any(greaterThan(fragCoord, hi))) return;

    // Focus changes swap to and from the hollow block, and long jumps would
    // drag the caret across the screen: neither glides.
    bool hollow = iCurrentCursorStyle == CURSORSTYLE_BLOCK_HOLLOW;
    bool jump = hollow
        || iPreviousCursorStyle == CURSORSTYLE_BLOCK_HOLLOW
        || abs(cur.y - prev.y) > MAX_LINES * max(cur.w, prev.w);

    // Quick off the mark, soft landing (ease-out quart).
    float left = 1.0 - clamp((iTime - iTimeCursorChange) / DURATION, 0.0, 1.0);
    left *= left;
    left *= left;
    vec4 r = jump ? cur : mix(cur, prev, left);

    vec2 boxLo = vec2(r.x, r.y - r.w);
    vec2 boxHi = vec2(r.x + r.z, r.y);
    float cover = boxCoverage(fragCoord, boxLo, boxHi);
    if (hollow) {
        float line = max(1.0, floor(cur.w / 20.0));
        cover -= boxCoverage(fragCoord, boxLo + line, boxHi - line);
    }
    if (cover <= 0.0) return;

    // The empty grid is the background colour at zero alpha. Take that part
    // out, so blended edges are properly premultiplied (matters on light themes).
    vec4 under = fragColor;
    vec3 bg = toLinear(iBackgroundColor);
    under.rgb = max(under.rgb - bg * (1.0 - under.a), 0.0);

    vec3 ink = toLinear(iCurrentCursorColor.rgb);
    if (iCurrentCursorStyle == CURSORSTYLE_BLOCK) {
        // Text under a block turns to the background colour, to stay readable.
        // Text is what differs from the corner of the cell, which is always empty.
        vec3 paper = texture(iChannel0, vec2(cur.x + 0.5, cur.y - 1.5) / iResolution.xy).rgb;
        vec3 d = abs(fragColor.rgb - paper);
        ink = mix(ink, toLinear(iCursorText), smoothstep(0.05, 0.5, max(d.r, max(d.g, d.b))));
        cover *= BLOCK_OPACITY;
    }
    fragColor = mix(under, vec4(ink, 1.0), cover);
}
