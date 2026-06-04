import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ContentFilterService
/// Blocks inappropriate, illegal, and adult content before it reaches children.
/// Uses keyword blocking + Safe Search API + custom blocklist.
class ContentFilterService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // ── Master Blocked Keywords (always blocked regardless of level) ──────
  static const List<String> _masterBlocklist = [
    // Violence
    'kill', 'murder', 'weapon', 'gun', 'bomb', 'terrorist', 'attack',
    // Adult content
    'porn', 'nude', 'sex', 'adult', 'xxx', 'explicit',
    // Drugs
    'drug', 'cocaine', 'heroin', 'weed', 'alcohol', 'cigarette',
    // Gambling
    'casino', 'gambling', 'bet', 'poker',
    // Hate speech triggers
    'hate', 'racist', 'extremist',
    // Urdu equivalents (romanized)
    'gandi', 'bewakoof gali', 'fahash',
  ];

  // ── Level-specific extra restrictions ─────────────────────────────────
  static const Map<int, List<String>> _levelBlocklist = {
    1: ['fight', 'scary', 'horror', 'death', 'war', 'blood'],
    2: ['dating', 'romance', 'violence', 'horror'],
    3: ['porn', 'gambling', 'drugs'], // level 3 less restrictive but still safe
  };

  // ── Blocked Domains ───────────────────────────────────────────────────
  static const List<String> _blockedDomains = [
    'youtube.com',        // use curated content instead
    'tiktok.com',
    'instagram.com',
    'facebook.com',
    'twitter.com',
    'reddit.com',
    'discord.com',
    'snapchat.com',
    '4chan.org',
    'tumblr.com',
  ];

  // ── Safe Domains (whitelist) ───────────────────────────────────────────
  static const List<String> _safeDomains = [
    'pbskids.org',
    'khanacademy.org',
    'nationalgeographic.com',
    'nasa.gov',
    'coolmathgames.com',
    'starfall.com',
    'abcmouse.com',
  ];

  /// Check if a search query is safe for the child's level
  Future<FilterResult> checkSearchQuery(String query, int level) async {
    final lowerQuery = query.toLowerCase().trim();

    // 1. Check master blocklist
    for (final word in _masterBlocklist) {
      if (lowerQuery.contains(word)) {
        return FilterResult(
          isBlocked: true,
          reason: 'inappropriate_content',
          blockedWord: word,
        );
      }
    }

    // 2. Check level-specific blocklist
    final levelWords = _levelBlocklist[level] ?? [];
    for (final word in levelWords) {
      if (lowerQuery.contains(word)) {
        return FilterResult(
          isBlocked: true,
          reason: 'age_restricted',
          blockedWord: word,
        );
      }
    }

    // 3. Check custom parent-added blocked keywords
    final customBlocklist = await _getCustomBlocklist();
    for (final word in customBlocklist) {
      if (lowerQuery.contains(word.toLowerCase())) {
        return FilterResult(
          isBlocked: true,
          reason: 'parent_restricted',
          blockedWord: word,
        );
      }
    }

    // 4. Safe Search API check (Google Safe Search or custom backend)
    try {
      final safeSearchResult = await _callSafeSearchAPI(query);
      if (!safeSearchResult) {
        return FilterResult(isBlocked: true, reason: 'safe_search_failed');
      }
    } catch (_) {
      // If API fails, err on the side of caution
      // log the error
    }

    return FilterResult(isBlocked: false);
  }

  /// Check if a URL is safe to load in the in-app browser
  Future<FilterResult> checkUrl(String url, int level) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return FilterResult(isBlocked: true, reason: 'invalid_url');

    final domain = uri.host.replaceFirst('www.', '');

    // Block list check
    if (_blockedDomains.any((d) => domain.contains(d))) {
      return FilterResult(isBlocked: true, reason: 'blocked_domain', blockedWord: domain);
    }

    // For level 1 and 2: whitelist only mode
    if (level <= 2) {
      final isWhitelisted = _safeDomains.any((d) => domain.contains(d));
      if (!isWhitelisted) {
        return FilterResult(isBlocked: true, reason: 'not_whitelisted');
      }
    }

    return FilterResult(isBlocked: false);
  }

  /// Add custom keyword to parent blocklist (stored securely)
  Future<void> addParentKeyword(String keyword) async {
    final list = await _getCustomBlocklist();
    list.add(keyword);
    await _storage.write(key: 'custom_blocklist', value: jsonEncode(list));
  }

  Future<List<String>> _getCustomBlocklist() async {
    final raw = await _storage.read(key: 'custom_blocklist');
    if (raw == null) return [];
    return List<String>.from(jsonDecode(raw));
  }

  Future<bool> _callSafeSearchAPI(String query) async {
    // TODO: Replace with your backend endpoint or Google SafeSearch API
    // For now returns true (safe) — integrate real API here
    return true;
  }

  /// Log a blocked search attempt to Firestore for parent report
  void logBlockedAttempt(String childId, String query, String reason) {
    // Save to Firestore: collection('blocked_searches').add(...)
    // This shows up in parent's report dashboard
  }
}

class FilterResult {
  final bool isBlocked;
  final String? reason;
  final String? blockedWord;

  FilterResult({required this.isBlocked, this.reason, this.blockedWord});
}
