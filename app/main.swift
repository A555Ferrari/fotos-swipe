// Fotos-Swipe
//   no arguments   opens the window
//   --check        compares the saved list with Photos, deletes nothing
//   --delete       moves the listed photos to "Recently Deleted" (macOS asks for confirmation)
//   --allow-favorites   with --delete: also favorites
// --check and --delete write their result to ergebnis.json in the data folder.
import Cocoa
import Photos
import WebKit

let data = NSHomeDirectory() + "/Library/Application Support/Fotos-Swipe"
let german = Locale.preferredLanguages.first?.hasPrefix("de") ?? false
func t(_ de: String, _ en: String) -> String { german ? de : en }

// MARK: - --check and --delete

func json(_ file: String) -> [String: Any]? {
  guard let d = FileManager.default.contents(atPath: data + "/" + file) else { return nil }
  return (try? JSONSerialization.jsonObject(with: d)) as? [String: Any]
}

func work(delete: Bool, allowFavorites: Bool) -> [String: Any] {
  try? FileManager.default.removeItem(atPath: data + "/ergebnis.json")  // never leave an old result behind
  var r: [String: Any] = ["ok": false, "time": ISO8601DateFormatter().string(from: Date()), "mode": delete ? "delete" : "check", "deleted": 0]
  func stop(_ m: String) -> [String: Any] { r["message"] = m; return r }
  guard let list = json("fertig.json")?["loeschen"] as? [[String: Any]], !list.isEmpty else { return stop("No saved list (fertig.json). Click the copy button in the app first.") }
  let ids = list.compactMap { $0["id"] as? String }
  r["listed"] = list.count
  r["bytes"] = list.reduce(0) { $0 + (($1["size"] as? NSNumber)?.intValue ?? 0) }
  var last: [String: String] = [:]
  for line in ((try? String(contentsOfFile: data + "/log.jsonl", encoding: .utf8)) ?? "").split(separator: "\n") {
    if let e = (try? JSONSerialization.jsonObject(with: Data(line.utf8))) as? [String: Any], let i = e["id"] as? String { last[i] = e["aktion"] as? String }
  }
  let wrong = ids.filter { last[$0] != "loeschen" }.count + (list.count - Set(ids).count)
  if wrong > 0 { return stop("\(wrong) entries do not match the swipe log. Nothing was deleted.") }

  let wait = DispatchSemaphore(value: 0); var status = PHAuthorizationStatus.notDetermined
  PHPhotoLibrary.requestAuthorization(for: .readWrite) { status = $0; wait.signal() }
  wait.wait()
  guard status == .authorized else { return stop("No full access to Photos. Allow it in System Settings > Privacy & Security > Photos.") }

  let keys = ids.map { $0 + "/L0/001" }
  let assets = PHAsset.fetchAssets(withLocalIdentifiers: keys, options: nil)
  var favorites = Set<String>()
  assets.enumerateObjects { a, _, _ in if a.isFavorite { favorites.insert(String(a.localIdentifier.prefix(36))) } }
  r["found"] = assets.count
  r["favorites"] = list.filter { favorites.contains($0["id"] as? String ?? "") }.compactMap { $0["name"] as? String }
  if assets.count == 0 { return stop("None of the listed photos are in Photos any more.") }
  if !delete { r["ok"] = true; return stop("Check passed. Nothing was deleted.") }
  if !favorites.isEmpty && !allowFavorites { return stop("The list contains favorites. Ask the user, then run again with --allow-favorites.") }

  do { try PHPhotoLibrary.shared().performChangesAndWait { PHAssetChangeRequest.deleteAssets(assets) } }
  catch { return stop("Not deleted, the user cancelled or Photos refused: \(error.localizedDescription)") }
  let left = PHAsset.fetchAssets(withLocalIdentifiers: keys, options: nil).count
  r["deleted"] = assets.count - left
  if left > 0 { return stop("\(left) photos are still there.") }
  let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd-HHmmss"
  try? FileManager.default.createDirectory(atPath: data + "/runden", withIntermediateDirectories: true)
  try? FileManager.default.moveItem(atPath: data + "/fertig.json", toPath: data + "/runden/" + f.string(from: Date()) + "-fertig.json")
  r["ok"] = true
  return stop("Moved to Recently Deleted. The space is free once the user empties it.")
}

// MARK: - Window

final class App: NSObject, NSApplicationDelegate, WKUIDelegate {
  var win: NSWindow!, web: WKWebView!, server: Process?
  let res = Bundle.main.resourcePath!

  func applicationDidFinishLaunching(_ n: Notification) {
    let bar = NSMenu(), item = NSMenuItem(), sub = NSMenu(); bar.addItem(item); item.submenu = sub
    sub.addItem(withTitle: t("Über Fotos-Swipe", "About Fotos-Swipe"), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
    sub.addItem(.separator())
    sub.addItem(withTitle: t("Fotos-Swipe beenden", "Quit Fotos-Swipe"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    NSApp.mainMenu = bar
    web = WKWebView(frame: .zero); web.uiDelegate = self
    win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1100, height: 800), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
    win.title = "Fotos-Swipe"; win.minSize = NSSize(width: 860, height: 520); win.contentView = web
    win.backgroundColor = NSColor(white: 0.08, alpha: 1)
    win.center(); win.setFrameAutosaveName("main"); win.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
    page(t("Lade die aktuellen Fotos …", "Loading your photos …"))
    PHPhotoLibrary.requestAuthorization(for: .readWrite) { _ in DispatchQueue.global().async { self.start() } }
  }

  func page(_ text: String) {
    web.loadHTMLString("<meta charset=utf-8><body style='background:#141414;color:#eee;font:17px -apple-system;display:grid;place-items:center;height:95vh'><div>\(text)</div>", baseURL: nil)
  }

  func python(_ file: String) -> Process {
    let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/python3"); p.arguments = ["-B", res + "/" + file]; return p
  }

  func start() {
    let fm = FileManager.default
    try? fm.createDirectory(atPath: data, withIntermediateDirectories: true)
    try? fm.removeItem(atPath: data + "/AGENTS.md"); try? fm.copyItem(atPath: res + "/AGENTS.md", toPath: data + "/AGENTS.md")
    let lib = python("library.py"); try? lib.run(); lib.waitUntilExit()
    if lib.terminationStatus != 0 {
      let old = fm.fileExists(atPath: data + "/items.json")
      DispatchQueue.main.sync {
        let a = NSAlert(); a.messageText = t("Aktuelle Fotos konnten nicht geladen werden", "Your photos could not be loaded")
        a.informativeText = t("Erlaube Fotos-Swipe den vollen Zugriff unter Systemeinstellungen > Datenschutz & Sicherheit > Fotos und starte die App neu.", "Allow full access for Fotos-Swipe in System Settings > Privacy & Security > Photos and restart the app.") + (old ? t(" Ich zeige die letzte Liste.", " Showing the last list.") : "")
        a.runModal(); if !old { NSApp.terminate(nil) }
      }
    }
    let s = python("server.py"), out = Pipe(); s.standardOutput = out
    try? s.run(); server = s
    let port = String(data: out.fileHandleForReading.availableData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    DispatchQueue.main.async {
      if Int(port) != nil { self.web.load(URLRequest(url: URL(string: "http://127.0.0.1:\(port)/?lang=\(german ? "de" : "en")")!)); self.win.makeFirstResponder(self.web) }
      else { self.page(t("Start hat nicht geklappt. Beende die App und öffne sie nochmals.", "Could not start. Quit the app and open it again.")) }
    }
  }

  func webView(_ w: WKWebView, runJavaScriptAlertPanelWithMessage m: String, initiatedByFrame f: WKFrameInfo, completionHandler h: @escaping () -> Void) {
    let a = NSAlert(); a.messageText = m; a.runModal(); h()
  }
  func webView(_ w: WKWebView, runJavaScriptConfirmPanelWithMessage m: String, initiatedByFrame f: WKFrameInfo, completionHandler h: @escaping (Bool) -> Void) {
    let a = NSAlert(); a.messageText = m; a.addButton(withTitle: t("Ja", "Yes")); a.addButton(withTitle: t("Abbrechen", "Cancel")); h(a.runModal() == .alertFirstButtonReturn)
  }
  func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { true }
  func applicationWillTerminate(_ n: Notification) { server?.terminate() }
}

let args = CommandLine.arguments, app = NSApplication.shared, ui = App()
if args.contains("--check") || args.contains("--delete") {
  app.setActivationPolicy(.accessory)
  DispatchQueue.global().async {
    let r = work(delete: args.contains("--delete"), allowFavorites: args.contains("--allow-favorites"))
    let d = try! JSONSerialization.data(withJSONObject: r, options: [.prettyPrinted, .sortedKeys])
    try? d.write(to: URL(fileURLWithPath: data + "/ergebnis.json"))
    print(String(data: d, encoding: .utf8)!)
    exit(r["ok"] as? Bool == true ? 0 : 1)
  }
} else {
  app.delegate = ui
  app.setActivationPolicy(.regular)
}
app.run()
