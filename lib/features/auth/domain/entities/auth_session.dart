class AuthSession {
  const AuthSession({
    required this.userId,
    required this.phone,
    required this.accessToken,
  });

  final String userId;
  final String phone;
  final String accessToken;
}
