// Ascendant Bits — reverse matrix rain.
//
// Faint binary digits drift UP the screen in brand colors. Every column is
// fed from the ASCII bits of the word "ascendant" (9 letters x 8 bits = 72
// bits). Every stream has its own random speed, length and color, and each
// glyph keeps cycling through the word's bits as it climbs, so "ascendant"
// is constantly rotating through the ascending bits. LOL.
//
// Tweak the constants below.

// ---- brand colors (RGB 0-1) ------------------------------------------------
// Each stream picks one of these at random; its head is a brighter version of that color.
vec3 brandColor(int i) {
    if (i == 0) return vec3(0.973, 0.000, 0.051); // Red              #F8000D
    if (i == 1) return vec3(0.984, 0.443, 0.000); // Chilean Fire     #FB7100
    if (i == 2) return vec3(0.996, 0.706, 0.000); // Selective Yellow #FEB400
    if (i == 3) return vec3(0.176, 0.780, 0.141); // Apple            #2DC724
    if (i == 4) return vec3(0.098, 0.745, 1.000); // Dodger Blue      #19BEFF
    if (i == 5) return vec3(0.494, 0.000, 0.722); // Purple           #7E00B8
    if (i == 6) return vec3(1.000, 1.000, 1.000); // White            #FFFFFF
    return              vec3(1.000, 0.831, 0.251); // Bright Sun       #FFD440
}

// ---- look & feel -----------------------------------------------------------
const vec2  CELL        = vec2(16., 26.); // glyph cell size in pixels (w, h)
const int   LANES       = 4;              // independent streams per column
const float SPEED_MIN   = 1.5;            // slowest stream, rows per second (upward)
const float SPEED_MAX   = 7.0;            // fastest stream
const float MIN_TRAIL   = 6.;             // shortest trail, in rows
const float MAX_TRAIL   = 20.;            // longest trail, in rows
const float STREAM_ODDS = 0.9;            // 0-1, chance a lane spawns a stream
const float ROTATE_MIN  = 0.6;            // word rotation through glyphs, bits/sec
const float ROTATE_VAR  = 1.2;            // extra random rotation per column
const float GLIDE_MIN   = 1.5;            // glyph grid scroll speed, rows/sec
const float GLIDE_VAR   = 2.5;            // extra random scroll per column
const float INTENSITY   = 0.26;           // overall subtlety (0.2 = ghostly)
const float TOP_FADE    = 0.75;           // how much bits fade toward the top
const float TERM_THRESH = 0.18;           // terminal luminance counted as "background"

// ---- the word --------------------------------------------------------------
// "ascendant" as ASCII: a s c e n d a n t
const int WORD_LEN = 9;
const int WORD[9] = int[9](97, 115, 99, 101, 110, 100, 97, 110, 116);

float hash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float luminance(vec3 c) {
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

// k-th bit (0..71) of the word "ascendant", most significant bit first.
float wordBit(int k) {
    int total = WORD_LEN * 8;
    k = ((k % total) + total) % total;
    int letter = WORD[k / 8];
    return float((letter >> (7 - (k % 8))) & 1);
}

float segDist(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0., 1.);
    return length(pa - ba * h);
}

// Coverage (0-1) of a "0" or "1" glyph. p is the cell-local coord in [0,1]^2.
float glyph(vec2 p, float bit) {
    vec2 q = p - 0.5;
    float aa = 0.06;
    if (bit < 0.5) {
        // "0": an oval ring
        float d = abs(length(q / vec2(0.26, 0.36)) - 1.0) * 0.26;
        return smoothstep(0.075 + aa, 0.075 - aa, d);
    }
    // "1": stem + flag + foot
    float d = segDist(q, vec2(0.04, -0.34), vec2(0.04, 0.34));
    d = min(d, segDist(q, vec2(0.04, 0.34), vec2(-0.16, 0.20)));
    d = min(d, segDist(q, vec2(-0.14, -0.34), vec2(0.22, -0.34)));
    return smoothstep(0.065 + aa, 0.065 - aa, d);
}

// One stream of bits, climbing. Returns brightness 0-1 for screen row r in
// this lane. A shader has no memory between frames, so each stream's position
// is a pure function of time: time is cut into "epochs" per lane, and every
// epoch re-rolls (via hash) the stream's speed, length, delay and color.
// That gives every stream its own random speed.
//   outHead  - 1 when this row is the leading (top) bit
//   outColor - palette index for this stream
float lane(float col, float laneIdx, float y, float rows,
           out float outHead, out int outColor) {
    float seed = col * 3.17 + laneIdx * 17.31;
    float epochLen = (rows + MAX_TRAIL) / SPEED_MIN * (1.0 + 0.5 * hash11(seed + 1.3));
    float t = iTime + hash11(seed + 2.9) * epochLen; // desync lanes/columns
    float epoch = floor(t / epochLen);
    float tau = t - epoch * epochLen;

    float h0 = hash21(vec2(seed, epoch));
    float h1 = hash21(vec2(seed + 5.1, epoch));
    float h2 = hash21(vec2(seed + 9.7, epoch));
    float h3 = hash21(vec2(seed + 13.3, epoch));
    float h4 = hash21(vec2(seed + 19.9, epoch));

    float spd   = mix(SPEED_MIN, SPEED_MAX, h0 * h0);   // skewed toward slower
    float trail = mix(MIN_TRAIL, MAX_TRAIL, h1);
    float delay = h2 * epochLen * 0.25;
    float exists = step(1. - STREAM_ODDS, h3);

    // Head starts just below the screen and climbs at its own speed.
    float headRow = spd * (tau - delay) - 1.;
    float d = headRow - y;                              // rows behind the head
    // Soft leading edge (no hard cutoff at the head) so motion stays smooth.
    float inside = smoothstep(-0.8, 0.5, d) * step(d, trail) * step(delay, tau);

    outHead = (1. - smoothstep(0., 1.4, d)) * inside;
    outColor = int(floor(h4 * 8.));
    return pow(clamp(1. - d / trail, 0., 1.), 1.8) * inside * exists;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 term = texture(iChannel0, uv);

    // Ghostty's fragCoord origin is TOP-left (y grows downward), so flip y to
    // get a normal y-up space for the rain and the glyphs.
    vec2 fc = vec2(fragCoord.x, iResolution.y - fragCoord.y);
    float vy = fc.y / iResolution.y; // 0 = bottom of screen, 1 = top
    vec2 cell = fc / CELL;
    float col = floor(cell.x);
    float rows = iResolution.y / CELL.y;

    float colRnd = hash11(col * 1.7 + 3.1);

    // Each column's glyph grid scrolls up continuously (sub-cell), so digits
    // glide instead of hopping cell to cell.
    float sy = cell.y - (GLIDE_MIN + GLIDE_VAR * colRnd) * iTime;
    float r = floor(sy);
    vec2 local = vec2(fract(cell.x), fract(sy));

    // Strongest of this column's lanes wins the cell.
    float b = 0., head = 0.;
    int pick = 0;
    for (int l = 0; l < LANES; l++) {
        float h; int c;
        float v = lane(col, float(l), cell.y, rows, h, c);
        if (v > b) { b = v; head = h; pick = c; }
    }

    // The word rotates through every glyph: the bit index steps with time,
    // independent of the stream's own motion, so each digit keeps cycling
    // a s c e n d a n t ... as it climbs. Each column has its own offset/rate.
    float rotRate = ROTATE_MIN + ROTATE_VAR * colRnd;
    float rot = iTime * rotRate;
    int bitIndex = int(r) + int(col) * 7 + int(colRnd * 72.) - int(floor(rot));
    // Morph between the current bit and the next so digits never pop.
    float g = mix(glyph(local, wordBit(bitIndex)),
                  glyph(local, wordBit(bitIndex - 1)),
                  smoothstep(0.55, 1.0, fract(rot)));

    // Heads are a brighter, slightly lighter version of the stream's own color.
    vec3 base = brandColor(pick);
    vec3 bitColor = mix(base, mix(base, vec3(1.), 0.35) * 1.3, head);

    float flicker = 0.93 + 0.07 * sin(iTime * 2.5 + hash11(col * 9.1) * 40.);
    float topFade = 1. - TOP_FADE * vy;

    float strength = g * b * flicker * topFade * INTENSITY;
    strength *= 1. + 0.7 * head;

    // Only draw over the terminal background, never over text
    float bg = 1. - smoothstep(TERM_THRESH * 0.6, TERM_THRESH, luminance(term.rgb));

    vec3 outRgb = term.rgb + bitColor * strength * bg;
    fragColor = vec4(outRgb, term.a);
}
