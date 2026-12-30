class ApiConfig {
  const ApiConfig({required this.baseUrl});

  final Uri baseUrl;

  factory ApiConfig.fromEnvironment() {
    const configuredUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:4010',
    );

    final uri = Uri.parse(configuredUrl);

    if (!uri.hasAuthority ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme)) {
      throw ArgumentError.value(
        configuredUrl,
        'API_BASE_URL',
        'Must be a valid HTTP or HTTPS URL',
      );
    }

    if (uri.hasQuery || uri.hasFragment) {
      throw ArgumentError.value(
        configuredUrl,
        'API_BASE_URL',
        'Must not contain a query string or fragment.',
      );
    }

    final normalizedPath = uri.path.replaceFirst(RegExp(r'/+$'), '');

    return ApiConfig(baseUrl: uri.replace(path: normalizedPath));
  }
}
