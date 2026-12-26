// Opens a file in an app that isn't running and times it from outside: time_open APP FILE LABEL [keep]
//
// window_ms: until the app has a normal window larger than 200 x 200 on screen.
// quiet_ms:  until the start of the first full second, after that window, in which the app uses less than 5% of a core.
// Without `keep` the app is stopped afterwards.
import CoreGraphics
import Foundation

let args = CommandLine.arguments
guard args.count > 3, let app = Bundle(path: args[1]), let given = app.executablePath else {
    print("time_open APP FILE LABEL [keep]"); exit(1)
}
// macOS reports a running program by its real path, without links such as /tmp.
let exe = realpath(given, nil).map { String(cString: $0) } ?? given
let name = (args[1] as NSString).lastPathComponent
let apple = app.bundleIdentifier?.hasPrefix("com.apple.") ?? false

func now() -> Double { Double(DispatchTime.now().uptimeNanoseconds) / 1e9 }

func running() -> [Int32] {
    var pids = [Int32](repeating: 0, count: 8192)
    let n = proc_listallpids(&pids, Int32(pids.count * 4))
    return pids[0..<Int(max(n, 0))].filter { pid in
        var path = [CChar](repeating: 0, count: 4096)
        return proc_pidpath(pid, &path, 4096) > 0 && String(cString: path) == exe
    }
}

var base = mach_timebase_info_data_t()
mach_timebase_info(&base)

/// Seconds of processor time the app has used.
func used(_ pid: Int32) -> Double {
    var r = rusage_info_v4()
    let ok = withUnsafeMutablePointer(to: &r) {
        $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) }
    }
    return ok == 0 ? Double(r.ri_user_time + r.ri_system_time) * Double(base.numer) / Double(base.denom) / 1e9 : -1
}

func hasWindow(_ pid: Int32) -> Bool {
    let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
    return list.contains { w in
        guard w["kCGWindowOwnerPID"] as? Int32 == pid, w["kCGWindowLayer"] as? Int == 0,
              let b = w["kCGWindowBounds"] as? [String: Double] else { return false }
        return b["Width"]! > 200 && b["Height"]! > 200
    }
}

if !running().isEmpty { print("\(name) is already running. Quit it first."); exit(2) }
let open = Process()
open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
// Apple's apps get the file from macOS, and leave out the windows they had last time. Redcell takes a path.
open.arguments = apple ? ["-n", "-a", args[1], args[2], "--args", "-ApplePersistenceIgnoreState", "YES"] : ["-n", args[1], "--args", args[2]]
let start = now()
try! open.run()
var pid: Int32 = 0
while pid == 0 {
    pid = running().first ?? 0
    if now() - start > 30 { print("\(name) didn't start"); exit(3) }
    usleep(2000)
}
var window = -1.0, quiet = -1.0, next = 0.0
var samples: [(at: Double, used: Double)] = []
while quiet < 0 && now() - start < 180 {
    if window < 0 && hasWindow(pid) { window = now() - start }
    let t = now() - start
    if t >= next {
        samples.append((t, used(pid)))
        next = t + 0.05
        if window >= 0, let last = samples.last, let first = samples.last(where: { $0.at <= last.at - 1 }), first.at >= window,
           (last.used - first.used) / (last.at - first.at) < 0.05 { quiet = first.at }
    }
    if kill(pid, 0) != 0 { print("\(name) ended by itself"); exit(4) }
    usleep(5000)
}
print(String(format: "%@ %@ window_ms=%.0f quiet_ms=%.0f cpu_s=%.2f", name, args[3], window * 1000, quiet * 1000, used(pid)))
if args.count < 5 {
    kill(pid, SIGTERM)
    while kill(pid, 0) == 0 { usleep(20000) }
}
