//
//  LoginViewModel.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import Foundation
import Security

/// View model for managing user login and authentication
@Observable
final class LoginViewModel {
    var email: String = ""
    var password: String = ""
    var confirmPassword: String = ""
    var fullName: String = ""
    var isLoginMode = true
    var errorMessage: String?
    var isLoading = false
    
    /// Check if user is logged in
    static func isLoggedIn() -> Bool {
        UserDefaults.standard.bool(forKey: "isLoggedIn")
    }
    
    /// Get saved email
    static func getSavedEmail() -> String? {
        UserDefaults.standard.string(forKey: "userEmail")
    }
    
    /// Save credentials securely
    func saveCredentials(email: String, password: String) {
        // Save email in UserDefaults
        UserDefaults.standard.set(email, forKey: "userEmail")
        UserDefaults.standard.set(true, forKey: "isLoggedIn")
        
        // Save password securely in Keychain
        savePasswordToKeychain(email: email, password: password)
    }
    
    /// Save password to Keychain
    private func savePasswordToKeychain(email: String, password: String) {
        let passwordData = password.data(using: .utf8)!
        
        // Delete existing item if it exists
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email
        ]
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email,
            kSecValueData as String: passwordData
        ]
        SecItemAdd(addQuery as CFDictionary, nil)
    }
    
    /// Retrieve password from Keychain
    private func getPasswordFromKeychain(email: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let password = String(data: data, encoding: .utf8) {
            return password
        }
        
        return nil
    }
    
    /// Login user
    func login() -> Bool {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter email and password"
            return false
        }
        
        guard let savedPassword = getPasswordFromKeychain(email: email) else {
            errorMessage = "Invalid email or password"
            return false
        }
        
        guard savedPassword == password else {
            errorMessage = "Invalid email or password"
            return false
        }
        
        // Login successful
        UserDefaults.standard.set(email, forKey: "userEmail")
        UserDefaults.standard.set(true, forKey: "isLoggedIn")
        errorMessage = nil
        return true
    }
    
    /// Register new user
    func register() -> Bool {
        guard !email.isEmpty, !password.isEmpty, !fullName.isEmpty else {
            errorMessage = "Please fill in all fields"
            return false
        }
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            return false
        }
        
        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters"
            return false
        }
        
        guard isValidEmail(email) else {
            errorMessage = "Please enter a valid email address"
            return false
        }
        
        // Check if user already exists
        if getPasswordFromKeychain(email: email) != nil {
            errorMessage = "An account with this email already exists"
            return false
        }
        
        // Save credentials
        saveCredentials(email: email, password: password)
        UserDefaults.standard.set(fullName, forKey: "userFullName")
        errorMessage = nil
        return true
    }
    
    /// Validate email format
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    /// Logout user
    static func logout() {
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
        UserDefaults.standard.removeObject(forKey: "userEmail")
        UserDefaults.standard.removeObject(forKey: "userFullName")
    }
    
    /// Get user's full name
    static func getUserFullName() -> String? {
        UserDefaults.standard.string(forKey: "userFullName")
    }
}

