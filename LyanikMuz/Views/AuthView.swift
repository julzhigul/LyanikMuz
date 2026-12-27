import SwiftUI
import AuthenticationServices

struct AuthenticationView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    
    @State private var showLoginFields = false
    @State private var isSignUp = false
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var showError = false
    
    var body: some View {
        ZStack {
            // Фиолетовый фон
            Color.lmLilac
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Круг с котиком
                ZStack {
                    Circle()
                        .fill(Color.lmLemon.opacity(0.2))
                        .frame(width: 200, height: 200)
                    
                    Image(systemName: "cat.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.lmLemon)
                }
                .padding(.bottom, 20)
                
                if !showLoginFields {
                    // Кнопка "Войти" (до нажатия)
                    Button {
                        withAnimation(.spring()) {
                            showLoginFields = true
                        }
                    } label: {
                        Text("Войти")
                            .font(.headline)
                            .foregroundColor(.lmLilac)
                            .frame(width: 200, height: 50)
                            .background(Color.lmLemon)
                            .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                    }
                } else {
                    // Поля входа (после нажатия)
                    VStack(spacing: 20) {
                        // Имя (только при регистрации)
                        if isSignUp {
                            TextField("", text: $name, prompt: Text("Имя").foregroundColor(.lmLemon.opacity(0.5)))
                                .padding()
                                .background(Color.lmLemon.opacity(0.2))
                                .foregroundColor(.lmLemon)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .tint(.lmLemon)
                        }
                        
                        // Email
                        TextField("", text: $email, prompt: Text("Email").foregroundColor(.lmLemon.opacity(0.5)))
                            .padding()
                            .background(Color.lmLemon.opacity(0.2))
                            .foregroundColor(.lmLemon)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .tint(.lmLemon)
                        
                        // Пароль
                        SecureField("", text: $password, prompt: Text("Пароль").foregroundColor(.lmLemon.opacity(0.5)))
                            .padding()
                            .background(Color.lmLemon.opacity(0.2))
                            .foregroundColor(.lmLemon)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .tint(.lmLemon)
                        
                        // Кнопка входа/регистрации
                        Button {
                            handleEmailAuth()
                        } label: {
                            Group {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .lmLilac))
                                } else {
                                    Text(isSignUp ? "Создать аккаунт" : "Войти")
                                        .font(.headline)
                                }
                            }
                            .foregroundColor(.lmLilac)
                            .frame(width: 200, height: 50)
                            .background(Color.lmLemon)
                            .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                        }
                        .disabled(isLoading)
                        
                        // Переключение режима
                        Button {
                            withAnimation {
                                isSignUp.toggle()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(isSignUp ? "Уже есть аккаунт?" : "Нет аккаунта?")
                                    .foregroundColor(.lmLemon.opacity(0.7))
                                Text(isSignUp ? "Войти" : "Создать")
                                    .foregroundColor(.lmLemon)
                                    .fontWeight(.semibold)
                            }
                            .font(.subheadline)
                        }
                        
                        // Разделитель и Apple Sign In
                        VStack(spacing: 12) {
                            Text("Войти через")
                                .font(.footnote)
                                .foregroundColor(.lmLemon.opacity(0.7))
                            
                            SignInWithAppleButton(
                                onRequest: { request in
                                    request.requestedScopes = [.fullName, .email]
                                },
                                onCompletion: { result in
                                    handleAppleSignIn(result)
                                }
                            )
                            .signInWithAppleButtonStyle(.white)
                            .frame(height: 50)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .padding(.top, 12)
                    }
                    .padding(.horizontal, 40)
                    .transition(.scale.combined(with: .opacity))
                }
                
                Spacer()
            }
        }
        .alert("Ошибка", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(authManager.lastError ?? "Неизвестная ошибка")
        }
        .alert("Запомнить аккаунт?", isPresented: $authManager.showRememberAccountDialog) {
            Button("Да") {
                authManager.confirmRememberAccount(remember: true)
            }
            Button("Нет") {
                authManager.confirmRememberAccount(remember: false)
            }
        } message: {
            Text("Хотите сохранить данные для автоматического входа?")
        }
    }
    
    private func handleEmailAuth() {
        isLoading = true
        
        Task {
            let success: Bool
            if isSignUp {
                success = await authManager.signUp(name: name.isEmpty ? "Пользователь" : name, email: email, password: password)
            } else {
                success = await authManager.signIn(email: email, password: password)
            }
            
            isLoading = false
            
            if !success {
                showError = true
            }
        }
    }
    
    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            Task {
                let success = await authManager.signInWithApple(authorization: authorization)
                if !success {
                    showError = true
                }
            }
        case .failure:
            authManager.lastError = "Ошибка авторизации через Apple"
            showError = true
        }
    }
}
