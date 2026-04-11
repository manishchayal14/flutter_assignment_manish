import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/user_dto.dart';

/// Remote data source for ReqRes users API.
class UserApiService {
  final Dio _dio;

  UserApiService(this._dio);

  /// Fetch a page of users. ReqRes uses `?page=N`.
  Future<List<UserDto>> fetchUsers({required int page}) async {
    if (!ApiConstants.hasReqResApiKey) {
      throw StateError(ApiConstants.missingReqResApiKeyMessage);
    }
    final response = await _dio.get(
      '/users',
      queryParameters: {'page': page, "per_page": 10},
    );
    final data = response.data['data'] as List;
    return data.map((json) => UserDto.fromJson(json)).toList();
  }

  /// Create a user on ReqRes (returns name, job and id).
  Future<Map<String, dynamic>> createUser({
    required String name,
    required String job,
  }) async {
    if (!ApiConstants.hasReqResApiKey) {
      throw StateError(ApiConstants.missingReqResApiKeyMessage);
    }
    final response = await _dio.post(
      '/users',
      data: {'name': name, 'job': job},
    );
    return response.data as Map<String, dynamic>;
  }
}
