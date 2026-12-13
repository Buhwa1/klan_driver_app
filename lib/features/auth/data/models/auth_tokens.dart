class AuthTokens {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String refreshToken;
  final int refreshExpiresIn;

  const AuthTokens({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.refreshToken,
    required this.refreshExpiresIn,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final accessToken = json['access_token'] as String?;
    final refreshToken = json['refresh_token'] as String?;

    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException('Missing access token.');
    }

    if (refreshToken == null || refreshToken.isEmpty) {
      throw const FormatException('Missing refresh token.');
    }

    return AuthTokens(
      accessToken: accessToken,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 0,
      refreshToken: refreshToken,
      refreshExpiresIn: (json['refresh_expires_in'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'expires_in': expiresIn,
      'refresh_token': refreshToken,
      'refresh_expires_in': refreshExpiresIn,
    };
  }
}
