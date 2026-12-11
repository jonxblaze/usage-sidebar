import Foundation

enum CodexProvider {
    static let usageURL = "https://chatgpt.com/backend-api/wham/usage"

    private struct SignIn {
        let token: String
        let accountID: String
    }

    static func fetch() async -> ProviderStatus {
        let authURL = Secrets.home.appendingPathComponent(".codex/auth.json")
        guard let data = Secrets.readFile(authURL) else {
            return .notSignedIn(hint: BuiltInProvider.codex.missingHint)
        }
        guard let signIn = signIn(from: data) else {
            return .missingAuth(hint: "Sign in to Codex with ChatGPT to see its quota.")
        }
        do {
            let response = try await HTTP.request(
                url: usageURL,
                headers: [
                    "Authorization": "Bearer \(signIn.token)",
                    "ChatGPT-Account-Id": signIn.accountID,
                    "Accept": "application/json",
                    "Origin": "https://chatgpt.com",
                    "Referer": "https://chatgpt.com/",
                ],
                followRedirects: false
            )
            if response.status == 401 || response.status == 403 {
                return .missingAuth(hint: "Codex sign-in expired. Open Codex to refresh it.")
            }
            guard (200..<300).contains(response.status), let json = JSONMap(response.json) else {
                return .error("Codex usage request failed (\(response.status)).")
            }
            return parse(json)
        } catch HTTP.HTTPError.rateLimited(let delay) {
            return .rateLimited(until: Date().addingTimeInterval(delay))
        } catch HTTP.HTTPError.transport {
            return .error("Could not reach chatgpt.com.")
        } catch {
            return .error("Codex usage unavailable.")
        }
    }

    static func parse(_ json: JSONMap) -> ProviderStatus {
        guard let limits = json.map("rate_limit", "rate_limits") else {
            return .error("Codex usage payload had no rate limits.")
        }
        var session: UsageRow?
        var weekly: UsageRow?
        for (map, defaultWeekly) in [
            (limits.map("five_hour", "primary_window", "primary"), false),
            (limits.map("weekly", "secondary_window", "secondary"), true),
        ] {
            guard let map, let row = window(map) else { continue }
            let isWeekly = map.double("limit_window_seconds").map { $0 >= 172_800 } ?? defaultWeekly
            if isWeekly { weekly = row } else { session = row }
        }
        guard session != nil || weekly != nil else {
            return .error("Codex usage payload had no quota windows.")
        }
        var rows: [UsageRow] = []
        if var session { session.title = "Current session"; rows.append(session) }
        if var weekly { weekly.title = "Weekly"; rows.append(weekly) }
        return .ok(UsageSnapshot(
            ringPercent: session?.percentUsed,
            ringUnlimited: false,
            rows: rows,
            detail: nil,
            weeklyPercent: weekly?.percentUsed
        ))
    }

    private static func signIn(from data: Data) -> SignIn? {
        guard let root = JSONMap.parse(data), root.string("auth_mode") == "chatgpt",
              let tokens = root.map("tokens"),
              let token = tokens.string("access_token"),
              let accountID = tokens.string("account_id") else { return nil }
        return SignIn(token: token, accountID: accountID)
    }

    private static func window(_ map: JSONMap) -> UsageRow? {
        let percent: Double
        if let used = map.double("used_percent", "usedPercent"), used.isFinite {
            percent = UsageMath.clampedPercent(used)
        } else if let left = map.double("percent_left"), left.isFinite {
            percent = UsageMath.usedFromRemainingPercent(left)
        } else {
            return nil
        }
        return UsageRow(
            title: "",
            resetsAt: DateParse.date(from: map.any("reset_at", "resetsAt", "reset_time_ms")),
            percentUsed: percent,
            unlimited: false
        )
    }
}
