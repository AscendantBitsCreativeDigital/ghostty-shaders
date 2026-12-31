// Ascendant Bits — reverse matrix rain.
//
// Faint binary digits drift UP the screen in brand colors. Every column is
// fed from the ASCII bits of the word "ascendant" (9 letters x 8 bits = 72
// bits), each column starting at a different offset, so the word is
// constantly rotating through the stream. Ascending bits, spelling
// "ascendant". LOL.
//
// Tweak the constants below.

// ---- brand colors (RGB 0-1) ------------------------------------------------
// Each stream picks one of these at random; its head glows white.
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
const float SPEED       = 1.6;            // base rows per second (upward)
const float SPEED_VAR   = 1.2;            // per-column speed variation
const float TRAIL_ROWS  = 14.;            // length of each bit stream
const float STREAM_ODDS = 0.55;           // 0-1, chance a stream exists
const float INTENSITY   = 0.38;           // overall subtlety (0.2 = ghostly)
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

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 term = texture(iChannel0, uv);

    // Ghostty's fragCoord origin is TOP-left (y grows downward), so flip y to
    // get a normal y-up space for the rain and the glyphs.
    vec2 fc = vec2(fragCoord.x, iResolution.y - fragCoord.y);
    float vy = fc.y / iResolution.y; // 0 = bottom of screen, 1 = top
    vec2 cell = fc / CELL;
    float col = floor(cell.x);
    vec2 local = fract(cell);

    // Per-column randomness
    float colRnd  = hash11(col * 1.7 + 3.1);
    float colRnd2 = hash11(col * 5.3 + 11.7);
    float speed   = SPEED + SPEED_VAR * colRnd;

    // "w" is a coordinate that rides upward with the stream: content fixed at
    // w appears higher on screen as time passes (y = w + speed * t).
    float w = cell.y - speed * iTime;
    float row = floor(w);

    // Streams repeat every PERIOD rows. phase goes 0 -> 1 up the stream, so
    // the brightest cell (phase ~ 1) is the head, leading UPWARD, with the
    // trail fading out below it: the Matrix, in reverse.
    float period = TRAIL_ROWS + 6. + 10. * colRnd2;
    float u = w / period + colRnd * 17.;
    float streamId = floor(u);
    float phase = fract(u);

    float exists = step(1. - STREAM_ODDS, hash21(vec2(col, streamId)));
    // Only the last TRAIL_ROWS rows of each period glow; the rest is dark gap.
    float inTrail = smoothstep(1. - TRAIL_ROWS / period, 1., phase);
    float trail = pow(inTrail, 1.6) * exists;

    // Each column reads the word's bits from its own offset, advancing one bit
    // per row. Going up a column you read: a s c e n d a n t a s c e ...
    int bitIndex = int(row) + int(floor(col)) * 7 + int(colRnd * 72.);
    float bit = wordBit(bitIndex);

    float g = glyph(local, bit);

    // Head cell pops in the accent color, trail settles to primary.
    float head = smoothstep(0.93, 1.0, phase) * exists;
    int pick = int(floor(hash21(vec2(col + 91., streamId)) * 8.));
    vec3 bitColor = mix(brandColor(pick), vec3(1.), head);

    // Occasional flicker, plus fade toward the top of the screen
    float flicker = 0.85 + 0.15 * sin(iTime * 6. + hash21(vec2(col, row)) * 40.);
    float topFade = 1. - TOP_FADE * vy;

    float strength = g * trail * flicker * topFade * INTENSITY;
    // Heads are allowed to glow a touch brighter
    strength *= 1. + 1.2 * head;

    // Only draw over the terminal background, never over text
    float bg = 1. - smoothstep(TERM_THRESH * 0.6, TERM_THRESH, luminance(term.rgb));

    vec3 outRgb = term.rgb + bitColor * strength * bg;
    fragColor = vec4(outRgb, term.a);
}
