// A caret like a flexible reed. Its thickness never changes: it glides to the
// next cell while its tail trails behind, sways once and settles. Sideways that
// is a slight bend; up and down it is a stretch along the caret's own length.
// Behind it, a pastel trail under the text: dots, paw prints, watercolor or fireflies.
// It draws the cursor, so the terminal's own has to be hidden:
//
//     cursor-opacity          = 0
//     custom-shader           = shaders/cursor_reed_trail.glsl
//     custom-shader-animation = false

// --- CONFIGURATION ---
// Which trail each kind of move leaves:
// 0 none, 1 ink dots, 2 paw prints, 3 watercolor, 4 fireflies
const int   RIGHT     = 1;     // typing, and moves to the right
const int   LEFT      = 3;     // backspace, and moves to the left
const int   LINES     = 2;     // any move to another line, up or down
const float TRAIL_OPACITY = 0.95;
const float TRAIL_SIZE    = 1.0;
const float DOT_SIZE      = 0.04;  // radius of the ink dots, in line heights
const int   ECHO      = 4;     // fainter marks further back while typing. 0: none

const float GLIDE     = 30.0;  // glide speed; 30 is runeterm's own smooth-cursor. Lower floats more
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

// The accent-colors of the config, blended into each other along the line.
vec3 accent(int i) {
    if (i == 0) return vec3(0.639, 0.745, 0.549);
    if (i == 1) return vec3(0.369, 0.506, 0.675);
    if (i == 2) return vec3(0.816, 0.529, 0.439);
    if (i == 3) return vec3(0.922, 0.796, 0.545);
    if (i == 4) return vec3(0.706, 0.557, 0.678);
    if (i == 5) return vec3(0.749, 0.380, 0.416);
    return vec3(0.506, 0.631, 0.757);
}

vec3 pastel(float x) {
    float u = mod(x, 7.0);
    int i = int(floor(u));
    int j = i == 6 ? 0 : i + 1;
    return toLinear(mix(accent(i), accent(j), smoothstep(0.0, 1.0, fract(u))));
}

float hash(float n) {
    return fract(sin(n * 12.9898) * 43758.5453);
}

// Smooth noise, for the watercolor's edge.
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = p - i;
    f = f * f * (3.0 - 2.0 * f);
    float n = i.x + i.y * 57.0;
    return mix(mix(hash(n), hash(n + 1.0), f.x), mix(hash(n + 57.0), hash(n + 58.0), f.x), f.y);
}

float disc(vec2 p, float radius) {
    return clamp(radius + 0.5 - length(p), 0.0, 1.0);
}

const float TRAIL_TIME = 0.8;  // every mark is gone by now (keep under 1 second)

// How much of the trail covers this pixel, 0 to 1. The caret went from `from` to
// `to` (its middle), t seconds ago.
float trailAt(int style, vec2 p, vec2 from, vec2 to, float line, float t) {
    vec2 path = to - from;
    float dist = length(path);
    vec2 dir = path / dist;
    float n = max(1.0, floor(dist / ((style == 2 || style == 4 ? 0.32 : 0.23) * line) + 0.5));
    float gap = dist / n;
    // A single step sideways is typing: the marks before it are gone from memory,
    // so echo them as if they had come at a steady pace.
    float first = n == 1.0 && abs(path.y) < 1.0 ? -float(ECHO) : 0.0;

    if (style == 3) {
        vec2 q = p - from;
        float along = dot(q, dir);
        float aside = dot(q, vec2(-dir.y, dir.x));
        float f = clamp(along / dist, first, 1.0);
        float age = t - min(-log(max(1.0 - f, 0.01)) / GLIDE, 0.15);
        if (f < 0.0) age += -f * 0.12;
        float fade = 1.0 - clamp(age / mix(0.35, 0.64, max(f, 0.0)), 0.0, 1.0);
        // Distance inside the wash, with a wobbly edge that creeps as it dries.
        float wobble = (noise(p / (0.2 * line)) - 0.5) * 0.14 * line;
        float reach = (abs(dir.x) > abs(dir.y) ? 0.27 : 0.14) * line * TRAIL_SIZE;
        float inside = min(reach - abs(aside), min(along - first * gap, dist - along) + 0.06 * line) + wobble;
        float body = smoothstep(0.0, 0.09 * line, inside);
        float rim = body * (1.0 - smoothstep(0.05 * line, 0.16 * line, inside));
        float strength = 0.35 + 0.65 * clamp((f - first) / (1.0 - first), 0.0, 1.0);
        return step(0.0, age) * fade * strength * (0.42 * body + 0.22 * rim);
    }

    // Marks sit a little under the letters; fireflies come off the caret's tip.
    vec2 origin = from + vec2(0.0, (style == 4 ? 0.18 : (style == 1 ? -0.28 : -0.24)) * line);
    float near = floor(dot(p - origin, dir) / gap);
    int around = style == 4 ? 2 : 1;
    float sum = 0.0;
    for (int k = -around; k <= around; k++) {
        float i = near + float(k);
        if (i < first || i > n - 1.0) continue;
        float f = (i + 0.5) / n;
        // Born when the caret passes; the oldest goes first.
        float age = t - min(-log(max(1.0 - max(f, 0.0), 0.01)) / GLIDE, 0.15);
        float life = mix(style == 1 ? 0.60 : 0.40, 0.64, max(f, 0.0));
        if (i < 0.0) age += -i * 0.12;
        if (age <= 0.0 || age >= life) continue;
        float left = 1.0 - age / life;
        float grow = smoothstep(0.0, 0.03, age);
        vec2 mark = origin + dir * gap * (i + 0.5);
        // The same place always gets the same step or speck.
        float id = floor((mark.x + mark.y * 3.0) / gap);
        vec2 q = p - mark;

        if (style == 1) {
            float radius = DOT_SIZE * line * TRAIL_SIZE * grow * sqrt(left);
            sum = max(sum, disc(q, radius) * smoothstep(0.0, 0.5, left));
        } else if (style == 2) {
            // Forward is up: one pad, three toes. Left and right feet take turns.
            float foot = mod(id, 2.0) * 2.0 - 1.0;
            float s = 0.052 * line * TRAIL_SIZE * mix(0.6, 1.0, grow);
            vec2 w = vec2(dot(q, vec2(dir.y, -dir.x)) - foot * 0.055 * line, dot(q, dir)) / s;
            float paw = disc(vec2(w.x * 0.8, w.y + 0.55) * s, 0.95 * s);
            paw = max(paw, disc((w - vec2(-1.15, 0.75)) * s, 0.48 * s));
            paw = max(paw, disc((w - vec2(0.0, 1.25)) * s, 0.52 * s));
            paw = max(paw, disc((w - vec2(1.15, 0.75)) * s, 0.48 * s));
            sum = max(sum, paw * smoothstep(0.0, 0.6, left));
        } else {
            float a = hash(id + 0.3);
            float b = hash(id + 7.7);
            q -= vec2((a - 0.5) * 0.18 + 0.06 * sin(age * 9.0 + a * 6.28), (b - 0.5) * 0.24 + age * (0.35 + 0.35 * a)) * line;
            float s = (0.028 + 0.020 * b) * line * TRAIL_SIZE;
            float d = dot(q, q) / (s * s);
            float twinkle = 0.7 + 0.3 * sin(age * 30.0 + b * 6.28);
            sum += (exp(-d) + 0.28 * exp(-d * 0.10)) * twinkle * grow * smoothstep(0.0, 0.7, left);
        }
    }
    return min(sum, 1.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    if (iCursorVisible == 0) return;

    // Cursors are (left, top, width, height) with y up.
    vec4 cur  = iCurrentCursor;
    vec4 prev = iPreviousCursor;
    float line = max(max(cur.w, prev.w), 2.0 * max(cur.z, prev.z));

    // Nearly every pixel is outside the box around the whole move: done.
    float margin = 1.25 * line + 1.0;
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
        // The curve of runeterm's smooth-cursor: every moment covers the same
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
    // The trail, only where letters leave room. Alpha is how much a letter covers.
    vec4 under = fragColor;
    vec3 bg = toLinear(iBackgroundColor);
    float mark = 0.0;
    // `move` points back to where the caret came from.
    int style = abs(move.y) > 0.5 * line ? LINES : (move.x < 0.0 ? RIGHT : LEFT);
    if (style > 0 && !still && t < TRAIL_TIME && dot(move, move) > 4.0) {
        vec2 half0 = vec2(0.0, 0.5);
        mark = trailAt(style, fragCoord, prev.xy - half0 * prev.w, cur.xy - half0 * cur.w, line, t) * TRAIL_OPACITY;
    }
    // The empty grid is the background colour at zero alpha. Take that part
    // out, but leave letters the weight runeterm shows them with, so they don't
    // turn bolder while the trail is under them (matters on light themes).
    float room = 1.0 - under.a;
    under.rgb = min(under.rgb, vec3(under.a));
    if (mark > 0.0) {
        // A cell with its own background (an editor's theme, a selection) is
        // solid, letters or not. There, letters are what differs from the top
        // edge of the line, which they don't reach.
        if (under.a > 0.99 && cur.w > cur.z) {
            float row = floor((cur.y - fragCoord.y) / cur.w);
            vec2 above = vec2(fragCoord.x, cur.y - row * cur.w - 1.5);
            vec3 d = abs(under.rgb - texture(iChannel0, above / iResolution.xy).rgb);
            room = 1.0 - clamp(max(d.r, max(d.g, d.b)) / 0.06, 0.0, 1.0);
            under *= 1.0 - mark * room;
        }
        bool light = dot(bg, vec3(0.3333)) > 0.4;
        vec3 shade = pastel((fragCoord.x + (iResolution.y - fragCoord.y) * 0.7) / (2.2 * line)) * (light ? 0.7 : 1.0);
        // Dots are small: brighter, to show up on a dark background.
        if (style == 1 && !light) shade = mix(shade, vec3(1.0), 0.2) * 1.15;
        under += vec4(shade, 1.0) * mark * room;
        fragColor = under;
    }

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

    vec3 ink = toLinear(iCurrentCursorColor.rgb);
    if (iCurrentCursorStyle == CURSORSTYLE_BLOCK) {
        // Text under a block turns to the background colour, to stay readable.
        // Text is what differs from the corner of the cell, which is always empty.
        vec3 paper = texture(iChannel0, vec2(cur.x + 0.5, cur.y - 1.5) / iResolution.xy).rgb;
        vec3 d = abs(texture(iChannel0, fragCoord / iResolution.xy).rgb - paper);
        ink = mix(ink, toLinear(iCursorText), smoothstep(0.05, 0.5, max(d.r, max(d.g, d.b))));
        cover *= BLOCK_OPACITY;
    }
    fragColor = mix(under, vec4(ink, 1.0), cover);
}
