import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class CacheConfig {
  static final Logger _logger = Logger();

  static Future<CacheStore> initializeStore() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final cachePath = '${cacheDir.path}/api_cache';
      final cacheStore = HiveCacheStore(
        cachePath,
        hiveBoxName: 'api_cache',
      );
      _logger.i('Cache store initialized at: $cachePath');
      return cacheStore;
    } catch (e) {
      _logger.e('Error initializing cache store: $e');
      rethrow;
    }
  }

  static CacheOptions createOptions({
    required Duration maxAge,
    bool forceRefresh = false,
    bool allowStale = true,
  }) {
    return CacheOptions(
      store: null,
      policy: forceRefresh ? CachePolicy.refresh : CachePolicy.request,
      hitCacheOnErrorExcept: [401, 403],
      maxStale: allowStale ? const Duration(days: 7) : Duration.zero,
      priority: CachePriority.normal,
      cipher: null,
      keyBuilder: CacheOptions.defaultCacheKeyBuilder,
      allowPostMethod: false,
    );
  }

  static DioCacheInterceptor createInterceptor(CacheStore store) {
    return DioCacheInterceptor(
      options: CacheOptions(
        store: store,
        policy: CachePolicy.request,
        hitCacheOnErrorExcept: [401, 403],
        maxStale: const Duration(days: 7),
        priority: CachePriority.normal,
      ),
    );
  }

  static Future<void> clearCache(CacheStore store) async {
    try {
      await store.clean();
      _logger.i('Cache cleared successfully');
    } catch (e) {
      _logger.e('Error clearing cache: $e');
    }
  }

  static Future<int> getCacheSize(CacheStore store) async {
    try {
      return 0;
    } catch (e) {
      _logger.e('Error getting cache size: $e');
      return 0;
    }
  }
}

class CachePolicies {
  static const Duration faqCache = Duration(minutes: 5);
  
  static const Duration scholarCache = Duration(minutes: 10);
  
  static const Duration userCache = Duration(minutes: 1);
  
  static const Duration noCache = Duration(seconds: 0);
}


