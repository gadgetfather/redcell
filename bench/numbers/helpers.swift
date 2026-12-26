// Lists the helper processes macOS runs for an app: helpers PID
import Foundation

typealias Responsible = @convention(c) (Int32) -> Int32
guard CommandLine.arguments.count > 1, let app = Int32(CommandLine.arguments[1]),
      let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "responsibility_get_pid_responsible_for_pid") else { exit(1) }
let responsible = unsafeBitCast(symbol, to: Responsible.self)
var pids = [Int32](repeating: 0, count: 8192)
let n = proc_listallpids(&pids, Int32(pids.count * 4))
for pid in pids[0..<Int(max(n, 0))] where pid > 0 && pid != app && responsible(pid) == app { print(pid) }
