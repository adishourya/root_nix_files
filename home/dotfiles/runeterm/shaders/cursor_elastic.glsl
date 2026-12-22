// An elastic caret: the front springs ahead and overshoots a little, the back
// lags and snaps in after it, so the cursor stretches in the direction it moves.
// It draws the cursor, so the terminal's own has to be hidden:
//
//     cursor-opacity          = 0
//     custom-shader           = shaders/cursor_elastic.glsl
//     custom-shader-animation = false

// --- CONFIGURATION ---
const float SPEED     = 1.0;   // higher is snappier
const float BOUNCE    = 18.0;  // lower bounces more: 12 is jelly, 30 barely bounces
const float STRETCH   = 26.0;  // lower stretches more: 18 is gooey, 45 is tight
const float SQUASH    = 0.22;  // how much shorter the caret gets while stretched
const float MAX_LINES = 12.0;  // a jump of more lines than this lands at once
const float BLOCK_OPACITY = 0.9;

const float WOBBLE = 28.0;     // spring frequency, radians a second
const float SETTLE = 0.45;     // everything is at rest by now (keep under 1 second)

// Colour uniforms are sRGB; iChannel0 and the output are linear.
vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

// How much of the pixel around p the box covers, 0 to 1.
float boxCoverage(vec2 p, vec2 lo, vec2 hi) {
    vec2 c = clamp(min(p + 0.5, hi) - max(p - 0.5, lo), 0.0, 1.0);
    return c.x * c.y;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    if (iCursorVisible == 0) return;

    // Cursors are (left, top, width, height) with y up.
    vec4 cur  = iCurrentCursor;
    vec4 prev = iPreviousCursor;
    float cell = max(cur.w, prev.w);
    float maxOver = 0.3 * cell;  // the furthest an overshoot goes, in pixels

    // Nearly every pixel is outside the box around the whole move: done.
    vec2 lo = min(vec2(cur.x, cur.y - cur.w), vec2(prev.x, prev.y - prev.w)) - maxOver - 1.0;
    vec2 hi = max(vec2(cur.x + cur.z, cur.y), vec2(prev.x + prev.z, prev.y)) + maxOver + 1.0;
    if (any(lessThan(fragCoord, lo)) || any(greaterThan(fragCoord, hi))) return;

    bool hollow = iCurrentCursorStyle == CURSORSTYLE_BLOCK_HOLLOW;
    bool still = hollow
        || iPreviousCursorStyle == CURSORSTYLE_BLOCK_HOLLOW
        || abs(cur.y - prev.y) > MAX_LINES * cell;

    vec2 center = vec2(cur.x + cur.z * 0.5, cur.y - cur.w * 0.5);
    vec2 size = cur.zw;
    vec2 move = vec2(prev.x + prev.z * 0.5, prev.y - prev.w * 0.5) - center;
    float dist = length(move);

    // How far the front and the back still have to go, as a part of the move:
    // 1 at the start, 0 at rest, below 0 past the target.
    float front = 0.0;
    float back = 0.0;
    float t = (iTime - iTimeCursorChange) * SPEED;
    if (!still && t < SETTLE) {
        float rest = 1.0 - smoothstep(0.6 * SETTLE, SETTLE, t);
        front = exp(-BOUNCE * t) * cos(WOBBLE * t) * rest;
        back  = exp(-STRETCH * t) * (1.0 + STRETCH * t) * rest;
        size  = mix(cur.zw, prev.zw, clamp(front, 0.0, 1.0));
        // Long moves overshoot by a few pixels, not by a share of the way.
        if (front < 0.0 && dist > 0.0) {
            float over = -front * dist;
            front = -over / (1.0 + over / maxOver) / dist;
        }
        back = max(back, front);  // the back never passes the front
    }

    vec2 a = center + move * front;
    vec2 b = center + move * back;
    vec2 pull = abs(b - a);

    // Stretching one way thins the other way, but never below a thin bar.
    vec2 squash = 1.0 - SQUASH * pull.yx / (pull.yx + cell * 0.5);
    size = max(size * squash, min(size, vec2(2.0)));
    vec2 halfSize = size * 0.5;

    // The shape is the box swept from b to a: the box around both, cut to a
    // band along the move, so a diagonal is a streak and not a big rectangle.
    vec2 boxLo = min(a, b) - halfSize;
    vec2 boxHi = max(a, b) + halfSize;
    float cover = boxCoverage(fragCoord, boxLo, boxHi);
    if (min(pull.x, pull.y) > 0.01) {
        vec2 dir = normalize(b - a);
        vec2 n = vec2(-dir.y, dir.x);
        float band = dot(abs(n), halfSize);
        cover = min(cover, clamp(band + 0.5 - abs(dot(fragCoord - a, n)), 0.0, 1.0));
    }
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
