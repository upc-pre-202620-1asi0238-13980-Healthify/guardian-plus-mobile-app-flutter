import 'package:guardian_plus_app/features/health_monitoring/domain/wearable_device_repository.dart';

/// Unlinks the care recipient's wearable, so the platform stops accepting its readings. The readings it already
/// sent stay in the history and the same serial number can be linked again.
class UnlinkWearableDeviceUseCase {
  final WearableDeviceRepository repository;

  const new({required this.repository});

  Future<void> execute(String wearableDeviceId) {
    return repository.unlinkWearableDevice(wearableDeviceId);
  }
}
