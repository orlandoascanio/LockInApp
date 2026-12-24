// Renders the Quietwhile app icon: the sleeper, a small dozing creature lit in
// 3D by a path tracer on the GPU. Regenerate every size with:
//   swiftc -O Scripts/app_icon.swift -o /tmp/app_icon && /tmp/app_icon FocusLock/Resources/AppIcon.iconset
//   cp FocusLock/Resources/AppIcon.iconset/*.png FocusLock/Assets.xcassets/AppIcon.appiconset/
//   iconutil -c icns FocusLock/Resources/AppIcon.iconset -o FocusLock/Resources/AppIcon.icns
//   cp FocusLock/Resources/AppIcon.iconset/icon_256x256.png docs/images/icon.png

import AppKit
import Metal

let shader = """
#include <metal_stdlib>
using namespace metal;

struct Params { int frame; int small; };
enum Material { Wall, Body };
struct Hit { float d; int m; };

static uint next(thread uint &s) {
    s = s * 747796405u + 2891336453u;
    uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return (w >> 22u) ^ w;
}
static float rnd(thread uint &s) { return float(next(s)) / 4294967296.0; }
static float3 hex(uint c) { return pow(float3((c >> 16) & 255, (c >> 8) & 255, c & 255) / 255., 2.2); }
static float smin(float a, float b, float k) { float q = max(k - abs(a - b), 0.) / k; return min(a, b) - q * q * k * .25; }
static float2 rot(float2 p, float a) { float c = cos(a), s = sin(a); return float2(c * p.x - s * p.y, s * p.x + c * p.y); }

/// The creature's own space: rising from the bottom edge, head tilted a little.
static float3 local(float3 p) { float3 q = p - float3(0, -.62, 0); q.xy = rot(q.xy, .10); return q; }

static Hit map(float3 p) {
    float3 q = local(p);
    float body = (length(q / float3(.88, 1.02, .75)) - 1.) * .75;
    float left = length((q - float3(-.47, .80, -.02)) / float3(.21, .25, .17)) - 1.;
    float right = length((q - float3(.47, .80, -.02)) / float3(.21, .25, .17)) - 1.;
    body = smin(body, min(left, right) * .17, .16) * .9;
    float wall = p.z + 1.3;
    return body < wall ? Hit{body, Body} : Hit{wall, Wall};
}
static float3 normalAt(float3 p) {
    float2 e = float2(1, -1) * .0006;
    return normalize(e.xyy * map(p + e.xyy).d + e.yyx * map(p + e.yyx).d + e.yxy * map(p + e.yxy).d + e.xxx * map(p + e.xxx).d);
}

/// A soft lilac room: one softbox up and to the left, a rim light on the right.
static float3 room(float3 d) {
    float box = smoothstep(.80, .90, dot(d, normalize(float3(-.55, .75, .65))));
    float rim = smoothstep(.86, .95, dot(d, normalize(float3(.9, .15, .25))));
    return mix(hex(0xB59BF2), hex(0xF6F0FF), d.y * .5 + .5) * .72 + box * float3(5.2, 4.9, 5.) + rim * hex(0xD9C8FF) * 1.5;
}
static float3 scatter(float3 n, thread uint &s) {
    float a = 6.2831853 * rnd(s), z = rnd(s) * 2. - 1., q = sqrt(1. - z * z);
    return normalize(n + float3(q * cos(a), q * sin(a), z) * .999);
}

/// Distance to a smile-shaped arc hanging below its centre, `half` radians each way.
static float smile(float2 p, float r, float half_) {
    if (abs(atan2(p.x, -p.y)) < half_) return abs(length(p) - r);
    float2 tip = r * float2(sin(half_), -cos(half_));
    return min(length(p - tip), length(p - float2(-tip.x, tip.y)));
}

static float3 trace(float3 o, float3 d, bool small, thread uint &s) {
    float3 through = 1, light = 0;
    for (int bounce = 0; bounce < 10; bounce++) {
        float t = 0; Hit k; bool hit = false;
        for (int i = 0; i < 220 && t < 14.; i++) {
            k = map(o + d * t);
            if (k.d < .0003) { hit = true; break; }
            t += k.d * .92;
        }
        if (!hit) { light += through * room(d); break; }
        float3 p = o + d * t, n = normalAt(p), albedo;
        float rough = .32, coat = 0;
        if (k.m == Wall) {
            albedo = mix(hex(0xBBA2F7), hex(0xE9DEFF), smoothstep(-1.4, 1.4, p.y));
        } else {
            float3 q = local(p);
            albedo = mix(hex(0x5A25D8), hex(0x9A74F5), smoothstep(-.3, 1.1, q.y));
            coat = .8;
            if (q.z > 0) {
                float blush = smoothstep(.15, .02, length(float2(abs(q.x) - .50, (q.y - .24) * 1.25)));
                albedo = mix(albedo, hex(0xFF8FC4), blush * .75);
                // At 16 and 32 pixels the face keeps only its eyes, drawn heavier.
                float eye = smile(float2(abs(q.x) - .30, q.y - .42), small ? .14 : .115, 1.2);
                float mouth = smile(float2(q.x, q.y - .255), .05, 1.1);
                if (eye < (small ? .05 : .026) || (!small && mouth < .017)) { albedo = hex(0x1C1233); coat = .12; }
            }
        }
        float fresnel = coat * (.04 + .96 * pow(1. - max(0., dot(-d, n)), 5.));
        if (rnd(s) < fresnel) {
            d = normalize(reflect(d, n) + rough * scatter(n, s));
            if (dot(d, n) < 0) d = reflect(d, n);
        } else {
            through *= albedo; d = scatter(n, s);
        }
        o = p + n * .0015;
        if (bounce > 4) {
            float keep = max(through.x, max(through.y, through.z));
            if (rnd(s) > keep) break;
            through /= keep;
        }
    }
    return min(light, 8.);
}

kernel void render(texture2d<float, access::read_write> sum [[texture(0)]], constant Params &params [[buffer(0)]],
                   uint2 g [[thread_position_in_grid]]) {
    uint s = g.x * 1973u + g.y * 9277u + uint(params.frame) * 26699u + 1u; next(s);
    float2 u = (float2(g) + float2(rnd(s), rnd(s))) / sum.get_width() * 2. - 1.; u.y = -u.y;
    float3 eye = float3(0, .05, 7), z = normalize(-eye), x = normalize(cross(z, float3(0, 1, 0))), y = cross(x, z);
    float3 c = trace(eye, normalize(x * u.x + y * u.y + z * 7.), params.small != 0, s);
    sum.write((params.frame == 0 ? float4(0) : sum.read(g)) + float4(c, 1), g);
}
"""

let device = MTLCreateSystemDefaultDevice()!
let queue = device.makeCommandQueue()!
let library = try! device.makeLibrary(source: shader, options: nil)
let pipeline = try! device.makeComputePipelineState(function: library.makeFunction(name: "render")!)

func context(_ size: Int) -> CGContext {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.interpolationQuality = .high
    return ctx
}

/// The full-bleed picture that goes inside the tile.
func picture(size: Int, samples: Int, small: Bool) -> CGImage {
    let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba32Float, width: size, height: size, mipmapped: false)
    descriptor.usage = [.shaderRead, .shaderWrite]
    descriptor.storageMode = .shared
    let texture = device.makeTexture(descriptor: descriptor)!
    for frame in 0..<samples {
        autoreleasepool {
            let buffer = queue.makeCommandBuffer()!, encoder = buffer.makeComputeCommandEncoder()!
            var params = (Int32(frame), Int32(small ? 1 : 0))
            encoder.setComputePipelineState(pipeline)
            encoder.setTexture(texture, index: 0)
            encoder.setBytes(&params, length: 8, index: 0)
            encoder.dispatchThreads(MTLSize(width: size, height: size, depth: 1),
                                    threadsPerThreadgroup: MTLSize(width: 16, height: 16, depth: 1))
            encoder.endEncoding()
            buffer.commit()
            buffer.waitUntilCompleted()
            if let error = buffer.error { fatalError("\(error)") }
        }
    }
    var sums = [Float](repeating: 0, count: size * size * 4)
    texture.getBytes(&sums, bytesPerRow: size * 16, from: MTLRegionMake2D(0, 0, size, size), mipmapLevel: 0)
    let ctx = context(size)
    let bytes = ctx.data!.assumingMemoryBound(to: UInt8.self)
    for y in 0..<size {
        for x in 0..<size {
            let i = (y * size + x) * 4, o = y * ctx.bytesPerRow + x * 4
            for channel in 0..<3 {
                var v = sums[i + channel] / sums[i + 3]
                if v > 0.7 { v = 0.7 + 0.3 * (1 - exp(-(v - 0.7) / 0.22)) } // roll highlights off
                bytes[o + channel] = UInt8(max(0, min(255, pow(v, 1 / 2.2) * 255 + 0.5)))
            }
            bytes[o + 3] = 255
        }
    }
    return ctx.makeImage()!
}

/// Superellipse ("squircle") close to Apple's icon shape.
func squircle(in rect: CGRect, n: CGFloat = 5.2) -> CGPath {
    let path = CGMutablePath()
    for i in 0...720 {
        let t = CGFloat(i) / 720 * 2 * .pi, c = cos(t), s = sin(t)
        let point = CGPoint(x: rect.midX + rect.width / 2 * copysign(pow(abs(c), 2 / n), c),
                            y: rect.midY + rect.height / 2 * copysign(pow(abs(s), 2 / n), s))
        i == 0 ? path.move(to: point) : path.addLine(to: point)
    }
    path.closeSubpath()
    return path
}

/// Apple's 1024 macOS grid: an 824pt tile centred with room for its shadow.
func icon(_ picture: CGImage, size: Int) -> CGImage {
    let ctx = context(size), k = CGFloat(size) / 1024
    ctx.scaleBy(x: k, y: k)
    let rect = CGRect(x: 100, y: 100, width: 824, height: 824), tile = squircle(in: rect)
    ctx.saveGState()
    // Shadows are in device pixels, not user space, so they are scaled by hand.
    ctx.setShadow(offset: CGSize(width: 0, height: -12 * k), blur: 28 * k, color: CGColor(gray: 0, alpha: 0.3))
    ctx.addPath(tile); ctx.setFillColor(CGColor(srgbRed: 0.8, green: 0.72, blue: 0.98, alpha: 1)); ctx.fillPath()
    ctx.restoreGState()
    ctx.addPath(tile); ctx.clip()
    ctx.draw(picture, in: rect)
    ctx.addPath(tile); ctx.setStrokeColor(CGColor(gray: 1, alpha: 0.28)); ctx.setLineWidth(5); ctx.strokePath()
    return ctx.makeImage()!
}

guard CommandLine.arguments.count == 2 else { fatalError("usage: app_icon <folder.iconset>") }
let large = picture(size: 1236, samples: 900, small: false)
let small = picture(size: 412, samples: 900, small: true)
for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = base * scale
        let png = NSBitmapImageRep(cgImage: icon(pixels <= 32 ? small : large, size: pixels)).representation(using: .png, properties: [:])!
        let name = "icon_\(base)x\(base)\(scale == 2 ? "@2x" : "").png"
        try! png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent(name))
    }
}
