import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/admin/data/admin_api.dart';
import 'package:afri_smart/features/admin/data/admin_repository.dart';
import 'package:afri_smart/features/admin/presentation/admin_page.dart';
import 'package:afri_smart/features/admin/providers/admin_providers.dart';
import 'package:afri_smart/features/auth/data/dto.dart';

final _moussa = UserAccount(
  id: 'u1',
  fullName: 'Moussa Diop',
  email: 'moussa@example.sn',
  locale: 'fr',
  status: 'active',
  roles: const ['admin'],
  createdAt: DateTime.utc(2026, 1, 1),
);

final _awa = UserAccount(
  id: 'u2',
  fullName: 'Awa Ndiaye',
  email: 'awa@example.sn',
  locale: 'fr',
  status: 'active',
  roles: const ['user'],
  createdAt: DateTime.utc(2026, 2, 1),
);

class _FakeAdminRepository extends AdminRepository {
  List<String>? lastRoles;

  _FakeAdminRepository() : super(AdminApi(Dio()));

  @override
  Future<List<UserAccount>> listUsers({
    String? q,
    int limit = 50,
    int offset = 0,
  }) async {
    final users = [_moussa, _awa];
    final filtered = (q == null || q.isEmpty)
        ? users
        : users
            .where(
              (u) => u.fullName.toLowerCase().contains(q.toLowerCase()),
            )
            .toList();
    final end = (offset + limit).clamp(0, filtered.length);
    return filtered.sublist(
      offset.clamp(0, filtered.length),
      end,
    );
  }

  @override
  Future<UserAccount> setRoles({
    required String userId,
    required List<String> roles,
  }) async {
    lastRoles = roles;
    return userId == 'u1' ? _moussa : _awa;
  }
}

Widget _wrap(_FakeAdminRepository repository) {
  return ProviderScope(
    overrides: [
      adminRepositoryProvider.overrideWith((ref) => repository),
    ],
    child: MaterialApp(
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AdminPage(),
    ),
  );
}

void main() {
  testWidgets('administration : liste des utilisateurs et rôles visibles',
      (tester) async {
    await tester.pumpWidget(_wrap(_FakeAdminRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Moussa Diop'), findsOneWidget);
    expect(find.text('Awa Ndiaye'), findsOneWidget);
    expect(find.text('Contributeur'), findsNothing);
    expect(find.text('Administrateur'), findsOneWidget);
  });

  testWidgets('administration : seules les actions implémentées sont proposées',
      (tester) async {
    await tester.pumpWidget(_wrap(_FakeAdminRepository()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminPage)),
    )!;

    expect(find.text(l10n.adminTabUsers), findsOneWidget);
    expect(find.text(l10n.adminTabContents), findsNothing);
    expect(find.text(l10n.adminTabStats), findsNothing);
    expect(find.text(l10n.navSettings), findsNothing);
    expect(find.text(l10n.adminNewUser), findsNothing);
    expect(find.byIcon(Icons.construction_outlined), findsNothing);
  });

  testWidgets('administration : changement de rôle enregistré',
      (tester) async {
    final repository = _FakeAdminRepository();
    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Awa Ndiaye'));
    await tester.pumpAndSettle();
    expect(find.text('Rôles de Awa Ndiaye'), findsOneWidget);

    await tester.tap(find.text('Contributeur'));
    await tester.tap(find.text('Enregistrer les rôles'));
    await tester.pumpAndSettle();

    expect(repository.lastRoles, containsAll(['user', 'contributor']));
    expect(find.text('Rôles de Awa Ndiaye'), findsNothing);
  });

  testWidgets('administration : recherche filtre la liste', (tester) async {
    await tester.pumpWidget(_wrap(_FakeAdminRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Awa');
    await tester.pumpAndSettle();

    expect(find.text('Moussa Diop'), findsNothing);
    expect(find.text('Awa Ndiaye'), findsOneWidget);
  });
}
