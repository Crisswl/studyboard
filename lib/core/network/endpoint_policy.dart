/// Result of validating a user-configured network endpoint.
enum EndpointStatus {
  /// HTTPS, or plain HTTP to a loopback address (local servers only).
  allowed,

  /// Not a syntactically valid http(s) URL with a host.
  invalid,

  /// Plain HTTP to a non-loopback host: credentials and data would travel in
  /// clear text.
  insecure,
}

/// Validates a user-configured endpoint before sending credentials or private
/// data to it. Plain `http://` is only accepted for loopback hosts, so tokens,
/// API keys and timetable images never travel unencrypted over a network.
EndpointStatus checkEndpoint(Uri? uri) {
  if (uri == null ||
      !(uri.scheme == 'http' || uri.scheme == 'https') ||
      uri.host.isEmpty) {
    return EndpointStatus.invalid;
  }
  if (uri.scheme == 'https' || isLoopbackHost(uri.host)) {
    return EndpointStatus.allowed;
  }
  return EndpointStatus.insecure;
}

final _ipv4Loopback = RegExp(r'^127\.\d{1,3}\.\d{1,3}\.\d{1,3}$');

/// Whether [host] refers to the current device (`localhost`, `::1` or any
/// `127.0.0.0/8` address).
bool isLoopbackHost(String host) {
  final normalized = host.toLowerCase();
  if (normalized == 'localhost' ||
      normalized == '::1' ||
      normalized == '[::1]') {
    return true;
  }
  return _ipv4Loopback.hasMatch(normalized);
}
