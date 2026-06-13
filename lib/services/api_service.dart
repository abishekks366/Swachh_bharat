// Placeholder for a future generic REST API service.
// Currently all IoT data is fetched directly via ThingSpeakService (uses Dio),
// and all database operations go through FirestoreService.
//
// This file would be the right place to add:
//   - A centralised Dio instance with base URL and auth interceptors
//   - Generic GET / POST / PUT / DELETE helpers
//   - Request retry and timeout configuration
//
// Example future structure:
//   class ApiService {
//     final Dio _dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
//     Future<dynamic> get(String path) async { ... }
//     Future<dynamic> post(String path, Map body) async { ... }
//   }
