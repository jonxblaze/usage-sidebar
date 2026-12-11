import Foundation

// Run with: bash scripts/test.sh
var failures = 0

func check(_ name: String, _ passed: Bool) {
    print(passed ? "PASS" : "FAIL", name)
    if !passed { failures += 1 }
}

func bucket(_ id: String, _ remaining: Double) -> [String: Any] {
    ["bucketId": id, "remainingFraction": remaining]
}

func group(_ name: String, _ buckets: [[String: Any]]) -> [String: Any] {
    ["displayName": name, "buckets": buckets]
}

func snapshot(_ groups: [[String: Any]]) -> UsageSnapshot? {
    guard let json = JSONMap(["groups": groups]),
          case .ok(let snap)? = AntigravityProvider.parseSummary(json) else { return nil }
    return snap
}

// Shape of a live RetrieveUserQuotaSummary reply from 2026-10-31.
let live = snapshot([
    group("Gemini Models", [bucket("gemini-weekly", 0.75), bucket("gemini-5h", 0.99)]),
    group("Claude and GPT models", [bucket("3p-weekly", 1), bucket("3p-5h", 1)]),
    group("Gemini 4 Argon", [bucket("gemini-argon-wtu-weekly", 0)]),
])
check("inner ring is plan session, not the exhausted model", live?.ringPercent?.rounded() == 1)
check("outer ring is plan weekly, not the exhausted model", live?.weeklyPercent == 25)
check("exhausted model keeps its row", live?.rows.last?.percentUsed == 100)
check("exhausted model is named", live?.rows.last?.title == "Gemini 4 Argon Weekly")
check("plan rows have short names", live?.rows.first?.title == "Weekly" && live?.rows[1].title == "Current session")
check("other groups keep their prefix", live?.rows[2].title == "Claude and GPT models Weekly")

let noPlanWeekly = snapshot([
    group("Claude and GPT models", [bucket("3p-weekly", 0.5), bucket("3p-5h", 0.2)]),
])
check("without plan weekly, ring is the highest bucket", noPlanWeekly?.ringPercent == 80)
check("without plan weekly, no outer ring", noPlanWeekly?.weeklyPercent == nil)

let onlyPlanWeekly = snapshot([group("Gemini Models", [bucket("gemini-weekly", 0.75)])])
check("without plan session, ring is plan weekly", onlyPlanWeekly?.ringPercent == 25)

let agyCLI = JSONMap([
    "status": "SUCCESS",
    "command": ["data": ["groups": [[
        "name": "Gemini Models",
        "buckets": [
            ["id": "gemini-weekly", "window": "weekly", "remaining_fraction": 0.3, "reset_time": "2026-12-13T05:01:52Z"],
            ["id": "gemini-5h", "window": "5h", "remaining_fraction": 0.94, "reset_time": "2026-12-11T07:48:48Z"],
        ],
    ]]]],
])!
guard case .ok(let agySnapshot)? = AntigravityProvider.parseCLI(agyCLI) else { fatalError("Antigravity CLI fixture did not parse") }
check("agy CLI session fills inner ring", agySnapshot.ringPercent?.rounded() == 6)
check("agy CLI weekly fills outer ring", agySnapshot.weeklyPercent == 70)
check("agy CLI resets are preserved", agySnapshot.rows.allSatisfy { $0.resetsAt != nil })

func copilot(sku: String, _ snapshots: [String: [String: Any]]) -> UsageSnapshot? {
    guard let json = JSONMap(["access_type_sku": sku, "quota_snapshots": snapshots]),
          case .ok(let snap) = CopilotProvider.parse(json) else { return nil }
    return snap
}

// Shape of a live copilot_internal/user reply on a free account, 2026-10-31.
let free = copilot(sku: "free_limited_copilot", [
    "premium_interactions": ["entitlement": 0, "percent_remaining": 0.0, "unlimited": false],
    "chat": ["entitlement": 200, "percent_remaining": 75.0, "unlimited": false],
    "completions": ["entitlement": 2000, "percent_remaining": 100.0, "unlimited": false],
])
check("free plan has no premium row", free?.rows.map(\.title) == ["Chat", "Completions"])
check("free plan ring is the highest limit", free?.ringPercent == 25)
check("free plan is labeled", free?.detail == "Free plan")

let paid = copilot(sku: "copilot_for_individual_user", [
    "premium_interactions": ["entitlement": 300, "percent_remaining": 60.0, "unlimited": false],
    "chat": ["entitlement": 0, "percent_remaining": 100.0, "unlimited": true],
    "completions": ["entitlement": 0, "percent_remaining": 100.0, "unlimited": true],
])
check("paid plan ring is premium", paid?.ringPercent == 40)
check("paid plan keeps unlimited rows", paid?.rows.map(\.title) == ["Premium", "Chat", "Completions"])
check("paid plan has no free label", paid?.detail == nil)
check("copilot has no outer ring", paid?.weeklyPercent == nil)

let exhausted = copilot(sku: "copilot_for_individual_user", [
    "premium_interactions": ["entitlement": 300, "percent_remaining": 0.0, "unlimited": false],
])
check("used-up premium still reads 100", exhausted?.ringPercent == 100)

check("bar scale spans the full width in order", BarTone.stops.map(\.location) == [0, 0.33, 0.66, 1])

func claude(session: Double, weekly: Double) -> UsageSnapshot? {
    guard let json = JSONMap([
        "five_hour": ["utilization": session],
        "seven_day": ["utilization": weekly],
    ]), case .ok(let snap) = ClaudeProvider.parse(json) else { return nil }
    return snap
}

// Shape of a live /api/oauth/usage reply from 2026-10-31, just after a reset.
let lowClaude = claude(session: 2, weekly: 43)
check("claude 2 means 2%, not 200%", lowClaude?.ringPercent == 2)
check("claude weekly row is unchanged", lowClaude?.rows.last?.percentUsed == 43)
check("claude outer ring is weekly", lowClaude?.weeklyPercent == 43)
check("claude 1 means 1%, not 100%", claude(session: 1, weekly: 1)?.ringPercent == 1)
check("claude full session reads 100", claude(session: 100, weekly: 43)?.ringPercent == 100)

func codex(_ limits: [String: Any]) -> UsageSnapshot? {
    guard let json = JSONMap(["rate_limit": limits]),
          case .ok(let snap) = CodexProvider.parse(json) else { return nil }
    return snap
}

let codexBoth = codex([
    "primary_window": ["used_percent": 18, "limit_window_seconds": 18_000, "reset_at": 1_800_000_000],
    "secondary_window": ["used_percent": 46, "limit_window_seconds": 604_800, "reset_at": 1_800_500_000],
])
check("codex session fills inner ring", codexBoth?.ringPercent == 18)
check("codex weekly fills outer ring", codexBoth?.weeklyPercent == 46)
check("codex windows show reset times", codexBoth?.rows.allSatisfy { $0.resetsAt != nil } == true)

let codexWeeklyOnly = codex([
    "primary_window": ["used_percent": 31, "limit_window_seconds": 604_800, "reset_at": 1_800_500_000],
    "secondary_window": NSNull(),
])
check("codex weekly-only response leaves inner ring empty", codexWeeklyOnly != nil && codexWeeklyOnly?.ringPercent == nil)
check("codex weekly-only response labels its row weekly", codexWeeklyOnly?.rows.map(\.title) == ["Weekly"])
check("codex weekly-only response fills outer ring", codexWeeklyOnly?.weeklyPercent == 31)

let codexLegacy = codex([
    "five_hour": ["percent_left": 75, "reset_time_ms": 1_800_000_000_000],
    "weekly": ["percent_left": 20, "reset_time_ms": 1_800_500_000_000],
])
check("codex legacy remaining percent becomes used percent", codexLegacy?.ringPercent == 25 && codexLegacy?.weeklyPercent == 80)
check("codex missing windows shows an error", CodexProvider.parse(JSONMap(["rate_limit": [:]])!) == .error("Codex usage payload had no quota windows."))

func grokStatus(period: String, _ extra: [String: Any] = ["creditUsagePercent": 21.0]) -> ProviderStatus? {
    var config = extra
    config["currentPeriod"] = ["type": period, "end": "2026-11-08T00:00:00Z"]
    guard let json = JSONMap(["config": config]) else { return nil }
    return GrokProvider.parse(json)
}

func grokSnapshot(period: String, _ extra: [String: Any] = ["creditUsagePercent": 21.0]) -> UsageSnapshot? {
    guard case .ok(let snap)? = grokStatus(period: period, extra) else { return nil }
    return snap
}

let grokWeekly = grokSnapshot(period: "USAGE_PERIOD_TYPE_WEEKLY")
check("grok without a build slice has an empty inner ring", grokWeekly != nil && grokWeekly?.ringPercent == nil)
let grokBoth = grokSnapshot(period: "USAGE_PERIOD_TYPE_WEEKLY", [
    "creditUsagePercent": 21.0,
    "productUsage": [
        ["product": "GrokChat", "usagePercent": 12.0],
        ["product": "GrokBuild", "usagePercent": 9.0],
    ],
])
check("grok inner ring is grok build", grokBoth?.ringPercent == 9)
check("grok outer ring stays weekly credits", grokBoth?.weeklyPercent == 21)
let grokOnlyChat = grokSnapshot(period: "USAGE_PERIOD_TYPE_WEEKLY", [
    "creditUsagePercent": 21.0,
    "productUsage": [["product": "GrokChat", "usagePercent": 12.0]],
])
check("another product never fills the inner ring", grokOnlyChat != nil && grokOnlyChat?.ringPercent == nil)
check("grok weekly fills the outer ring", grokWeekly?.weeklyPercent == 21)
check("grok caption falls back to weekly", grokStatus(period: "USAGE_PERIOD_TYPE_WEEKLY")?.ringCaption == "21%")
let grokMonthly = grokSnapshot(period: "USAGE_PERIOD_TYPE_MONTHLY")
check("grok monthly stays on the inner ring", grokMonthly?.ringPercent == 21)
check("grok monthly has no outer ring", grokMonthly != nil && grokMonthly?.weeklyPercent == nil)
let grokProducts = grokSnapshot(period: "USAGE_PERIOD_TYPE_WEEKLY", [
    "productUsage": [["product": "GrokBuild", "usagePercent": 9.0]],
])
check("grok without credits keeps the product ring", grokProducts?.ringPercent == 9)
check("grok without credits has no outer ring", grokProducts != nil && grokProducts?.weeklyPercent == nil)

let grokCLI = JSONMap([
    "status": "ok",
    "usedPercent": 43.8,
    "period": "weekly",
    "resetsAt": "2026-12-15T02:43:17Z",
])!
guard case .ok(let grokCLISnapshot)? = GrokProvider.parseCLI(grokCLI) else { fatalError("Grok CLI fixture did not parse") }
check("grok CLI weekly fills outer ring", grokCLISnapshot.weeklyPercent == 43.8)
check("grok CLI without a product slice leaves inner ring empty", grokCLISnapshot.ringPercent == nil)
check("grok CLI reset is preserved", grokCLISnapshot.rows.first?.resetsAt != nil)

func weeklyStatus(_ percent: Double?) -> ProviderStatus {
    .ok(UsageSnapshot(ringPercent: 5, ringUnlimited: false, rows: [], detail: nil, weeklyPercent: percent))
}
check("weekly progress is a fraction", weeklyStatus(43).weeklyProgress == 0.43)
check("weekly progress stops at full", weeklyStatus(150).weeklyProgress == 1)
check("no weekly data draws no ring", weeklyStatus(nil).weeklyProgress == nil)
check("errors draw no weekly ring", ProviderStatus.error("").weeklyProgress == nil)
check("loading draws no weekly ring", ProviderStatus.loading.weeklyProgress == nil)

let grok = ProviderEntry.builtIn(.grok)
let noSignIn = ProviderStatus.notSignedIn(hint: "")
let expired = ProviderStatus.missingAuth(hint: "")
check("no sign-in hides a built-in", !grok.isVisible(status: noSignIn, wasSeen: false))
check("first check hides a built-in", !grok.isVisible(status: .loading, wasSeen: false))
check("expired sign-in stays visible", grok.isVisible(status: expired, wasSeen: false))
check("errors stay visible", grok.isVisible(status: .error(""), wasSeen: false))
check("a seen built-in stays visible", grok.isVisible(status: noSignIn, wasSeen: true))
let customEntry = ProviderEntry.custom(CustomProvider(name: "x", color: .blue, usageURL: "https://x.test", percentPath: "p"))
check("custom providers always show", customEntry.isVisible(status: .loading, wasSeen: false))

var gate = PopoverGate()
check("first present shows", gate.present("claude", isShown: false) == .show)
check("same present updates", gate.present("claude", isShown: true) == .update)
check("switch closes first", gate.present("grok", isShown: true) == .closeThenShow)
check("old ring cannot dismiss the new request", gate.dismiss("claude", isShown: true) == .close)
check("close hands the popover to the waiting ring", gate.didClose() == .handoff(closed: "claude", next: "grok"))
check("waiting ring is now shown", gate.present("grok", isShown: true) == .update)
check("outside close notifies that ring", gate.dismiss("grok", isShown: true) == .close && gate.didClose() == .notify("grok"))
check("a missed present can show again", gate.present("claude", isShown: false) == .show)

check(
    "a committed switch shows the new ring and drops the old one",
    PopoverGate.afterClose(closed: "claude", pending: "grok", stillWanted: ["grok"]) == .showNext("grok", drop: "claude")
)
check(
    "a cancelled switch restores the ring that is still presented",
    PopoverGate.afterClose(closed: "claude", pending: nil, stillWanted: ["claude"]) == .restore("claude")
)
check(
    "a real dismiss clears the ring nobody wants",
    PopoverGate.afterClose(closed: "claude", pending: nil, stillWanted: []) == .notify("claude")
)
check("short sheet keeps its height", PopoverMeasure.height(ideal: 220, screenVisible: 1000) == 220)
check("tall sheet stops at the screen margin", PopoverMeasure.height(ideal: 5000, screenVisible: 1000) == 936)
check("tiny screen still leaves a sheet", PopoverMeasure.height(ideal: 5000, screenVisible: 100) == 160)

// A CLI that leaves a background child holding stdout must not stall the read.
let daemonCLI = FileManager.default.temporaryDirectory.appendingPathComponent("usage-sidebar-test-cli.sh")
try! "#!/bin/sh\necho '{\"status\":\"ok\"}'\nsleep 30 &\nexit 0\n".write(to: daemonCLI, atomically: true, encoding: .utf8)
try! FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: daemonCLI.path)
let cliStart = Date()
let cliJSON = ProcessRun.json(executable: daemonCLI.path, arguments: [], timeout: 8)
check("CLI JSON is read when a child keeps stdout open", cliJSON?.string("status") == "ok")
check("CLI JSON does not wait for that child", Date().timeIntervalSince(cliStart) < 3)
try? FileManager.default.removeItem(at: daemonCLI)

// A CLI that ignores SIGTERM is still killed when it times out.
let stubbornCLI = FileManager.default.temporaryDirectory.appendingPathComponent("usage-sidebar-test-stubborn.sh")
let stubbornPid = FileManager.default.temporaryDirectory.appendingPathComponent("usage-sidebar-test-stubborn.pid")
try! "#!/bin/sh\necho $$ > '\(stubbornPid.path)'\ntrap '' TERM\nwhile :; do sleep 0.1; done\n".write(to: stubbornCLI, atomically: true, encoding: .utf8)
try! FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: stubbornCLI.path)
check("a hung CLI returns nothing", ProcessRun.json(executable: stubbornCLI.path, arguments: [], timeout: 1) == nil)
usleep(200_000)
let hungPid = (try? String(contentsOf: stubbornPid, encoding: .utf8)).flatMap { Int32($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
check("a CLI that ignores SIGTERM is killed", hungPid != nil && kill(hungPid!, 0) != 0)
try? FileManager.default.removeItem(at: stubbornCLI)
try? FileManager.default.removeItem(at: stubbornPid)

exit(failures == 0 ? 0 : 1)
