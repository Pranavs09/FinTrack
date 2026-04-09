//
//  LoginView.swift
//  FinTrack
//
//  Created by Pranav Sharma on 2025-12-10.
//

import SwiftUI

struct LoginView: View {
    @State private var viewModel = LoginViewModel()
    @Binding var isLoggedIn: Bool
    @AppStorage("isLoggedIn") private var appStorageLoggedIn = false
    
    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()
            RadialGradient(
                colors: [AppTheme.accent.opacity(0.12), Color.clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.accent.opacity(0.15))
                            .frame(width: 112, height: 112)
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 52))
                            .foregroundStyle(AppTheme.accent)
                    }
                    .padding(.top, 48)
                    
                    Text(viewModel.isLoginMode ? "Welcome back" : "Create account")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                    
                    // Form
                    VStack(spacing: 20) {
                        // Full Name (only for registration)
                        if !viewModel.isLoginMode {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Full name")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppTheme.textSecondary)
                                
                                TextField("Enter your full name", text: $viewModel.fullName)
                                    .padding(12)
                                    .background(AppTheme.glassFill)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(AppTheme.cardBorder, lineWidth: 1)
                                    )
                                    .autocapitalization(.words)
                            }
                        }
                        
                        // Email
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.textSecondary)
                            
                            TextField("Enter your email", text: $viewModel.email)
                                .padding(12)
                                .background(AppTheme.glassFill)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                                )
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                        }
                        
                        // Password
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppTheme.textSecondary)
                            
                            SecureField("Enter your password", text: $viewModel.password)
                                .padding(12)
                                .background(AppTheme.glassFill)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                                )
                        }
                        
                        // Confirm Password (only for registration)
                        if !viewModel.isLoginMode {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm password")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(AppTheme.textSecondary)
                                
                                SecureField("Confirm your password", text: $viewModel.confirmPassword)
                                    .padding(12)
                                    .background(AppTheme.glassFill)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(AppTheme.cardBorder, lineWidth: 1)
                                    )
                            }
                        }
                        
                        // Error Message
                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.horizontal)
                        }
                        
                        // Submit Button
                        Button {
                            viewModel.isLoading = true
                            viewModel.errorMessage = nil
                            
                            let success = viewModel.isLoginMode ? viewModel.login() : viewModel.register()
                            
                            if success {
                                isLoggedIn = true
                                appStorageLoggedIn = true
                            } else {
                                viewModel.isLoading = false
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                }
                                
                                Text(viewModel.isLoginMode ? "Log in" : "Sign up")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.accent)
                            .foregroundStyle(AppTheme.textPrimary)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .disabled(viewModel.isLoading)
                        
                        // Toggle between Login and Sign Up
                        Button {
                            viewModel.errorMessage = nil
                            viewModel.isLoginMode.toggle()
                        } label: {
                            HStack {
                                Text(viewModel.isLoginMode ? "Don't have an account? " : "Already have an account? ")
                                    .foregroundStyle(AppTheme.textSecondary)
                                Text(viewModel.isLoginMode ? "Sign up" : "Log in")
                                    .foregroundStyle(AppTheme.accent)
                                    .fontWeight(.semibold)
                            }
                            .font(.subheadline)
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 20)
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            // Pre-fill email if available
            if let savedEmail = LoginViewModel.getSavedEmail() {
                viewModel.email = savedEmail
            }
        }
    }
}

#Preview {
    LoginView(isLoggedIn: .constant(false))
}

