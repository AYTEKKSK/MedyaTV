import SwiftUI
import WebKit

/// WKWebView tabanlı basit tarayıcı.
struct WebBrowserView: View {
    @Environment(\.dismiss) private var dismiss
    let url: URL

    @State private var webView: WKWebView = WKWebView()
    @State private var addressText: String = ""
    @State private var canGoBack = false
    @State private var canGoForward = false

    var body: some View {
        VStack(spacing: 0) {
            addressBar
            Divider().overlay(Color.white.opacity(0.15))
            WebViewRepresentable(webView: webView,
                                addressText: $addressText,
                                canGoBack: $canGoBack,
                                canGoForward: $canGoForward)
        }
        .background(Color.black)
        .ignoresSafeArea(edges: .bottom)
        .task {
            addressText = url.absoluteString
            webView.load(URLRequest(url: url))
        }
    }

    private var addressBar: some View {
        HStack(spacing: 10) {
            Button {
                if webView.canGoBack { webView.goBack() }
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundColor(canGoBack ? .green : .gray)
            }
            .disabled(!canGoBack)

            TextField("Adres", text: $addressText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(white: 0.12))
                .cornerRadius(10)
                .onSubmit { navigate(to: addressText) }

            Button {
                if webView.canGoForward { webView.goForward() }
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundColor(canGoForward ? .green : .gray)
            }
            .disabled(!canGoForward)

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(white: 0.06))
    }

    private func navigate(to text: String) {
        var candidate = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if candidate.isEmpty { return }
        if !candidate.contains("://") {
            candidate = "https://" + candidate
        }
        guard let target = URL(string: candidate) else { return }
        webView.load(URLRequest(url: target))
    }
}

/// WebView'ı SwiftUI içine gömer.
struct WebViewRepresentable: UIViewRepresentable {
    let webView: WKWebView
    @Binding var addressText: String
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let parent: WebViewRepresentable

        init(_ parent: WebViewRepresentable) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            Task { @MainActor in
                self.parent.addressText = webView.url?.absoluteString ?? ""
                self.parent.canGoBack = webView.canGoBack
                self.parent.canGoForward = webView.canGoForward
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Task { @MainActor in
                self.parent.addressText = webView.url?.absoluteString ?? ""
                self.parent.canGoBack = webView.canGoBack
                self.parent.canGoForward = webView.canGoForward
            }
        }
    }
}
