import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/progress.dart';

abstract interface class ProgressStore {
  Future<Progress> load();
  Future<void> save(Progress progress);
  Future<void> clear();
}

class DeviceProgressStore implements ProgressStore {
  const DeviceProgressStore();
  static const channel = MethodChannel('dev.monarchprotocol/progress');

  @override
  Future<Progress> load() async {
    final raw = await channel.invokeMethod<String>('load');
    return raw == null ? Progress() : Progress.decode(raw);
  }

  @override
  Future<void> save(Progress progress) async {
    await channel.invokeMethod<void>('save', progress.encode());
  }

  @override
  Future<void> clear() async {
    await channel.invokeMethod<void>('clear');
  }
}

final progressStoreProvider = Provider<ProgressStore>((ref) => const DeviceProgressStore());
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
