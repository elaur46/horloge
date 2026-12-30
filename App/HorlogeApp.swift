import SwiftUI
import WebKit

@main
struct HorlogeApp: App {
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            PageView()
                .ignoresSafeArea()
                .statusBarHidden(true)               // masque la vraie petite heure
                .preferredColorScheme(.dark)
                .background(Color.black.ignoresSafeArea())
        }
        .onChange(of: phase) { nouvelle in
            // L'écran reste allumé tant que l'app est au premier plan.
            UIApplication.shared.isIdleTimerDisabled = (nouvelle == .active)
        }
    }
}

struct PageView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let reglages = WKWebViewConfiguration()
        reglages.userContentController.addUserScript(WKUserScript(
            source: "window.__NATIF__ = true;",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true))

        let vue = WKWebView(frame: .zero, configuration: reglages)
        vue.isOpaque = false
        vue.backgroundColor = .black
        vue.scrollView.backgroundColor = .black
        vue.scrollView.isScrollEnabled = false
        vue.scrollView.bounces = false
        vue.scrollView.contentInsetAdjustmentBehavior = .never
        vue.allowsLinkPreview = false

        // Une adresse fixe permet de conserver les réglages et l'image d'une ouverture à l'autre.
        // Rien n'est chargé depuis Internet : la page est incluse dans l'app.
        if let fichier = Bundle.main.url(forResource: "index", withExtension: "html"),
           let page = try? String(contentsOf: fichier, encoding: .utf8) {
            vue.loadHTMLString(page, baseURL: URL(string: "https://horloge.invalid/"))
        }
        return vue
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
