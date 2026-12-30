abstract interface class SupabaseStorageService {
  Future<String> createSignedUrl(
    String bucket,
    String path,
    int expiresInSeconds,
  );
}
