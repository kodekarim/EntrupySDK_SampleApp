//
//  CaptureManager.swift
//  testing
//
//  Created by abdul on 11/02/26.
//

import Foundation
import EntrupySDK

// MARK: - Capture Manager (handles EntrupyCaptureDelegate)

class CaptureManager: NSObject, EntrupyCaptureDelegate, EntrupyLoginDelegate {
    let entrupyApp = EntrupyApp.sharedInstance()

    // DEV environment
    private let PARTNER_SDK_URL = "https://sample-partner-sdk-server.entrupy.com"
    
    // Callbacks for authentication
    var onAuthenticationStart: (() -> Void)?
    var onAuthenticationSuccess: (() -> Void)?
    var onAuthenticationFailure: (() -> Void)?

    // MARK: - Authorization

    /// Kicks off the full login → generate signature → sign → authorize flow.
    func authorize() {
        DispatchQueue.main.async { [weak self] in
            self?.onAuthenticationStart?()
        }
        //TODO: add your user name and password
        //ex - performCustomLogin(username: "username", password: "password")
        performCustomLogin(username: "", password: "")
    }

    private func performCustomLogin(username: String, password: String) {
        if username == "" || password == "" {
            print("❌ Update User Name and Password")
            DispatchQueue.main.async {
                self.onAuthenticationFailure?()
            }
            return
        }
        entrupyApp.loginDelegate = self

        let jsonObject = ["username": username, "password": password]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: jsonObject, options: []) else { return }

        let url = URL(string: "\(PARTNER_SDK_URL)/login")!
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = jsonData
        request.timeoutInterval = 30

        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            guard let self = self, let data = data else {
                print("❌ Login request failed: \(error?.localizedDescription ?? "no data")")
                DispatchQueue.main.async {
                    self?.onAuthenticationFailure?()
                }
                return
            }

            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let loginToken = json["token"] as? String {
                let signature = self.entrupyApp.generateSDKAuthorizationRequest()
                self.signSDKAuthorizationRequest(signature: signature, loginToken: loginToken)
            } else {
                print("❌ Could not parse login response")
                DispatchQueue.main.async {
                    self.onAuthenticationFailure?()
                }
            }
        }.resume()
    }

    private func signSDKAuthorizationRequest(signature: String, loginToken: String) {
        let jsonObject = ["sdk_authorization_request": signature]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: jsonObject, options: []) else { return }

        let url = URL(string: "\(PARTNER_SDK_URL)/authorize-entrupy-sdk-user")!
        var request = URLRequest(url: url)
        request.setValue("Token \(loginToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = jsonData

        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            guard let self = self, let data = data else {
                print("❌ Sign request failed: \(error?.localizedDescription ?? "no data")")
                DispatchQueue.main.async {
                    self?.onAuthenticationFailure?()
                }
                return
            }

            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let signedRequest = json["signed_authorization_request"] as? String {
                self.entrupyApp.loginUser(withSignedRequest: signedRequest)
            } else {
                print("❌ Could not parse sign response")
                DispatchQueue.main.async {
                    self.onAuthenticationFailure?()
                }
            }
        }.resume()
    }

    // MARK: - EntrupyLoginDelegate

    func didLoginUserSuccessfully(_ expirationTime: TimeInterval) {
        print("✅ Login success, expires in: \(expirationTime)")
        DispatchQueue.main.async { [weak self] in
            self?.onAuthenticationSuccess?()
        }
    }

    func didLoginUserFailWithError(_ errorCode: EntrupyErrorCode, description: String, localizedDescription: String) {
        print("❌ Login failed (\(errorCode)): \(localizedDescription)")
        DispatchQueue.main.async { [weak self] in
            self?.onAuthenticationFailure?()
        }
    }

    // MARK: - Capture

    /// Quick-start capture with hardcoded metadata – for testing only.
    func startCaptureWithTestMetadata(viewController: UIViewController) {
        guard entrupyApp.isAuthorizationValid() else {
            print("⚠️ Authorization Required – please login before starting capture")
            return
        }

        let metaData: [String: Any] = [
            "product_category": "sneakers",
            "brand": "Nike",
            "style_name": "Air Jordan 1 Retro High OG",
            "upc": "00195244532483",
            "us_size": "9.5",
            "customer_item_id": UUID().uuidString
        ]

        entrupyApp.captureDelegate = self
        entrupyApp.startCapture(forItem: metaData, viewController: viewController)
    }

    // MARK: - EntrupyCaptureDelegate

    func didCaptureCompleteSuccessfully(_ result: [AnyHashable: Any], forItem item: [AnyHashable: Any]) {
        print("✅ Capture finished: \(result)")
    }

    func didUserCancelCapture(forItem item: [AnyHashable: Any]) {
        print("ℹ️ Capture cancelled for item: \(item)")
    }

    func didCaptureFailWithError(_ errorCode: EntrupyErrorCode, description: String, localizedDescription: String, forItem item: [AnyHashable: Any]) {
        print("❌ Capture failed (\(errorCode)): \(localizedDescription)")
    }

    func didCaptureTimeout(forItem item: [AnyHashable: Any]) {
        print("⏱️ Capture timed out for item: \(item)")
    }
}
