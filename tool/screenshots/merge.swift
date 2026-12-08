// Composes a set of screenshots (in the order given) into one contact-sheet
// grid image, each tile kept at its original full pixel size so the UI text
// stays exactly as readable as the source shot.
//
//   merge <output.png> <input1.png> [input2.png ...]
//
// (capture.sh compiles this once with `swiftc`, same as frame.swift, and
// calls it per device+locale when MERGE_SCREENSHOT=1.)
import AppKit

let args = CommandLine.arguments
guard args.count >= 3 else {
  FileHandle.standardError.write(
    "usage: merge <out.png> <in1.png> [in2.png ...]\n".data(using: .utf8)!)
  exit(2)
}
let outPath = args[1]
let inPaths = Array(args[2...])

let images: [CGImage] = inPaths.map { path in
  guard let img = NSImage(contentsOfFile: path),
        let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    FileHandle.standardError.write("cannot read \(path)\n".data(using: .utf8)!)
    exit(1)
  }
  return cg
}

// A roughly square grid regardless of how many shots are passed in.
let n = images.count
let cols = Int(ceil(sqrt(Double(n))))
let rows = Int(ceil(Double(n) / Double(cols)))

let cellW = CGFloat(images.map(\.width).max()!)
let cellH = CGFloat(images.map(\.height).max()!)
let gap = max(cellW, cellH) * 0.02

let canvasW = cellW * CGFloat(cols) + gap * CGFloat(cols + 1)
let canvasH = cellH * CGFloat(rows) + gap * CGFloat(rows + 1)

guard let ctx = CGContext(
  data: nil, width: Int(canvasW), height: Int(canvasH), bitsPerComponent: 8, bytesPerRow: 0,
  space: CGColorSpace(name: CGColorSpace.sRGB)!,
  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }

ctx.setFillColor(CGColor(gray: 0.85, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: canvasW, height: canvasH))

for (i, image) in images.enumerated() {
  let col = i % cols, row = i / cols
  let cellX = gap + CGFloat(col) * (cellW + gap)
  let cellYFromTop = gap + CGFloat(row) * (cellH + gap)
  let imgW = CGFloat(image.width), imgH = CGFloat(image.height)
  let x = cellX + (cellW - imgW) / 2
  let yFromTop = cellYFromTop + (cellH - imgH) / 2
  let y = canvasH - yFromTop - imgH // CGContext's origin is bottom-left.
  ctx.draw(image, in: CGRect(x: x, y: y, width: imgW, height: imgH))
}

guard let out = ctx.makeImage() else { exit(1) }
let rep = NSBitmapImageRep(cgImage: out)
guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try! png.write(to: URL(fileURLWithPath: outPath))
