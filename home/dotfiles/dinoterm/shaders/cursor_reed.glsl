// A caret like a flexible reed. Its thickness never changes: it glides to the
// next cell while its tail trails behind, sways once and settles. Sideways that
// is a slight bend; up and down it is a stretch along the caret's own length.
// It draws the cursor, so the terminal's own has to be hidden:
//
//     cursor-opacity          = 0
//     custom-shader           = shaders/cursor_reed.glsl
//     custom-shader-animation = false

// --- CONFIGURATION ---
const float GLIDE     = 30.0;  // glide speed; 30 is dinoterm's own smooth-cursor. Lower floats more
const float BEND      = 0.45;  // most sideways bend, in line heights. 0: always upright
const float STRETCH   = 0.90;  // most lengthening on vertical moves. 0: none
const float EASY      = 0.60;  // lower bends more on small moves, like typing
const float SWAY      = 26.0;  // how fast it sways, radians a second
const float DAMPING   = 11.0;  // lower sways for longer
const float MAX_LINES = 12.0;  // a jump of more lines than this lands at once
const float BLOCK_OPACITY = 0.9;

const float SETTLE = 0.45;     // everything is at rest by now (keep under 1 second)

// Colour uniforms are sRGB; iChannel0 and the output are linear.
vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    if (iCursorVisible == 0) return;

    // Cursors are (left, top, width, height) with y up.
    vec4 cur  = iCurrentCursor;
    vec4 prev = iPreviousCursor;
    float line = max(max(cur.w, prev.w), 2.0 * max(cur.z, prev.z));

    // Nearly every pixel is outside the box around the whole move: done.
    float margin = 0.5 * line + 1.0;
    vec2 lo = min(vec2(cur.x, cur.y - cur.w), vec2(prev.x, prev.y - prev.w)) - margin;
    vec2 hi = max(vec2(cur.x + cur.z, cur.y), vec2(prev.x + prev.z, prev.y)) + margin;
    if (any(lessThan(fragCoord, lo)) || any(greaterThan(fragCoord, hi))) return;

    bool hollow = iCurrentCursorStyle == CURSORSTYLE_BLOCK_HOLLOW;
    bool still = hollow
        || iPreviousCursorStyle == CURSORSTYLE_BLOCK_HOLLOW
        || abs(cur.y - prev.y) > MAX_LINES * line;

    float t = iTime - iTimeCursorChange;
    vec4 r = cur;
    vec2 tail = vec2(0.0);  // how far the tail is behind the rest
    vec2 move = prev.xy - cur.xy;
    if (!still && t < SETTLE) {
        // The curve of dinoterm's smooth-cursor: every moment covers the same
        // part of what is left, so it lands softly and never goes past.
        float rest = 1.0 - smoothstep(0.6 * SETTLE, SETTLE, t);
        r = mix(cur, prev, exp(-GLIDE * t) * rest);

        // One damped sway, from rest to rest. It is upright again about 0.12s
        // in, when the next key usually lands. Big moves level off.
        float sway = exp(-DAMPING * t) * sin(SWAY * t) * rest;
        vec2 most = vec2(BEND, r.w > r.z ? STRETCH : 0.0) * line;
        tail = sway * most * move / (abs(move) + vec2(EASY, 1.0) * line);
    }

    // The tail is the end it is moving away from; the top on a level move.
    bool tailOnTop = move.y >= 0.0;
    float top    = r.y       + (tailOnTop ? tail.y : 0.0);
    float bottom = r.y - r.w + (tailOnTop ? 0.0 : tail.y);
    float len = max(top - bottom, 1.0);

    // Bend: the further towards the tail, the further back, along a parabola.
    float h = clamp((fragCoord.y - bottom) / len, 0.0, 1.0);
    if (!tailOnTop) h = 1.0 - h;
    float slope = 2.0 * h * tail.x / len;
    float dx = abs(fragCoord.x - (r.x + r.z * 0.5 + tail.x * h * h));

    // Measured across the caret, so it is as thick bent as upright. A pixel
    // partly covered is partly inked, so it also moves by less than a pixel.
    float across = dx * inversesqrt(1.0 + slope * slope);
    float cover = clamp(r.z * 0.5 + 0.5 - across, 0.0, 1.0)
        * clamp(min(fragCoord.y + 0.5, top) - max(fragCoord.y - 0.5, bottom), 0.0, 1.0);
    if (hollow) {
        float edge = max(1.0, floor(cur.w / 20.0));
        if (dx < r.z * 0.5 - edge && fragCoord.y < top - edge && fragCoord.y > bottom + edge) return;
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
