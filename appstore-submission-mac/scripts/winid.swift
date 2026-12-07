import CoreGraphics
import Foundation

// Usage: winid <pid>  → prints "<windowID> <width>x<height>" of the largest on-screen window of that process.
let pid = Int32(CommandLine.arguments[1])!
let list = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String: Any]]
let windows = list.filter { ($0[kCGWindowOwnerPID as String] as? Int32) == pid && ($0[kCGWindowLayer as String] as? Int) == 0 }
let best = windows.max { a, b in
    let ra = a[kCGWindowBounds as String] as! [String: CGFloat], rb = b[kCGWindowBounds as String] as! [String: CGFloat]
    return ra["Width"]! * ra["Height"]! < rb["Width"]! * rb["Height"]!
}
if let best, let id = best[kCGWindowNumber as String] as? Int {
    let r = best[kCGWindowBounds as String] as! [String: CGFloat]
    print("\(id) \(Int(r["Width"]!))x\(Int(r["Height"]!))")
}
