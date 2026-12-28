import 'package:flutter_test/flutter_test.dart';
import 'package:studyboard/core/network/endpoint_policy.dart';

void main() {
  group('checkEndpoint', () {
    test('accepts HTTPS URLs with a host', () {
      expect(
        checkEndpoint(Uri.parse('https://sync.example/studyboard')),
        EndpointStatus.allowed,
      );
      expect(
        checkEndpoint(Uri.parse('https://api.openai.com/v1')),
        EndpointStatus.allowed,
      );
    });

    test('accepts plain HTTP only for loopback hosts', () {
      for (final raw in const [
        'http://localhost:8787/studyboard',
        'http://127.0.0.1:8787/studyboard',
        'http://127.0.0.1:11434/v1',
        'http://127.1.2.3/',
        'http://[::1]:8080/',
      ]) {
        expect(
          checkEndpoint(Uri.parse(raw)),
          EndpointStatus.allowed,
          reason: raw,
        );
      }
    });

    test('rejects plain HTTP for any non-loopback host', () {
      for (final raw in const [
        'http://sync.example/studyboard',
        'http://192.168.1.20:8787/studyboard',
        'http://10.0.0.5/',
        'http://127.example.com/',
        'http://localhost.example.com/',
      ]) {
        expect(
          checkEndpoint(Uri.parse(raw)),
          EndpointStatus.insecure,
          reason: raw,
        );
      }
    });

    test('rejects missing, malformed, or non-HTTP endpoints', () {
      expect(checkEndpoint(null), EndpointStatus.invalid);
      expect(
        checkEndpoint(Uri.parse('ftp://ai.example')),
        EndpointStatus.invalid,
      );
      expect(
        checkEndpoint(Uri.parse('/relative/path')),
        EndpointStatus.invalid,
      );
      expect(checkEndpoint(Uri.parse('https://')), EndpointStatus.invalid);
    });
  });
}
