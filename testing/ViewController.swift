//
//  ViewController.swift
//  testing
//
//  Created by abdul on 11/02/26.
//

import UIKit
import EntrupySDK

// MARK: - ViewController

class ViewController: UIViewController {
    
    private let captureManager = CaptureManager()
    private var authenticateButton: UIButton!
    private var startCaptureButton: UIButton!
    private var clearButton: UIButton!
    private var authenticateActivityIndicator: UIActivityIndicatorView!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCaptureManager()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Create Authenticate Button
        authenticateButton = UIButton(type: .system)
        authenticateButton.setTitle("Authenticate", for: .normal)
        authenticateButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        authenticateButton.backgroundColor = .systemBlue
        authenticateButton.setTitleColor(.white, for: .normal)
        authenticateButton.layer.cornerRadius = 8
        authenticateButton.addTarget(self, action: #selector(authenticateTapped), for: .touchUpInside)
        
        // Create Activity Indicator for Authenticate Button
        authenticateActivityIndicator = UIActivityIndicatorView(style: .medium)
        authenticateActivityIndicator.color = .white
        authenticateActivityIndicator.hidesWhenStopped = true
        
        // Create Start Capture Button
        startCaptureButton = UIButton(type: .system)
        startCaptureButton.setTitle("Start Capture", for: .normal)
        startCaptureButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        startCaptureButton.backgroundColor = .systemGray
        startCaptureButton.setTitleColor(.white, for: .normal)
        startCaptureButton.layer.cornerRadius = 8
        startCaptureButton.addTarget(self, action: #selector(startCaptureTapped), for: .touchUpInside)
        startCaptureButton.isEnabled = false
        
        // Create Clear Button
        clearButton = UIButton(type: .system)
        clearButton.setTitle("Clear", for: .normal)
        clearButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        clearButton.backgroundColor = .systemBlue
        clearButton.setTitleColor(.white, for: .normal)
        clearButton.layer.cornerRadius = 8
        clearButton.addTarget(self, action: #selector(clearTapped), for: .touchUpInside)
        
        // Add buttons to view
        authenticateButton.translatesAutoresizingMaskIntoConstraints = false
        startCaptureButton.translatesAutoresizingMaskIntoConstraints = false
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        authenticateActivityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(authenticateButton)
        view.addSubview(startCaptureButton)
        view.addSubview(clearButton)
        authenticateButton.addSubview(authenticateActivityIndicator)
        
        // Layout constraints
        NSLayoutConstraint.activate([
            authenticateButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            authenticateButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
            authenticateButton.widthAnchor.constraint(equalToConstant: 200),
            authenticateButton.heightAnchor.constraint(equalToConstant: 50),
            
            authenticateActivityIndicator.centerXAnchor.constraint(equalTo: authenticateButton.centerXAnchor),
            authenticateActivityIndicator.centerYAnchor.constraint(equalTo: authenticateButton.centerYAnchor),
            
            startCaptureButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startCaptureButton.topAnchor.constraint(equalTo: authenticateButton.bottomAnchor, constant: 20),
            startCaptureButton.widthAnchor.constraint(equalToConstant: 200),
            startCaptureButton.heightAnchor.constraint(equalToConstant: 50),
            
            clearButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            clearButton.topAnchor.constraint(equalTo: startCaptureButton.bottomAnchor, constant: 20),
            clearButton.widthAnchor.constraint(equalToConstant: 200),
            clearButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupCaptureManager() {
        captureManager.onAuthenticationStart = { [weak self] in
            DispatchQueue.main.async {
                self?.authenticateButton.isEnabled = false
                self?.authenticateButton.backgroundColor = .systemGray
                self?.authenticateActivityIndicator.startAnimating()
                self?.authenticateButton.setTitle("", for: .normal)
            }
        }
        
        captureManager.onAuthenticationSuccess = { [weak self] in
            DispatchQueue.main.async {
                self?.authenticateButton.isEnabled = true
                self?.authenticateButton.backgroundColor = .systemBlue
                self?.authenticateActivityIndicator.stopAnimating()
                self?.authenticateButton.setTitle("Authenticate", for: .normal)
                
                self?.startCaptureButton.isEnabled = true
                self?.startCaptureButton.backgroundColor = .systemBlue
            }
        }
        
        captureManager.onAuthenticationFailure = { [weak self] in
            DispatchQueue.main.async {
                self?.authenticateButton.isEnabled = true
                self?.authenticateButton.backgroundColor = .systemBlue
                self?.authenticateActivityIndicator.stopAnimating()
                self?.authenticateButton.setTitle("Authenticate", for: .normal)
            }
        }
    }
    
    @objc private func authenticateTapped() {
        captureManager.authorize()
    }
    
    @objc private func startCaptureTapped() {
        captureManager.startCaptureWithTestMetadata(viewController: self)
    }
    
    @objc private func clearTapped() {
        captureManager.entrupyApp.cleanup()
        // Reset button states
        startCaptureButton.isEnabled = false
        startCaptureButton.backgroundColor = .systemGray
        print("✅ SDK cleared")
    }
}

