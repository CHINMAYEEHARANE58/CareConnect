import 'package:careconnect/src/data/care_repository.dart';
import 'package:careconnect/src/data/models.dart';
import 'package:careconnect/src/features/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('history filters completed, cancelled, and no-show visits', (
    tester,
  ) async {
    final now = DateTime.now();
    Appointment appointment(String id, String status, int day) => Appointment(
      id: id,
      clinicId: 'clinic',
      doctorId: 'doctor',
      patientId: 'patient',
      clinicName: 'Willow Clinic',
      clinicAddress: '12 Oak Road',
      clinicCity: 'Bengaluru',
      doctorName: 'Dr. $id',
      startsAt: now.subtract(Duration(days: day + 1)),
      endsAt: now.subtract(Duration(days: day)),
      status: status,
      cancellationCutoffMinutes: 120,
    );
    final visits = [
      appointment('Completed', 'completed', 4),
      appointment('Cancelled', 'cancelled', 3),
      appointment('NoShow', 'no_show', 2),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appointmentsProvider.overrideWith((ref) async => visits)],
        child: const MaterialApp(home: Scaffold(body: AppointmentsTab())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Completed'), findsOneWidget);
    expect(find.text('Dr. Cancelled'), findsOneWidget);
    expect(find.text('Dr. NoShow'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Dr. Cancelled'), findsOneWidget);
    expect(find.text('Dr. Completed'), findsNothing);
    expect(find.text('Dr. NoShow'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'no show'));
    await tester.pumpAndSettle();
    expect(find.text('Dr. NoShow'), findsOneWidget);
    expect(find.text('Dr. Cancelled'), findsNothing);
  });
}
