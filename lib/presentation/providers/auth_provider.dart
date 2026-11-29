import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import 'app_providers.dart';

class AuthState {
  final UserEntity? user;
  final bool isLoading;
  final bool isInitialized;
  final String? errorMessage;
  final String? successMessage;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isInitialized = false,
    this.errorMessage,
    this.successMessage,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserEntity? user,
    bool? isLoading,
    bool? isInitialized,
    String? errorMessage,
    String? successMessage,
    bool clearUser = false,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(() => checkAuthStatus());
    return const AuthState();
  }

  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final storageService = ref.read(storageServiceProvider);
      final getCurrentUser = ref.read(getCurrentUserUseCaseProvider);

      final user = await getCurrentUser();
      if (user != null) {
        state = state.copyWith(
          user: user,
          isLoading: false,
          isInitialized: true,
        );
      } else {
        final cachedUserId = storageService.getUserId();
        final cachedEmail = storageService.getUserEmail();
        final cachedName = storageService.getUserName();

        if (cachedUserId != null && cachedEmail != null) {
          state = state.copyWith(
            user: UserEntity(
              id: cachedUserId,
              name: cachedName ?? 'Gig Worker',
              email: cachedEmail,
              createdAt: DateTime.now(),
            ),
            isLoading: false,
            isInitialized: true,
          );
        } else {
          state = state.copyWith(
            clearUser: true,
            isLoading: false,
            isInitialized: true,
          );
        }
      }
    } catch (e) {
      state = state.copyWith(
        clearUser: true,
        isLoading: false,
        isInitialized: true,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final loginUseCase = ref.read(loginUseCaseProvider);
      final user = await loginUseCase(email, password);
      state = state.copyWith(
        user: user,
        isLoading: false,
        successMessage: 'Welcome back, ${user.name}!',
      );
      return true;
    } on Failure catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final registerUseCase = ref.read(registerUseCaseProvider);
      final user = await registerUseCase(name, email, password);
      state = state.copyWith(
        user: user,
        isLoading: false,
        successMessage: 'Account created successfully! Welcome to TaskMate.',
      );
      return true;
    } on Failure catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to create account. Please try again.',
      );
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final resetUseCase = ref.read(resetPasswordUseCaseProvider);
      await resetUseCase(email);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Password reset link sent to $email.',
      );
      return true;
    } on Failure catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to send password reset email.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      final logoutUseCase = ref.read(logoutUseCaseProvider);
      await logoutUseCase();
      state = const AuthState(isInitialized: true);
    } catch (_) {
      state = const AuthState(isInitialized: true);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearSuccess() {
    state = state.copyWith(clearSuccess: true);
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authNotifierProvider).user;
});
