import AppKit

/// 「3.10.0」のようなバージョン番号。数字の区切りごとに比べる（文字列で比べると 3.10.0 が 3.9.0 より古くなる）
struct AppVersion: Comparable {
    let text: String
    private let numbers: [Int]

    /// 数字と「.」だけでできていないものは nil
    init?(_ text: String) {
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        let numbers = parts.compactMap { part in part.allSatisfy { ("0"..."9").contains($0) } ? Int(part) : nil }
        guard numbers.count == parts.count else { return nil }
        self.text = text
        self.numbers = numbers
    }

    private static func compare(_ a: AppVersion, _ b: AppVersion) -> Int {
        for i in 0..<max(a.numbers.count, b.numbers.count) {
            let x = i < a.numbers.count ? a.numbers[i] : 0, y = i < b.numbers.count ? b.numbers[i] : 0
            if x != y { return x < y ? -1 : 1 }
        }
        return 0
    }
    static func < (a: AppVersion, b: AppVersion) -> Bool { compare(a, b) < 0 }
    static func == (a: AppVersion, b: AppVersion) -> Bool { compare(a, b) == 0 }
}

/// GitHub の最新リリース。下書きとプレリリースは含まれない
enum AppUpdate {
    static let repository = "monokano/Glow-Id"
    /// README にダウンロードのリンクがあるので、リリースのページではなくメインのページを開く
    static var pageURL: URL { URL(string: "https://github.com/\(repository)")! }

    static func latestVersion() async throws -> AppVersion {
        var request = URLRequest(url: URL(string: "https://api.github.com/repos/\(repository)/releases/latest")!,
                                 cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try version(fromRelease: data)
    }

    static func version(fromRelease data: Data) throws -> AppVersion {
        struct Release: Decodable { let tag_name: String }
        guard let version = AppVersion(try JSONDecoder().decode(Release.self, from: data).tag_name) else {
            throw URLError(.cannotParseResponse)
        }
        return version
    }
}

/// GitHub の最新リリースとアプリのバージョンを比べて、結果をアラートで出す
@MainActor
enum UpdateChecker {
    private static var isChecking = false

    static func check() {
        guard !isChecking else { return }
        isChecking = true
        Task {
            let latest = try? await AppUpdate.latestVersion()
            // Task の中で runModal すると、閉じるまでメインキューが止まる。ほかのダイアログやメニューが開いていれば、閉じてから出す
            RunLoop.main.perform(inModes: [.default]) {
                MainActor.assumeIsolated {
                    show(latest)
                    isChecking = false
                }
            }
        }
    }

    private static func show(_ latest: AppVersion?) {
        let text = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        guard let latest, let current = AppVersion(text) else {
            showAlert(String(localized: "Couldn’t check for updates."),
                      String(localized: "Check your internet connection, or try again later."))
            return
        }
        let installed = String(localized: "You have version \(current.text).")
        guard current < latest else {
            showAlert(String(localized: "You have the latest version."), installed)
            return
        }
        if confirm(String(localized: "Version \(latest.text) is available."), installed,
                   action: String(localized: "Open Download Page"), cancel: String(localized: "Later")) {
            NSWorkspace.shared.open(AppUpdate.pageURL)
        }
    }

    private static func showAlert(_ title: String, _ message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.runModal()
    }

    private static func confirm(_ title: String, _ message: String, action: String, cancel: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: action)
        alert.addButton(withTitle: cancel).keyEquivalent = "\u{1b}"   // 「キャンセル」以外の名前でも esc で閉じる
        return alert.runModal() == .alertFirstButtonReturn
    }
}
