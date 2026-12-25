// 媒体区频谱：垫在歌词背后的一条波形带。
// sketchybar 每次更新都要重画组件窗口：30fps 往 graph 里 --push，实测 sketchybar +18%。
// 所以波形不进栏：栏里只留一个宽 0 的锚点组件（歌词区右缘），这里开一块透明、点不中的小窗，
// 插在栏底色窗口和歌词文字窗口之间，CAShapeLayer 每帧只换路径。
// 可见范围贴着歌词宽度伸缩，颜色取自专辑封面；收到 USR1 立刻重查这两样。
// 用法: viz_overlay <锚点> <cava 配置> <线色> <填充色> <窗口宽 pt> <歌词组件> <封面组件>
//       颜色是 0xAARRGGBB：取不到封面颜色时用它，取到了只沿用它的透明度
import AppKit

let args = CommandLine.arguments
guard args.count >= 8, let bandW = Double(args[5]) else {
  print("Usage: \(args[0]) <anchor> <cava-config> <line-color> <fill-color> <width> <lyric-item> <cover-item>")
  exit(1)
}
let anchorItem = args[1], lyricItem = args[6], coverItem = args[7]
// USR1 默认动作是退出：刚启动时 media.lua 就可能戳过来（换封面），必须第一时间先忽略，后面再接管
signal(SIGUSR1, SIG_IGN)
let SKETCHYBAR = "/opt/homebrew/bin/sketchybar"
let BASE: CGFloat = 4 // 波形底边离栏底
let PEAK: CGFloat = 0.8 // 最高占栏高的比例
let PAD: CGFloat = 16 // 歌词两侧多露出的渐隐留白
let IDLE_W: CGFloat = 110 // 没有歌词时，标题旁边留一小段
let FPS = 30.0 // 和 cava.conf 的 framerate 一致：帧间插值的时长

func color(_ s: String) -> CGColor {
  let v = UInt32(s.replacingOccurrences(of: "0x", with: ""), radix: 16) ?? 0xffffffff
  return CGColor(srgbRed: CGFloat((v >> 16) & 0xff) / 255, green: CGFloat((v >> 8) & 0xff) / 255,
                 blue: CGFloat(v & 0xff) / 255, alpha: CGFloat(v >> 24) / 255)
}
let themeLine = color(args[3])
let themeFill = color(args[4])

// ---- cava 子进程（被 kill / 正常退出时带走它）----
var cavaPid: pid_t = 0
// 信号处理里只能用 async-signal-safe 的调用：kill + _exit；先装好再拉 cava，中间被杀也不留孤儿
for sig in [SIGTERM, SIGINT, SIGHUP] {
  signal(sig) { _ in
    if cavaPid > 0 { kill(cavaPid, SIGTERM) }
    _exit(0)
  }
}
let cava = Process()
cava.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/cava")
cava.arguments = ["-p", args[2]]
let pipe = Pipe()
cava.standardOutput = pipe
cava.standardError = FileHandle.nullDevice
do { try cava.run() } catch { exit(1) }
cavaPid = cava.processIdentifier
atexit { if cavaPid > 0 { kill(cavaPid, SIGTERM) } }

// ---- 排进 sketchybar 的窗口中间 ----
// NSWindow 的 order(_:relativeTo:) 只认本进程的窗口；直接用 SkyLight 的 SLSOrderWindow（yabai 也这么排）
typealias ConnFn = @convention(c) () -> Int32
typealias OrderFn = @convention(c) (Int32, UInt32, Int32, UInt32) -> Int32
let sky = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY)
let slsConn = dlsym(sky, "SLSMainConnectionID").map { unsafeBitCast($0, to: ConnFn.self)() } ?? 0
let slsOrder = dlsym(sky, "SLSOrderWindow").map { unsafeBitCast($0, to: OrderFn.self) }

// 栏底色窗口：sketchybar 在这块屏顶上最宽的那个窗口（每个组件另有自己的小窗口叠在它上面）
func barWindow(_ cg: CGRect) -> (id: CGWindowID, layer: Int)? {
  let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
  var best: (id: CGWindowID, layer: Int, w: CGFloat)?
  for w in list where (w[kCGWindowOwnerName as String] as? String) == "sketchybar" {
    guard let b = w[kCGWindowBounds as String] as? [String: CGFloat],
          let x = b["X"], let y = b["Y"], let width = b["Width"],
          y == cg.minY, x <= cg.midX, cg.midX <= x + width,
          let id = w[kCGWindowNumber as String] as? Int, let layer = w[kCGWindowLayer as String] as? Int
    else { continue }
    if width > (best?.w ?? 0) { best = (CGWindowID(id), layer, width) }
  }
  return best.map { ($0.id, $0.layer) }
}

// ---- 封面取色：挑最鲜艳的一批像素取平均，再提亮到深色栏上看得清；黑白封面返回 nil ----
func vividColor(_ path: String) -> CGColor? {
  let opts = [kCGImageSourceCreateThumbnailFromImageAlways: true,
              kCGImageSourceThumbnailMaxPixelSize: 24] as CFDictionary
  guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
        let img = CGImageSourceCreateThumbnailAtIndex(src, 0, opts) else { return nil }
  let w = img.width, h = img.height
  var px = [UInt8](repeating: 0, count: w * h * 4)
  guard let ctx = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
  ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
  // 分数 = 最大分量 - 最小分量（≈ 饱和度 × 亮度）：灰、暗的像素自然排到后面
  var scored: [(score: CGFloat, r: CGFloat, g: CGFloat, b: CGFloat)] = []
  for i in stride(from: 0, to: px.count, by: 4) {
    let r = CGFloat(px[i]) / 255, g = CGFloat(px[i + 1]) / 255, b = CGFloat(px[i + 2]) / 255
    scored.append((max(r, g, b) - min(r, g, b), r, g, b))
  }
  scored.sort { $0.score > $1.score }
  let top = scored.prefix(max(1, scored.count / 10))
  guard let best = top.first, best.score > 0.2 else { return nil }
  let n = CGFloat(top.count)
  let avg = NSColor(srgbRed: top.reduce(0) { $0 + $1.r } / n, green: top.reduce(0) { $0 + $1.g } / n,
                    blue: top.reduce(0) { $0 + $1.b } / n, alpha: 1)
  var hue: CGFloat = 0, sat: CGFloat = 0, bri: CGFloat = 0, a: CGFloat = 0
  avg.getHue(&hue, saturation: &sat, brightness: &bri, alpha: &a)
  return NSColor(hue: hue, saturation: min(max(sat, 0.4), 0.85), brightness: max(bri, 0.85), alpha: 1).cgColor
}

final class Overlay {
  let panel: NSPanel
  let line = CAShapeLayer()
  let mask = CAShapeLayer()
  let fill = CAGradientLayer()
  let fade = CAGradientLayer()
  var cg = CGRect.zero // 窗口在 sketchybar 坐标（左上原点）里的位置

  init() {
    panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                    backing: .buffered, defer: false)
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    panel.ignoresMouseEvents = true
    panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
    let root = CALayer()
    panel.contentView!.layer = root
    panel.contentView!.wantsLayer = true
    // 填充：上实下虚，用波形路径做遮罩
    fill.mask = mask
    line.fillColor = nil
    line.lineWidth = 1.0
    line.lineJoin = .round
    root.addSublayer(fill)
    root.addSublayer(line)
    // 可见范围 + 两头渐隐：只挪这块遮罩，波形本身铺满整个窗口
    fade.startPoint = CGPoint(x: 0, y: 0.5)
    fade.endPoint = CGPoint(x: 1, y: 0.5)
    fade.colors = [CGColor.clear, CGColor.white, CGColor.white, CGColor.clear]
    fade.locations = [0, 0.12, 0.88, 1]
    root.mask = fade
    tint(nil, animated: false)
  }

  func tint(_ c: CGColor?, animated: Bool) {
    let l = c?.copy(alpha: themeLine.alpha) ?? themeLine
    let f = c?.copy(alpha: themeFill.alpha) ?? themeFill
    CATransaction.begin()
    CATransaction.setDisableActions(!animated)
    CATransaction.setAnimationDuration(0.8)
    line.strokeColor = l
    fill.colors = [f, f.copy(alpha: f.alpha * 0.15)!]
    CATransaction.commit()
  }

  func place(_ cg: CGRect, top: CGFloat) {
    self.cg = cg
    let r = CGRect(x: cg.minX, y: top - cg.maxY, width: cg.width, height: cg.height) // Cocoa 是左下原点
    panel.setFrame(r, display: false)
    let s = panel.backingScaleFactor
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    for l in [line, mask, fill] as [CALayer] {
      l.frame = CGRect(origin: .zero, size: r.size)
      l.contentsScale = s
    }
    fade.contentsScale = s
    CATransaction.commit()
  }

  // 有歌词：贴着歌词两侧各多 PAD；没有：标题旁边留一小段。换句时 0.3s 伸缩过去
  func reveal(_ lyric: CGRect?, animated: Bool) {
    let lo = lyric.map { $0.minX - PAD } ?? (cg.maxX - IDLE_W)
    let hi = lyric.map { $0.maxX + PAD } ?? cg.maxX
    let x0 = max(lo, cg.minX) - cg.minX, x1 = min(hi, cg.maxX) - cg.minX
    CATransaction.begin()
    CATransaction.setDisableActions(!animated)
    CATransaction.setAnimationDuration(0.3)
    CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeOut))
    fade.frame = CGRect(x: x0, y: 0, width: max(x1 - x0, 0), height: cg.height)
    CATransaction.commit()
  }

  // 插到栏底色正上方 = 所有组件窗口下面，歌词字压在波形上
  func tuck() {
    guard let bar = barWindow(cg) else { return }
    panel.level = NSWindow.Level(rawValue: bar.layer)
    let above = CGWindowListCopyWindowInfo([.optionOnScreenAboveWindow], bar.id) as? [[String: Any]]
    if (above?.last?[kCGWindowNumber as String] as? Int) != panel.windowNumber {
      if !panel.isVisible { panel.orderFrontRegardless() }
      _ = slsOrder?(slsConn, UInt32(panel.windowNumber), 1, bar.id) // 1 = 排在 bar 正上方
    }
  }

  func draw(_ v: [CGFloat], smooth: Bool) {
    let size = cg.size
    guard v.count > 1, size.width > 0 else { return }
    let dx = size.width / CGFloat(v.count - 1)
    let peak = size.height * PEAK - BASE
    let pts = v.enumerated().map { CGPoint(x: CGFloat($0.offset) * dx, y: BASE + $0.element * peak) }
    // 过相邻点中点的二次曲线：平滑，不会冲出取值范围；每帧控制点个数一样，CA 才能在两帧间插值
    let curve = CGMutablePath()
    curve.move(to: pts[0])
    for i in 1..<pts.count {
      let mid = CGPoint(x: (pts[i - 1].x + pts[i].x) / 2, y: (pts[i - 1].y + pts[i].y) / 2)
      curve.addQuadCurve(to: mid, control: pts[i - 1])
    }
    curve.addLine(to: pts[pts.count - 1])
    let area = curve.mutableCopy()!
    area.addLine(to: CGPoint(x: size.width, y: 0))
    area.addLine(to: CGPoint(x: 0, y: 0))
    area.closeSubpath()
    // 顺滑：新路径在一帧的时间里线性插值过去（60Hz 屏上每帧都有中间态），而不是 30fps 硬切
    CATransaction.begin()
    CATransaction.setDisableActions(!smooth)
    CATransaction.setAnimationDuration(1 / FPS)
    CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .linear))
    line.path = curve
    mask.path = area
    CATransaction.commit()
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
// 以下状态只在主线程读写
var overlays: [String: Overlay] = [:]
var lastFrame: [CGFloat] = []
var lyricRects: [String: CGRect] = [:] // 没歌词 = 空
var artColor: CGColor?
var hiddenSince: Date? // 锚点从什么时候起一直不显示
var failingSince: Date? // 从什么时候起一直没问到
var polling = false
var lastPoll = Date.distantPast
var lastGeom: [String] = []

// ---- 问 sketchybar：组件 JSON；没问到（重载后它会忙好几分钟，查询直接超时）返回 nil ----
func query(_ name: String) -> [String: Any]? {
  let p = Process()
  p.executableURL = URL(fileURLWithPath: SKETCHYBAR)
  p.arguments = ["--query", name]
  let out = Pipe()
  p.standardOutput = out
  p.standardError = FileHandle.nullDevice
  guard (try? p.run()) != nil else { return nil }
  // sketchybar 忙的时候查询会卡住：1.5s 还没回就掐掉，算这次没问到
  DispatchQueue.global().asyncAfter(deadline: .now() + 1.5) { if p.isRunning { p.terminate() } }
  let data = out.fileHandleForReading.readDataToEndOfFile()
  p.waitUntilExit()
  try? out.fileHandleForReading.close()
  return try? JSONSerialization.jsonObject(with: data) as? [String: Any]
}

func drawing(_ j: [String: Any]) -> Bool {
  ((j["geometry"] as? [String: Any])?["drawing"] as? String) == "on"
}

// 各块屏上的位置（sketchybar 的左上原点全局坐标）；不在这块屏上的组件给 -9999（g_nirvana），跳过
func rects(_ j: [String: Any]) -> [String: CGRect] {
  guard drawing(j), let rs = j["bounding_rects"] as? [String: [String: [CGFloat]]] else { return [:] }
  var res: [String: CGRect] = [:]
  for (k, r) in rs {
    guard let o = r["origin"], let s = r["size"], o.count == 2, s.count == 2, o[0] > -9000 else { continue }
    res[k] = CGRect(x: o[0], y: o[1], width: s[0], height: s[1])
  }
  return res
}

let queue = DispatchQueue(label: "viz.query")
var queuedArt = "" // 只在 queue 上读写：上一次算过颜色的封面

// 歌词宽度 + 封面颜色：收到 USR1（media.lua 换句 / 换封面时发）和启动时查
func refreshLyricAndArt() {
  queue.async {
    guard let lj = query(lyricItem), let cj = query(coverItem) else { return }
    let lr = rects(lj)
    let bg = (cj["icon"] as? [String: Any])?["background"] as? [String: Any]
    let img = (bg?["image"] as? [String: Any]) ?? [:]
    let path = drawing(cj) && (img["drawing"] as? String) == "on" ? (img["value"] as? String ?? "") : ""
    // 取色在这条队列上做，别占主线程（主线程要按 30fps 画波形）
    var tint: CGColor?? = nil // 外层 nil = 封面没变
    if path != queuedArt {
      queuedArt = path
      tint = .some(path.isEmpty ? nil : vividColor(path))
    }
    DispatchQueue.main.async {
      lyricRects = lr
      if let c = tint {
        artColor = c
        for o in overlays.values { o.tint(c, animated: true) }
      }
      for (k, o) in overlays { o.reveal(lyricRects[k], animated: true) }
    }
  }
}

// 锚点位置（只在换歌、旁边组件变宽时会动）
func pollAnchor() {
  polling = true
  lastPoll = Date()
  queue.async {
    guard let j = query(anchorItem) else {
      DispatchQueue.main.async {
        polling = false
        failingSince = failingSince ?? Date()
        if Date().timeIntervalSince(failingSince!) > 90 { exit(0) } // sketchybar 一直不回：多半已经退了
      }
      return
    }
    let rs = rects(j)
    DispatchQueue.main.async {
      polling = false
      failingSince = nil
      // 锚点一直不显示（暂停了但没被 kill）：20s 后自己退，cava 跟着走
      hiddenSince = rs.isEmpty ? (hiddenSince ?? Date()) : nil
      if let h = hiddenSince, Date().timeIntervalSince(h) > 20 { exit(0) }
      for k in overlays.keys where rs[k] == nil {
        overlays.removeValue(forKey: k)?.panel.orderOut(nil)
      }
      let top = NSScreen.screens.first?.frame.height ?? 0
      for (k, a) in rs {
        // 窗口：锚点往左铺 bandW
        let cg = CGRect(x: a.minX - CGFloat(bandW), y: a.minY, width: CGFloat(bandW), height: a.height)
        let fresh = overlays[k] == nil
        let o = overlays[k] ?? Overlay()
        overlays[k] = o
        if o.cg != cg {
          o.place(cg, top: top)
          if fresh { o.tint(artColor, animated: false) }
          o.reveal(lyricRects[k], animated: !fresh)
          if !lastFrame.isEmpty { o.draw(lastFrame, smooth: false) }
        }
        o.tuck()
      }
    }
  }
}

// 锚点右边（同一行）的 sketchybar 组件窗口：位置大小都没变，锚点就没动。
// 每个组件都有自己的窗口，读窗口列表不起进程；以前每秒起一个 sketchybar --query
func rightOfAnchor() -> [String] {
  let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
  var res: [String] = []
  for w in list where (w[kCGWindowOwnerName as String] as? String) == "sketchybar" {
    guard let b = w[kCGWindowBounds as String] as? [String: CGFloat],
          let x = b["X"], let y = b["Y"], let width = b["Width"], let h = b["Height"],
          overlays.values.contains(where: { y == $0.cg.minY && x >= $0.cg.maxX - 1 })
    else { continue }
    res.append("\(x),\(y),\(width),\(h)")
  }
  return res.sorted()
}

let usr1 = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main)
usr1.setEventHandler { refreshLyricAndArt() }
usr1.resume()
refreshLyricAndArt()
// 每秒只看一眼窗口列表：右边有组件窗口变了才去问锚点位置，另外每 10s 兜底问一次；
// 还没有波形窗口（刚启动 / 锚点不显示）时照旧每秒问
Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
  if polling { return } // 上一轮还没问完（sketchybar 忙），别再排队
  let g = rightOfAnchor()
  if overlays.isEmpty || g != lastGeom || Date().timeIntervalSince(lastPoll) >= 10 {
    lastGeom = g
    pollAnchor()
  } else {
    for o in overlays.values { o.tuck() }
  }
}.fire()

// ---- 读 cava：一行一帧，";" 分隔，0-100 ----
Thread.detachNewThread {
  let fh = pipe.fileHandleForReading
  var buf = Data()
  var silent = false
  var sent: [CGFloat] = []
  while true {
    let chunk = fh.availableData
    if chunk.isEmpty { // cava 退了（多半是没有录音权限）
      DispatchQueue.main.async { exit(0) }
      return
    }
    buf.append(chunk)
    while let nl = buf.firstIndex(of: 10) {
      let line = String(decoding: buf[buf.startIndex..<nl], as: UTF8.self)
      buf.removeSubrange(buf.startIndex...nl)
      // cava 会往 stdout 打几行提示（"shader file is empty..."），不是数据行就跳过
      let v = line.split(separator: ";").compactMap { Int($0) }.map { CGFloat($0) / 100 }
      if v.count < 2 { continue }
      let loud = v.contains { $0 > 0 }
      // 静音只画一帧平线，之后不再刷新
      if !loud && silent { continue }
      silent = !loud
      // 和上一帧差不到 1 像素就不提交
      if v.count == sent.count && zip(v, sent).allSatisfy({ abs($0 - $1) < 0.02 }) { continue }
      sent = v
      DispatchQueue.main.async {
        lastFrame = v
        for o in overlays.values { o.draw(v, smooth: true) }
      }
    }
  }
}

app.run()
