import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/core/utils/sdp.dart';
import 'package:five_spirits/data/models/user_profile_model.dart';
import 'package:five_spirits/features/profile/widgets/profile_top_card.dart';

void main() {
  testWidgets('ProfileTopCard renders formatted date, shift timing and branch correctly', (tester) async {
    const profile = UserProfileModel(
      name: 'Rahul',
      employeeId: 'EMP218671',
      role: 'Staff',
      location: 'Baner',
      joiningDate: '2025-06-10',
      dob: '1995-01-01',
      gender: 'Male',
      bloodGroup: 'O+',
      aadhaar: '1234 5678 9012',
      mobileNumber: '9876543210',
      emergencyContact: '9876543210',
      assignedShiftName: 'Morning General Shift (09:00 AM - 06:00 PM)',
      assignedBranchName: 'Baner Premium Outlet',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              SDP.init(context);
              return const ProfileTopCard(profile: profile);
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rahul'), findsOneWidget);
    expect(find.text('EMP218671'), findsOneWidget);
    expect(find.text('Morning General Shift'), findsOneWidget);
    expect(find.text('09:00 AM - 06:00 PM'), findsOneWidget);
    expect(find.text('Baner Premium Outlet'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    expect(find.byIcon(Icons.access_time_rounded), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);
  });
}
