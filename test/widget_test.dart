import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klan_driver_app/app/app.dart';
import 'package:klan_driver_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:klan_driver_app/features/auth/presentation/providers/auth_provider.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {}

  @override
  Future<void> logout() async {}

  @override
  Future<bool> hasStoredSession() async => false;
}

void main() {
  testWidgets('Klan Driver login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(),
          ),
        ],
        child: const KlanDriverApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Klan Driver'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
