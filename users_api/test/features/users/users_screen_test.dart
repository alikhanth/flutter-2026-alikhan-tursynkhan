import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

class _FakeSharedPreferencesAsync extends Fake
    implements SharedPreferencesAsync {
  @override
  Future<void> setBool(String key, bool value) async {}

  @override
  Future<void> setString(String key, String value) async {}

  @override
  Future<void> remove(String key) async {}
}

void main() {
  testWidgets('shows the offline view and Retry', (WidgetTester tester) async {
    final model = UsersModel(
      FakeUserRepository(
        fail: true,
        delay: const Duration(milliseconds: 50),
      ),
    );
    unawaited(model.load());
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(
              _FakeSharedPreferencesAsync(),
              dark: false,
            ),
          ),
          ChangeNotifierProvider.value(value: model),
        ],
        child: const MaterialApp(
          home: UsersScreen(),
        ),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 50));
  });
}