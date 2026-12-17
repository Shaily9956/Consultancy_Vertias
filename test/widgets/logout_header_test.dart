import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/widgets/header.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final status in [200, 401, 403]) {
    testWidgets('logout clears session after HTTP $status', (tester) async {
      SharedPreferences.setMockInitialValues({
        'access_token': 'test-token',
        'user_data': '{"name":"Test"}',
      });

      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MaterialApp(
              routes: {
                '/login': (_) => const Scaffold(body: Text('Login page')),
              },
              home: const Scaffold(appBar: Header()),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byType(PopupMenuButton<String>));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Logout'));
          await tester.pumpAndSettle();

          expect(find.text('Login page'), findsOneWidget);
          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getString('access_token'), isNull);
          expect(prefs.getString('user_data'), isNull);
          if (status == 403) {
            expect(
              find.textContaining('Server logout failed (403)'),
              findsOneWidget,
            );
          } else {
            expect(find.textContaining('Server logout failed'), findsNothing);
          }
        },
        () => MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.toString(), 'https://digiexmedia.com/api/logout');
          expect(request.headers['Authorization'], 'Bearer test-token');
          return http.Response('', status);
        }),
      );
    });
  }

  testWidgets('directory-only profile URL displays fallback icon', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_data': jsonEncode({
        'name': 'Test',
        'candidate_photo':
            'https://digiexmedia.com/public/uploads/profileimage',
      }),
    });
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(appBar: Header())),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed profile image displays fallback icon', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_data': jsonEncode({
        'name': 'Test',
        'candidate_photo':
            'https://digiexmedia.com/public/uploads/profileimage/photo.png',
      }),
    });
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(appBar: Header())),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
