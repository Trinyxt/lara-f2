import Foundation

// Swift side of the UAT reachability harness UI. Arguments and the sink are passed in memory;
// see uatprobe_bridge.h.

func uatprobeCLIArgs() -> String? {
    return lara_uatprobe_args_from_cli(CommandLine.arguments)
}

func uatprobeRun(args: String, sink: String?) -> Int32 {
    return lara_uatprobe_run_args(args, sink)
}

enum UatProbeMode: Int, CaseIterable {
    case sanity = 0
    case model = 1
    case cycleNoKrw = 2
    case cycle = 3

    var title: String {
        switch self {
        case .sanity: return "A · Sanity 50"
        case .model: return "B · Model 20"
        case .cycleNoKrw: return "C · Cycle (no KRW)"
        case .cycle: return "D · Cycle"
        }
    }

    var args: String {
        switch self {
        case .sanity: return "-m sanity --iters 50"
        case .model: return "-m model --iters 20 --interval-ms 250"
        case .cycleNoKrw: return "-m cycle --no-krw"
        case .cycle: return "-m cycle"
        }
    }

    var needsCarrier: Bool { self != .cycleNoKrw }
}

// One worker queue so a double-tap cannot start two harness runs at once.
private let _uatprobeQueue = DispatchQueue(label: "lara.uatprobe", qos: .userInitiated)

func uatprobeStart(_ mode: UatProbeMode, sink: String, completion: @escaping (Int32) -> Void) {
    _uatprobeQueue.async {
        let rc = uatprobeRun(args: mode.args, sink: sink)
        completion(rc)
    }
}
