import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:my_app/services/certificate_upload_service.dart';
import 'package:my_app/services/certification_service.dart';
import 'package:my_app/services/profile_service.dart';
import 'package:my_app/services/team_service.dart';
import 'package:my_app/services/testimonial_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('login sends credentials as form data', () async {
    await http.runWithClient(
      () async {
        final response = await AuthService.login(
          email: 'a@example.com',
          password: 'secret',
        );
        expect(response.statusCode, 200);
      },
      () => MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'https://digiexmedia.com/api/login');
        expect(request.bodyFields, {
          'email': 'a@example.com',
          'password': 'secret',
        });
        return http.Response('{}', 200);
      }),
    );
  });

  test('profile update preserves token and form fields', () async {
    await http.runWithClient(
      () async {
        final response = await ProfileService.updateProfile(
          token: 'token',
          name: 'Name',
          password: 'pass',
          passwordConfirmation: 'pass',
        );
        expect(response.statusCode, 400);
      },
      () => MockClient((request) async {
        expect(
          request.url.toString(),
          'https://digiexmedia.com/api/candidate-profile-update',
        );
        expect(request.headers['Authorization'], 'Bearer token');
        expect(request.bodyFields, {
          'name': 'Name',
          'password': 'pass',
          'password_confirmation': 'pass',
        });
        return http.Response('error', 400);
      }),
    );
  });

  test('certification and team requests retain their endpoints', () async {
    final requests = <String>[];
    await http.runWithClient(
      () async {
        await CertificationService.getCertifications();
        await CertificationService.getDetails('course');
        await TeamService.getDetails('member');
      },
      () => MockClient((request) async {
        requests.add('${request.method} ${request.url}');
        return http.Response('{}', 200);
      }),
    );
    expect(requests, [
      'GET https://digiexmedia.com/api/certifications',
      'GET https://digiexmedia.com/api/certification/course',
      'GET https://digiexmedia.com/api/team/member',
    ]);
  });

  test('multipart services use their endpoints and fields', () async {
    final requests = <http.Request>[];
    await http.runWithClient(
      () async {
        await CertificateService.updateCertificate(
          token: 'token',
          feedback: 'Feedback',
        );
        await TestimonialService.submit(token: 'token', message: 'Message');
      },
      () => MockClient((request) async {
        requests.add(request);
        return http.Response('{"response_code":200}', 200);
      }),
    );
    expect(requests.map((request) => request.url.toString()), [
      'https://digiexmedia.com/api/candidate-certificate-update',
      'https://anshumishra.com/consultancyveritas/api/candidate-testimonials-update',
    ]);
    expect(
      requests.every(
        (request) => request.headers['Authorization'] == 'Bearer token',
      ),
      isTrue,
    );
    expect(requests[0].body, contains('name="feedback"'));
    expect(requests[0].body, contains('Feedback'));
    expect(requests[1].body, contains('name="testimonial_message"'));
    expect(requests[1].body, contains('Message'));
  });

  test('certificate upload sends document_new and parses success', () async {
    await http.runWithClient(
      () async {
        final response = await CertificateService.updateCertificate(
          token: 'test-token',
          feedback: ' feedback ',
          documentPath: [
            'test',
            'services',
            'api_services_test.dart',
          ].join(Platform.pathSeparator),
        );
        expect(response.statusCode, 200);
        expect(response.isSuccess, isTrue);
        expect(response.data['response_message'], 'Saved');
      },
      () => MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          'https://digiexmedia.com/api/candidate-certificate-update',
        );
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.body, contains('name="document_new"'));
        expect(request.body, contains('name="feedback"'));
        expect(request.body, contains('feedback'));
        return http.Response(
          '{"response_code":200,"response_message":"Saved"}',
          200,
        );
      }),
    );
  });

  test('certificate upload rejects HTTP and API errors', () async {
    for (final result in [
      (httpStatus: 200, apiStatus: 403),
      (httpStatus: 403, apiStatus: 200),
    ]) {
      await http.runWithClient(
        () async {
          final response = await CertificateService.updateCertificate(
            token: 'test-token',
            feedback: 'feedback',
          );
          expect(response.isSuccess, isFalse);
          expect(response.data['response_message'], 'Not allowed');
        },
        () => MockClient(
          (request) async => http.Response(
            '{"response_code":${result.apiStatus},"response_message":"Not allowed"}',
            result.httpStatus,
          ),
        ),
      );
    }
  });

  test(
    'certificate upload rejects missing authentication and invalid JSON',
    () async {
      SharedPreferences.setMockInitialValues({});
      await expectLater(
        CertificateService.updateCertificate(feedback: 'feedback'),
        throwsStateError,
      );
      await http.runWithClient(
        () => expectLater(
          CertificateService.updateCertificate(
            token: 'test-token',
            feedback: 'feedback',
          ),
          throwsFormatException,
        ),
        () => MockClient((request) async => http.Response('Invalid', 403)),
      );
    },
  );
}
