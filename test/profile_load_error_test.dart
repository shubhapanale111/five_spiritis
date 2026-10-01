import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/core/blocs/notification_badge_cubit.dart';
import 'package:five_spirits/core/utils/sdp.dart';
import 'package:five_spirits/data/models/user_profile_model.dart';
import 'package:five_spirits/data/repositories/user_repository.dart';
import 'package:five_spirits/features/profile/bloc/profile_bloc.dart';
import 'package:five_spirits/features/profile/presentation/profile_fragment.dart';
import 'package:five_spirits/features/profile/presentation/profile_view_screen.dart';

void main() {
  testWidgets('profile tab shows retry after load failure', (tester) async {
    final repository = _FailingUserRepository();
    final bloc = ProfileBloc(repository: repository)..add(LoadProfile());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          home: const ProfileFragment(),
          builder: (context, child) {
            SDP.init(context);
            return child!;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.loadCount, 2);
  });

  testWidgets('profile details shows retry after load failure', (tester) async {
    final repository = _FailingUserRepository();
    final bloc = ProfileBloc(repository: repository)..add(LoadProfile());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          home: const ProfileViewScreen(),
          builder: (context, child) {
            SDP.init(context);
            return child!;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.loadCount, 2);
  });

  test(
    'clearing profile session ignores an in-flight profile response',
    () async {
      final profileRequest = Completer<UserProfileModel>();
      final bloc = ProfileBloc(
        repository: _DeferredUserRepository(profileRequest.future),
      );
      addTearDown(bloc.close);

      bloc.add(LoadProfile());
      await bloc.stream.firstWhere((state) => state.loading);

      final cleared = bloc.stream.firstWhere(
        (state) => !state.loading && state.profile == null,
      );
      bloc.add(ClearProfileSession());
      await cleared;

      profileRequest.complete(
        const UserProfileModel(
          name: 'Previous User',
          employeeId: '123',
          role: 'Employee',
          location: 'Pune',
          joiningDate: '2026-01-01',
          dob: '',
          gender: '',
          bloodGroup: '',
          aadhaar: '',
          mobileNumber: '',
          emergencyContact: '',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.profile, isNull);
    },
  );

  testWidgets('My Account fits a small screen with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bloc = ProfileBloc(repository: _SuccessfulUserRepository())
      ..add(LoadProfile());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider(create: (_) => NotificationBadgeCubit()),
        ],
        child: MaterialApp(
          home: const ProfileFragment(),
          builder: (context, child) {
            SDP.init(context);
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FailingUserRepository implements UserRepository {
  int loadCount = 0;

  @override
  Future<UserProfileModel> getProfile() async {
    loadCount++;
    throw Exception('Network unavailable');
  }

  @override
  Future<UserProfileModel> updateProfile(Map<String, dynamic> data) async =>
      throw UnimplementedError();

  @override
  Future<Map<String, String>> uploadProfilePhoto(String filePath) async =>
      throw UnimplementedError();
}

class _DeferredUserRepository extends _FailingUserRepository {
  final Future<UserProfileModel> profile;

  _DeferredUserRepository(this.profile);

  @override
  Future<UserProfileModel> getProfile() => profile;
}

class _SuccessfulUserRepository extends _FailingUserRepository {
  @override
  Future<UserProfileModel> getProfile() async => const UserProfileModel(
    name: 'User with a longer profile name',
    employeeId: 'Employee-12345',
    role: 'Field Sales Representative',
    location: 'A longer location used to verify wrapping on a phone',
    joiningDate: '2026-01-01',
    dob: '',
    gender: '',
    bloodGroup: '',
    aadhaar: '',
    mobileNumber: '',
    emergencyContact: '',
  );
}
