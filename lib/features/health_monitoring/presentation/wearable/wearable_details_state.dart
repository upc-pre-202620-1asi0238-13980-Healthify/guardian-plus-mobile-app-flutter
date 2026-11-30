import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/wearable_device.dart';

class WearableDetailsState {
  const new({
    this.careRecipientName = '',
    this.wearable,
    this.isLoading = true,
    this.errorMessage,
    this.isUnlinking = false,
  });

  final String careRecipientName;
  final WearableDevice? wearable;
  final bool isLoading;
  final String? errorMessage;
  // The button shows progress and cannot be pressed twice while the platform unlinks the device
  final bool isUnlinking;

  // Nullable fields take a function, so copyWith can also set them back to null
  WearableDetailsState copyWith({
    ValueGetter<WearableDevice?>? wearable,
    bool? isLoading,
    ValueGetter<String?>? errorMessage,
    bool? isUnlinking,
  }) {
    return WearableDetailsState(
      careRecipientName: careRecipientName,
      wearable: wearable != null ? wearable() : this.wearable,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isUnlinking: isUnlinking ?? this.isUnlinking,
    );
  }
}
