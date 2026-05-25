import AppKit
import Foundation

final class WhisperTranscriber {
    static let shared = WhisperTranscriber()

    private init() {}

    func transcribe(url: URL) {
        let defaults = UserDefaults.standard
        let apiKey = defaults.string(forKey: "apiKey") ?? ""
        let baseURL = defaults.string(forKey: "apiBaseURL") ?? "https://api.openai.com/v1"
        let model = defaults.string(forKey: "apiModel") ?? "whisper-1"

        guard !apiKey.isEmpty else {
            OverlayWindowController.shared.hide()
            cleanup(url: url)
            return
        }

        OverlayWindowController.shared.showTranscribing()

        let endpoint = baseURL.hasSuffix("/") ? "\(baseURL)audio/transcriptions" : "\(baseURL)/audio/transcriptions"
        guard let requestURL = URL(string: endpoint) else {
            OverlayWindowController.shared.hide()
            cleanup(url: url)
            return
        }

        var request = URLRequest(url: requestURL)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let boundary = "VoiceScribeAPI-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // model field
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(model)\r\n".data(using: .utf8)!)

        // response_format field
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"response_format\"\r\n\r\n".data(using: .utf8)!)
        body.append("text\r\n".data(using: .utf8)!)

        // file field
        if let audioData = try? Data(contentsOf: url) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.wav\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: audio/wav\r\n\r\n".data(using: .utf8)!)
            body.append(audioData)
            body.append("\r\n".data(using: .utf8)!)
        }

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            defer { self?.cleanup(url: url) }

            guard let data = data, error == nil,
                  let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                if let error = error {
                    print("Whisper API error: \(error)")
                } else if let data = data, let errorStr = String(data: data, encoding: .utf8) {
                    print("Whisper API response: \(errorStr)")
                }
                OverlayWindowController.shared.hide()
                return
            }

            let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !text.isEmpty else {
                OverlayWindowController.shared.hide()
                return
            }

            // inject() blocks with Thread.sleep — must run off main thread
            DispatchQueue.global(qos: .userInitiated).async {
                TextInjector.shared.inject(text: text)
                OverlayWindowController.shared.hide()
            }
        }.resume()
    }

    private func cleanup(url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}
