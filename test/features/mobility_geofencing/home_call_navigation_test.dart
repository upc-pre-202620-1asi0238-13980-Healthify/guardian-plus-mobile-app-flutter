import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_reminders_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_repository.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_type.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/schedule_reminder_request.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/upcoming/upcoming_routines_view_model.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/get_live_vital_signs_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/get_vital_sign_history_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/get_wearable_devices_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/device_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/live_vital_signs.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_reading.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_repository.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/wearable_device.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/wearable_device_repository.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/home_page.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/live_vitals/live_vitals_view_model.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/application/communication_use_cases.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/domain/communication.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/call/call_page.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/call/call_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

import 'fakes.dart';

class _FakeVitalSignRepository implements VitalSignRepository {
  int liveFetches = 0;

  @override
  Future<LiveVitalSigns> getLiveVitalSigns(String careRecipientProfileId) async {
    liveFetches++;
    return LiveVitalSigns(
      careRecipientProfileId: careRecipientProfileId,
      retrievedAt: DateTime.now(),
      vitalSigns: const [],
    );
  }

  @override
  Future<List<VitalSignReading>> getVitalSignHistory(
    String careRecipientProfileId, {
    required DateTime from,
    required DateTime to,
  }) async {
    return const [];
  }
}

class _FakeWearableDeviceRepository implements WearableDeviceRepository {
  @override
  Future<List<WearableDevice>> getWearableDevices(String careRecipientProfileId) async => const [];

  @override
  Future<WearableDevice> linkWearableDevice({
    required String careRecipientProfileId,
    required String serialNumber,
    required DeviceType deviceType,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> unlinkWearableDevice(String wearableDeviceId) => throw UnimplementedError();
}

class _FakeReminderRepository implements ReminderRepository {
  @override
  Future<List<Reminder>> getReminders(
    String personUnderCareId, {
    DateTime? from,
    DateTime? to,
    ReminderType? type,
  }) async =>
      const [];

  @override
  Future<Reminder> cancelReminder(String reminderId) => throw UnimplementedError();

  @override
  Future<Reminder> confirmReminder(String reminderId) => throw UnimplementedError();

  @override
  Future<Reminder> markReminderAsMissed(String reminderId) => throw UnimplementedError();

  @override
  Future<Reminder> scheduleReminder(ScheduleReminderRequest request) => throw UnimplementedError();
}

void main() {
  setUp(() async {
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('HomePage onCallTap opens CallPage with CallType.voice and reloads on return', (tester) async {
    final careContextStore = fakeCareContextStore();
    final vitalRepo = _FakeVitalSignRepository();
    final wearableRepo = _FakeWearableDeviceRepository();
    final reminderRepo = _FakeReminderRepository();
    final commRepo = FakeCommunicationRepository()
      ..capabilities = testCapabilities(CommunicationCapability.videoAndAudio);

    final requestedTypes = <CallType>[];
    commRepo.onStartCall = (type) async {
      requestedTypes.add(type);
      return testSession(type: type);
    };

    getIt.registerFactoryParam<CallViewModel, CallType, void>(
      (type, _) => CallViewModel(
        getDeviceCapabilities: GetDeviceCapabilitiesUseCase(repository: commRepo),
        startCall: StartCallUseCase(repository: commRepo, unansweredTimeout: const Duration(milliseconds: 50)),
        endCall: EndCallUseCase(repository: commRepo),
        getCallLogs: GetCallLogsUseCase(repository: commRepo),
        sendHapticAlert: SendHapticAlertUseCase(repository: commRepo),
        careContextStore: careContextStore,
        now: () => DateTime.utc(2030, 1, 1, 15, 42),
        initialType: type,
      ),
    );

    final liveVitalsViewModel = LiveVitalsViewModel(
      getLiveVitalSigns: GetLiveVitalSignsUseCase(repository: vitalRepo),
      getWearableDevices: GetWearableDevicesUseCase(repository: wearableRepo),
      getVitalSignHistory: GetVitalSignHistoryUseCase(repository: vitalRepo),
      careContextStore: careContextStore,
    );
    final upcomingViewModel = UpcomingRoutinesViewModel(
      getReminders: GetRemindersUseCase(repository: reminderRepo),
      careContextStore: careContextStore,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomePage(
          viewModel: liveVitalsViewModel,
          upcomingViewModel: upcomingViewModel,
          onSeeVitalsTap: () {},
          onSeeScheduleTap: () {},
          onAlertsTap: () {},
          onLogout: () {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(vitalRepo.liveFetches, 1);

    await tester.tap(find.text('Llamar'));
    await tester.pumpAndSettle();

    expect(find.byType(CallPage), findsOneWidget);
    expect(requestedTypes, [CallType.voice]);
    expect(find.text('Llamada de voz en curso'), findsOneWidget);
    expect(find.text('Próximamente'), findsNothing);

    await tester.tap(find.byTooltip('Finalizar llamada'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(vitalRepo.liveFetches, 2);

    await tester.pumpWidget(const SizedBox());
  });
}
