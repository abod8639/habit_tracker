import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import '../../data/datasources/profile_local_datasource.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_leaderboard_usecase.dart';
import '../../domain/usecases/get_profile_bundle_usecase.dart';
import '../../domain/usecases/social_competition_usecases.dart';
import '../../domain/usecases/update_display_name_usecase.dart';
import '../../domain/usecases/update_profile_customization_usecase.dart';
import 'profile_notifier.dart';
import 'profile_state.dart';

export 'profile_notifier.dart';
export 'profile_state.dart';

final profileLocalDataSourceProvider = Provider<ProfileLocalDataSource>((ref) {
  final storage = ref.watch(keyValueStorageProvider);
  return ProfileLocalDataSourceImpl(storage: storage);
});

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((
  ref,
) {
  return ProfileRemoteDataSourceImpl();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final localDataSource = ref.watch(profileLocalDataSourceProvider);
  final remoteDataSource = ref.watch(profileRemoteDataSourceProvider);
  final habitRepository = ref.watch(habitRepositoryProvider);

  return ProfileRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
    habitRepository: habitRepository,
    currentUserProvider: () => ref.read(authNotifierProvider).value?.currentUser,
  );
});

final getProfileBundleUseCaseProvider = Provider<GetProfileBundleUseCase>((
  ref,
) {
  return GetProfileBundleUseCase(ref.watch(profileRepositoryProvider));
});

final getLeaderboardUseCaseProvider = Provider<GetLeaderboardUseCase>((ref) {
  return GetLeaderboardUseCase(ref.watch(profileRepositoryProvider));
});

final updateDisplayNameUseCaseProvider = Provider<UpdateDisplayNameUseCase>((
  ref,
) {
  return UpdateDisplayNameUseCase(ref.watch(profileRepositoryProvider));
});

final updateProfileCustomizationUseCaseProvider =
    Provider<UpdateProfileCustomizationUseCase>((ref) {
      return UpdateProfileCustomizationUseCase(
        ref.watch(profileRepositoryProvider),
      );
    });

final addRivalByCodeUseCaseProvider = Provider<AddRivalByCodeUseCase>((ref) {
  return AddRivalByCodeUseCase(ref.watch(profileRepositoryProvider));
});

final addRivalByUidUseCaseProvider = Provider<AddRivalByUidUseCase>((ref) {
  return AddRivalByUidUseCase(ref.watch(profileRepositoryProvider));
});

final removeRivalUseCaseProvider = Provider<RemoveRivalUseCase>((ref) {
  return RemoveRivalUseCase(ref.watch(profileRepositoryProvider));
});

final sendCheerUseCaseProvider = Provider<SendCheerUseCase>((ref) {
  return SendCheerUseCase(ref.watch(profileRepositoryProvider));
});

final createDuelUseCaseProvider = Provider<CreateDuelUseCase>((ref) {
  return CreateDuelUseCase(ref.watch(profileRepositoryProvider));
});

final respondToDuelUseCaseProvider = Provider<RespondToDuelUseCase>((ref) {
  return RespondToDuelUseCase(ref.watch(profileRepositoryProvider));
});

final sendFriendRequestUseCaseProvider =
    Provider<SendFriendRequestUseCase>((ref) {
  return SendFriendRequestUseCase(ref.watch(profileRepositoryProvider));
});

final respondToFriendRequestUseCaseProvider =
    Provider<RespondToFriendRequestUseCase>((ref) {
  return RespondToFriendRequestUseCase(ref.watch(profileRepositoryProvider));
});

final cancelFriendRequestUseCaseProvider =
    Provider<CancelFriendRequestUseCase>((ref) {
  return CancelFriendRequestUseCase(ref.watch(profileRepositoryProvider));
});

final profileNotifierProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileState>(
      ProfileNotifier.new,
    );
