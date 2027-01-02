import 'dart:math' as math;
import 'package:equatable/equatable.dart';

class AppUpdateAsset extends Equatable {
  final String name;
  final String downloadUrl;
  final int? sizeBytes;
  final String? sha256Checksum;
  final String? checksumFileUrl;
  final String? matchedAbi;

  const AppUpdateAsset({
    required this.name,
    required this.downloadUrl,
    this.sizeBytes,
    this.sha256Checksum,
    this.checksumFileUrl,
    this.matchedAbi,
  });

  @override
  List<Object?> get props => [
    name,
    downloadUrl,
    sizeBytes,
    sha256Checksum,
    checksumFileUrl,
    matchedAbi,
  ];
}

class AppUpdateInfo extends Equatable {
  final bool hasUpdate;
  final String currentVersion;
  final String latestVersion;
  final String releaseUrl;
  final String downloadUrl;
  final String? releaseName;
  final String? releaseNotes;
  final String? apkName;
  final int? apkSizeBytes;
  final String? sha256Checksum;
  final String? checksumFileUrl;
  final String? matchedAbi;
  final bool hasApkAsset;

  const AppUpdateInfo({
    required this.hasUpdate,
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseUrl,
    required this.downloadUrl,
    this.releaseName,
    this.releaseNotes,
    this.apkName,
    this.apkSizeBytes,
    this.sha256Checksum,
    this.checksumFileUrl,
    this.matchedAbi,
    this.hasApkAsset = false,
  });

  factory AppUpdateInfo.empty({String currentVersion = '1.0.0'}) {
    return AppUpdateInfo(
      hasUpdate: false,
      currentVersion: currentVersion,
      latestVersion: currentVersion,
      releaseUrl: '',
      downloadUrl: '',
      releaseName: null,
      releaseNotes: null,
      apkName: null,
      apkSizeBytes: null,
      sha256Checksum: null,
      checksumFileUrl: null,
      matchedAbi: null,
      hasApkAsset: false,
    );
  }

  AppUpdateInfo copyWith({
    bool? hasUpdate,
    String? currentVersion,
    String? latestVersion,
    String? releaseUrl,
    String? downloadUrl,
    String? releaseName,
    String? releaseNotes,
    String? apkName,
    int? apkSizeBytes,
    String? sha256Checksum,
    String? checksumFileUrl,
    String? matchedAbi,
    bool? hasApkAsset,
  }) {
    return AppUpdateInfo(
      hasUpdate: hasUpdate ?? this.hasUpdate,
      currentVersion: currentVersion ?? this.currentVersion,
      latestVersion: latestVersion ?? this.latestVersion,
      releaseUrl: releaseUrl ?? this.releaseUrl,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      releaseName: releaseName ?? this.releaseName,
      releaseNotes: releaseNotes ?? this.releaseNotes,
      apkName: apkName ?? this.apkName,
      apkSizeBytes: apkSizeBytes ?? this.apkSizeBytes,
      sha256Checksum: sha256Checksum ?? this.sha256Checksum,
      checksumFileUrl: checksumFileUrl ?? this.checksumFileUrl,
      matchedAbi: matchedAbi ?? this.matchedAbi,
      hasApkAsset: hasApkAsset ?? this.hasApkAsset,
    );
  }

  static final RegExp _strictSemverCore = RegExp(r'^\d+(\.\d+){0,2}$');
  static final RegExp _sha256Hex = RegExp(r'^[a-fA-F0-9]{64}$');

  /// Compares [remoteVersion] with [currentVersion] using strict SemVer core comparison.
  /// Strips an optional leading `v`/`V` and any `-prerelease` / `+build` suffix.
  /// Returns `false` if either version string is invalid (e.g. `""`, `"latest"`, `"abc"`).
  static bool isRemoteNewer(String currentVersion, String remoteVersion) {
    final curParts = _extractVersionNumbers(currentVersion);
    final remParts = _extractVersionNumbers(remoteVersion);

    if (curParts.isEmpty || remParts.isEmpty) {
      return false;
    }

    final maxLen = math.max(curParts.length, remParts.length);
    for (int i = 0; i < maxLen; i++) {
      final c = i < curParts.length ? curParts[i] : 0;
      final r = i < remParts.length ? remParts[i] : 0;
      if (r > c) return true;
      if (r < c) return false;
    }
    return false;
  }

  static List<int> _extractVersionNumbers(String version) {
    final sanitized = version.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final mainPart = sanitized.split(RegExp(r'[-+]')).first.trim();
    if (!_strictSemverCore.hasMatch(mainPart)) {
      return const [];
    }
    return mainPart.split('.').map(int.parse).toList(growable: false);
  }

  /// Selects the best APK asset for the device's [supportedAbis] order.
  /// Returns `null` when no valid HTTPS `.apk` asset exists in [assets].
  static AppUpdateAsset? selectBestApkAsset(
    List<dynamic> assets, {
    List<String> supportedAbis = const [],
    bool Function(Uri uri)? isAllowedUri,
  }) {
    final parsedAssets = <Map<String, dynamic>>[];
    final apkCandidates = <Map<String, dynamic>>[];

    for (final raw in assets) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      parsedAssets.add(map);

      final name = (map['name'] as String? ?? '').trim();
      final url = (map['browser_download_url'] as String? ?? '').trim();
      if (!name.toLowerCase().endsWith('.apk') || url.isEmpty) continue;

      final uri = Uri.tryParse(url);
      if (uri == null || uri.scheme.toLowerCase() != 'https') continue;
      if (isAllowedUri != null && !isAllowedUri(uri)) continue;

      apkCandidates.add(map);
    }

    if (apkCandidates.isEmpty) {
      return null;
    }

    Map<String, dynamic>? chosen;
    String? matchedAbi;

    // 1. Prefer exact ABI match following device priority order.
    for (final abi in supportedAbis) {
      final normalizedAbi = abi.trim().toLowerCase();
      if (normalizedAbi.isEmpty) continue;
      for (final candidate in apkCandidates) {
        final lowerName = (candidate['name'] as String? ?? '').toLowerCase();
        if (lowerName.contains(normalizedAbi)) {
          chosen = candidate;
          matchedAbi = abi;
          break;
        }
      }
      if (chosen != null) break;
    }

    // 2. Fallback to universal / app-release.apk.
    if (chosen == null) {
      for (final candidate in apkCandidates) {
        final lowerName = (candidate['name'] as String? ?? '').toLowerCase();
        if (lowerName.contains('universal') || lowerName == 'app-release.apk') {
          chosen = candidate;
          matchedAbi = 'universal';
          break;
        }
      }
    }

    // 3. Final fallback to the first valid APK asset.
    chosen ??= apkCandidates.first;
    final apkName = (chosen['name'] as String).trim();
    final downloadUrl = (chosen['browser_download_url'] as String).trim();
    final rawSize = chosen['size'];
    final sizeBytes = rawSize is num && rawSize > 0 ? rawSize.toInt() : null;

    // GitHub REST API exposes `digest: "sha256:<64-hex>"` on modern releases.
    String? inlineSha256;
    final rawDigest = chosen['digest'];
    if (rawDigest is String) {
      final trimmed = rawDigest.trim();
      if (trimmed.toLowerCase().startsWith('sha256:')) {
        final hex = trimmed.substring(7).trim();
        if (_sha256Hex.hasMatch(hex)) {
          inlineSha256 = hex.toLowerCase();
        }
      }
    }

    // Locate companion checksum file (`<apkName>.sha256` or `SHA256SUMS.txt`).
    String? checksumFileUrl;
    if (inlineSha256 == null) {
      final expectedExact = '${apkName.toLowerCase()}.sha256';
      String? sumsFallback;
      for (final asset in parsedAssets) {
        final name = (asset['name'] as String? ?? '').trim();
        final lower = name.toLowerCase();
        final url = (asset['browser_download_url'] as String? ?? '').trim();
        if (url.isEmpty) continue;
        final uri = Uri.tryParse(url);
        if (uri == null || uri.scheme.toLowerCase() != 'https') continue;
        if (isAllowedUri != null && !isAllowedUri(uri)) continue;

        if (lower == expectedExact) {
          checksumFileUrl = url;
          break;
        }
        if (lower == 'sha256sums.txt' || lower == 'sha256sums') {
          sumsFallback ??= url;
        }
      }
      checksumFileUrl ??= sumsFallback;
    }

    return AppUpdateAsset(
      name: apkName,
      downloadUrl: downloadUrl,
      sizeBytes: sizeBytes,
      sha256Checksum: inlineSha256,
      checksumFileUrl: checksumFileUrl,
      matchedAbi: matchedAbi,
    );
  }

  /// Extracts a compact cacheable representation to keep in-memory KeyValueStorage tiny.
  Map<String, dynamic> toCacheMap() {
    final notes = releaseNotes;
    final truncatedNotes = notes != null && notes.length > 4096
        ? notes.substring(0, 4096)
        : notes;
    return {
      'latestVersion': latestVersion,
      'releaseUrl': releaseUrl,
      'downloadUrl': downloadUrl,
      'releaseName': releaseName,
      'releaseNotes': truncatedNotes,
      'apkName': apkName,
      'apkSizeBytes': apkSizeBytes,
      'sha256Checksum': sha256Checksum,
      'checksumFileUrl': checksumFileUrl,
      'matchedAbi': matchedAbi,
      'hasApkAsset': hasApkAsset,
    };
  }

  factory AppUpdateInfo.fromCacheMap(
    Map<String, dynamic> map, {
    required String currentVersion,
  }) {
    final latestVersion = (map['latestVersion'] as String? ?? '').trim();
    return AppUpdateInfo(
      hasUpdate: isRemoteNewer(currentVersion, latestVersion),
      currentVersion: currentVersion,
      latestVersion: latestVersion,
      releaseUrl: map['releaseUrl'] as String? ?? '',
      downloadUrl: map['downloadUrl'] as String? ?? '',
      releaseName: map['releaseName'] as String?,
      releaseNotes: map['releaseNotes'] as String?,
      apkName: map['apkName'] as String?,
      apkSizeBytes: (map['apkSizeBytes'] as num?)?.toInt(),
      sha256Checksum: map['sha256Checksum'] as String?,
      checksumFileUrl: map['checksumFileUrl'] as String?,
      matchedAbi: map['matchedAbi'] as String?,
      hasApkAsset: map['hasApkAsset'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    hasUpdate,
    currentVersion,
    latestVersion,
    releaseUrl,
    downloadUrl,
    releaseName,
    releaseNotes,
    apkName,
    apkSizeBytes,
    sha256Checksum,
    checksumFileUrl,
    matchedAbi,
    hasApkAsset,
  ];
}
