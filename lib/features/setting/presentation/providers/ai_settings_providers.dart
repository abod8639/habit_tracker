import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/services/gemini_service.dart';

import 'setting_di_providers.dart';

enum ApiKeyStatus {
  unknown,
  validating,
  valid,
  invalid,
}

class AiSettingsState {
  final String customApiKey;
  final bool isCustom;
  final bool obscureText;
  final bool isLoading;
  final bool isValidating;
  final ApiKeyStatus apiKeyStatus;
  final Failure? activeFailure;
  final String selectedModel;
  final bool isModelUpdating;

  const AiSettingsState({
    this.customApiKey = '',
    this.isCustom = false,
    this.obscureText = true,
    this.isLoading = false,
    this.isValidating = false,
    this.apiKeyStatus = ApiKeyStatus.unknown,
    this.activeFailure,
    this.selectedModel = GeminiService.defaultModelName,
    this.isModelUpdating = false,
  });

  bool get isKeyWorking => apiKeyStatus == ApiKeyStatus.valid;

  String get maskedKey {
    if (customApiKey.isEmpty) return '';
    if (customApiKey.length <= 10) return '••••••••';
    return '${customApiKey.substring(0, 6)}...${customApiKey.substring(customApiKey.length - 4)}';
  }

  AiSettingsState copyWith({
    String? customApiKey,
    bool? isCustom,
    bool? obscureText,
    bool? isLoading,
    bool? isValidating,
    ApiKeyStatus? apiKeyStatus,
    Failure? activeFailure,
    String? selectedModel,
    bool? isModelUpdating,
    bool clearFailure = false,
  }) {
    return AiSettingsState(
      customApiKey: customApiKey ?? this.customApiKey,
      isCustom: isCustom ?? this.isCustom,
      obscureText: obscureText ?? this.obscureText,
      isLoading: isLoading ?? this.isLoading,
      isValidating: isValidating ?? this.isValidating,
      apiKeyStatus: apiKeyStatus ?? this.apiKeyStatus,
      activeFailure: clearFailure
          ? null
          : (activeFailure ?? this.activeFailure),
      selectedModel: selectedModel ?? this.selectedModel,
      isModelUpdating: isModelUpdating ?? this.isModelUpdating,
    );
  }
}

class AiSettingsNotifier extends Notifier<AiSettingsState> {
  bool _isDisposed = false;

  @override
  AiSettingsState build() {
    _isDisposed = false;
    ref.onDispose(() {
      _isDisposed = true;
    });

    Future.microtask(() async {
      await loadApiKey();
      await loadSelectedModel();
    });
    return AiSettingsState(
      selectedModel: GeminiService.effectiveModelName,
    );
  }

  Future<void> loadSelectedModel() async {
    final getModelUseCase = ref.read(getCustomModelUseCaseProvider);
    final result = await getModelUseCase();
    if (_isDisposed) return;

    result.fold(
      (_) => null,
      (model) {
        if (!_isDisposed) {
          state = state.copyWith(selectedModel: model);
        }
      },
    );
  }

  Future<bool> saveModel(String? model) async {
    if (_isDisposed) return false;
    state = state.copyWith(isModelUpdating: true, clearFailure: true);

    final saveModelUseCase = ref.read(saveCustomModelUseCaseProvider);
    final effectiveModel = (model == null || model.trim().isEmpty)
        ? GeminiService.defaultModelName
        : model.trim();

    final result = await saveModelUseCase(model);
    if (_isDisposed) return false;

    return result.fold(
      (failure) {
        if (!_isDisposed) {
          state = state.copyWith(
            isModelUpdating: false,
            activeFailure: failure,
          );
        }
        return false;
      },
      (_) {
        if (!_isDisposed) {
          state = state.copyWith(
            selectedModel: effectiveModel,
            isModelUpdating: false,
            clearFailure: true,
          );
        }
        return true;
      },
    );
  }

  Future<bool> resetModelToDefault() async {
    return saveModel(null);
  }

  Future<void> loadApiKey() async {
    final getCustomKey = ref.read(getCustomApiKeyUseCaseProvider);
    final result = await getCustomKey();
    if (_isDisposed) return;

    result.fold(
      (_) => null,
      (key) {
        if (!_isDisposed) {
          state = state.copyWith(
            customApiKey: key ?? '',
            isCustom: key?.isNotEmpty ?? false,
            apiKeyStatus: (key?.isNotEmpty ?? false)
                ? ApiKeyStatus.valid
                : ApiKeyStatus.unknown,
          );
        }
      },
    );
  }

  Future<bool> saveApiKey(String key) async {
    final sanitizedKey = key.trim();
    if (_isDisposed) return false;

    state = state.copyWith(
      isLoading: true,
      isValidating: true,
      clearFailure: true,
    );

    try {
      final isValid = await GeminiService.validateApiKey(sanitizedKey).timeout(
        const Duration(seconds: 10),
        onTimeout: () => false,
      );

      if (_isDisposed) return false;

      if (!isValid) {
        state = state.copyWith(
          isLoading: false,
          isValidating: false,
          apiKeyStatus: ApiKeyStatus.invalid,
          activeFailure: const ServerFailure('Invalid Gemini API Key'),
        );
        return false;
      }

      final saveKey = ref.read(saveCustomApiKeyUseCaseProvider);
      final result = await saveKey(sanitizedKey);
      if (_isDisposed) return false;

      final savedSuccessfully = result.fold<bool>(
        (failure) {
          if (!_isDisposed) {
            state = state.copyWith(
              isLoading: false,
              isValidating: false,
              apiKeyStatus: ApiKeyStatus.invalid,
              activeFailure: failure,
            );
          }
          return false;
        },
        (_) {
          GeminiService.resetModelInstance();
          if (!_isDisposed) {
            state = state.copyWith(
              customApiKey: sanitizedKey,
              isCustom: true,
              isLoading: false,
              isValidating: false,
              apiKeyStatus: ApiKeyStatus.valid,
              clearFailure: true,
            );
          }
          return true;
        },
      );
      return savedSuccessfully;
    } catch (e, stack) {
      if (!_isDisposed) {
        final failure = NetworkErrorHandler.handle(e, stack);
        state = state.copyWith(
          isLoading: false,
          isValidating: false,
          apiKeyStatus: ApiKeyStatus.invalid,
          activeFailure: failure,
        );
      }
      return false;
    }
  }

  Future<void> clearApiKey() async {
    if (_isDisposed) return;
    state = state.copyWith(isLoading: true, clearFailure: true);

    final clearKey = ref.read(clearCustomApiKeyUseCaseProvider);
    await clearKey();
    GeminiService.resetModelInstance();

    if (!_isDisposed) {
      state = state.copyWith(
        customApiKey: '',
        isCustom: false,
        isLoading: false,
        apiKeyStatus: ApiKeyStatus.unknown,
        selectedModel: GeminiService.defaultModelName,
        clearFailure: true,
      );
    }
  }

  void toggleObscure() {
    state = state.copyWith(obscureText: !state.obscureText);
  }
}

final aiSettingsNotifierProvider =
    NotifierProvider<AiSettingsNotifier, AiSettingsState>(() {
      return AiSettingsNotifier();
    });
