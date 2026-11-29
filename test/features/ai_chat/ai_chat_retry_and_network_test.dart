import 'dart:async';
import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/contracts/habit_facade_contract.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/network_status_provider.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:habit_tracker/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:habit_tracker/features/ai_chat/domain/services/chat_context_optimizer.dart';
import 'package:habit_tracker/features/ai_chat/presentation/providers/ai_chat_providers.dart';
import 'package:habit_tracker/features/setting/presentation/providers/lang_providers.dart';

class _FakeLangNotifier extends LangNotifier {
  @override
  LangState build() => const LangState(
        languageCode: 'ar',
        effectiveLocale: Locale('ar'),
      );
}

class _FakeNetworkProbe implements NetworkReachabilityProbe {
  bool online = true;
  @override
  Future<bool> hasInternetConnection() async => online;
}

class _FakeHabitFacade implements IHabitFacade {
  Duration delay = Duration.zero;
  @override
  Future<HabitContextDto> getHabitContext() async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    return const HabitContextDto(habits: [], streak: 4, bestStreak: 10);
  }

  @override
  Future<void> addHabits(List<String> names, {List<Color>? colors}) async {}

  @override
  Future<bool> addSingleHabit(String name) async => true;

  @override
  Future<HabitSummaryDto?> findHabitByName(String name) async => null;

  @override
  Future<bool> toggleHabitByName(String name, {bool? isCompleted}) async =>
      true;

  @override
  Future<bool> editHabitByName(String oldName, String newName) async => true;

  @override
  Future<bool> deleteHabitByName(String name) async => true;

  @override
  Future<List<String>> getExistingHabitNames() async => [];

  @override
  Future<List<HabitSummaryDto>> getHabitsSummary() async => [];

  @override
  Future<Map<String, dynamic>> getHabitPerformanceAnalytics({
    int days = 30,
  }) async =>
      {};
}

class _FakeAiChatRepository implements AiChatRepository {
  List<ChatMessageEntity> storedHistory = [];
  bool throwOnInitSession = false;
  int initSessionCount = 0;
  int sendCallCount = 0;
  Stream<Either<Failure, String>> Function(String message)? onSendStream;

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory() async =>
      Right(List.from(storedHistory));

  @override
  Future<Either<Failure, void>> saveChatHistory(
    List<ChatMessageEntity> messages,
  ) async {
    storedHistory = List.from(messages);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> clearChatHistory() async {
    storedHistory = [];
    return const Right(null);
  }

  @override
  Future<Either<Failure, String?>> getSessionSummary() async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> updateSessionSummary(String summary) async =>
      const Right(null);

  @override
  Future<Either<Failure, List<UserMemoryFact>>> getUserMemories() async =>
      const Right([]);

  @override
  Future<Either<Failure, void>> saveUserMemory(
    String category,
    String fact,
  ) async =>
      const Right(null);

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> searchPastDiscussions(
    String query,
  ) async =>
      const Right([]);

  @override
  void initChatSession({
    required String systemInstruction,
    required List<ChatMessageEntity> history,
    ToolHandler? toolHandler,
  }) {
    initSessionCount++;
    if (throwOnInitSession) {
      throw StateError('Simulated session initialization error');
    }
  }

  @override
  Stream<Either<Failure, String>> sendMessageStream(String message) {
    sendCallCount++;
    if (onSendStream != null) {
      return onSendStream!(message);
    }
    return Stream.value(const Right('رد المدرب'));
  }
}

void main() {
  group('AiChatNotifier retry & network error resilience', () {
    late _FakeAiChatRepository fakeRepo;
    late _FakeHabitFacade fakeHabitFacade;
    late _FakeNetworkProbe fakeProbe;

    setUp(() {
      fakeRepo = _FakeAiChatRepository();
      fakeHabitFacade = _FakeHabitFacade();
      fakeProbe = _FakeNetworkProbe();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          aiChatRepositoryProvider.overrideWithValue(fakeRepo),
          habitFacadeProvider.overrideWithValue(fakeHabitFacade),
          langNotifierProvider.overrideWith(_FakeLangNotifier.new),
          networkReachabilityProbeProvider.overrideWithValue(fakeProbe),
        ],
      );
    }

    test('marks user message hasError=true on TimeoutFailure and recovers on retryMessage', () async {
      fakeRepo.storedHistory = [
        const ChatMessageEntity(text: 'ماذا تبقي', isUser: true),
        const ChatMessageEntity(text: 'أهلاً بك', isUser: false),
      ];
      fakeRepo.onSendStream = (_) => Stream.value(
            const Left(TimeoutFailure('Request timed out.')),
          );

      final container = createContainer();
      addTearDown(container.dispose);

      await container.read(aiChatNotifierProvider.future);
      final notifier = container.read(aiChatNotifierProvider.notifier);

      await notifier.sendMessage('حسنا');

      final afterFail = container.read(aiChatNotifierProvider).value!;
      expect(afterFail.isStreaming, isFalse);
      expect(afterFail.activeFailure, isA<TimeoutFailure>());
      expect(afterFail.messages.length, 3);
      expect(afterFail.messages.last.text, 'حسنا');
      expect(afterFail.messages.last.isUser, isTrue);
      expect(afterFail.messages.last.hasError, isTrue);

      // Now network recovers and user taps retry
      fakeRepo.onSendStream = (_) => Stream.value(const Right('تم الرد بنجاح'));
      final failedMsg = afterFail.messages.last;
      await notifier.retryMessage(failedMsg);

      final afterRetry = container.read(aiChatNotifierProvider).value!;
      expect(afterRetry.isStreaming, isFalse);
      expect(afterRetry.activeFailure, isNull);
      expect(afterRetry.messages.length, 4);
      expect(afterRetry.messages[2].hasError, isFalse);
      expect(afterRetry.messages[3].isUser, isFalse);
      expect(afterRetry.messages[3].text, 'تم الرد بنجاح');
    });

    test('retryMessage catches initChatSession errors gracefully without crashing', () async {
      fakeRepo.storedHistory = [
        const ChatMessageEntity(text: 'ماذا تبقي', isUser: true),
        const ChatMessageEntity(text: 'أهلاً بك', isUser: false),
        const ChatMessageEntity(text: 'حسنا', isUser: true, hasError: true),
      ];

      final container = createContainer();
      addTearDown(container.dispose);

      final initialState = await container.read(aiChatNotifierProvider.future);
      final notifier = container.read(aiChatNotifierProvider.notifier);

      fakeRepo.throwOnInitSession = true;
      await notifier.retryMessage(initialState.messages.last);

      final afterError = container.read(aiChatNotifierProvider).value!;
      expect(afterError.isStreaming, isFalse);
      expect(afterError.activeFailure, isNotNull);
      expect(afterError.messages.last.text, 'حسنا');
      expect(afterError.messages.last.hasError, isTrue);
    });

    test('concurrent retryMessage or sendMessage calls are ignored while in-flight', () async {
      fakeRepo.storedHistory = [
        const ChatMessageEntity(text: 'حسنا', isUser: true, hasError: true),
      ];
      fakeHabitFacade.delay = const Duration(milliseconds: 50);

      final container = createContainer();
      addTearDown(container.dispose);

      final initialState = await container.read(aiChatNotifierProvider.future);
      final notifier = container.read(aiChatNotifierProvider.notifier);

      final failedMsg = initialState.messages.first;
      await Future.wait([
        notifier.retryMessage(failedMsg),
        notifier.retryMessage(failedMsg),
        notifier.sendMessage('رسالة إضافية'),
      ]);

      expect(fakeRepo.sendCallCount, 1);
      final finalState = container.read(aiChatNotifierProvider).value!;
      expect(finalState.messages.length, 2);
      expect(finalState.messages[0].text, 'حسنا');
      expect(finalState.messages[1].text, 'رد المدرب');
    });
  });
}
