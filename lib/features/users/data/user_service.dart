import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import 'user_list_response.dart';
import 'user_request.dart';
import 'user_stats.dart';

class UserService {
  final ApiClient _apiClient;

  UserService(this._apiClient);

  Future<Either<Failure, UserListResponse>> getUsers({
    int page = 1,
    int perPage = 10,
    String? search,
    String? role,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParameters['search'] = search;
      }

      if (role != null && role.isNotEmpty) {
        queryParameters['role'] = role;
      }

      final response = await _apiClient.get(
        '/users',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final userListResponse = UserListResponse.fromJson(response.data);
        return Right(userListResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get users',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  Future<Either<Failure, UserResponse>> getUserById(int id) async {
    try {
      final response = await _apiClient.get('/users/$id');

      if (response.statusCode == 200) {
        final userResponse = UserResponse.fromJson(response.data);
        return Right(userResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get user',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  Future<Either<Failure, UserResponse>> createUser(CreateUserRequest request) async {
    try {
      final response = await _apiClient.post(
        '/users',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final userResponse = UserResponse.fromJson(response.data);
        return Right(userResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to create user',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  Future<Either<Failure, UserResponse>> updateUser(
    int id,
    UpdateUserRequest request,
  ) async {
    try {
      final response = await _apiClient.put(
        '/users/$id',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final userResponse = UserResponse.fromJson(response.data);
        return Right(userResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to update user',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  Future<Either<Failure, bool>> deleteUser(int id) async {
    try {
      final response = await _apiClient.delete('/users/$id');

      if (response.statusCode == 200) {
        return const Right(true);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to delete user',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  Future<Either<Failure, UserResponse>> toggleUserStatus(int id) async {
    try {
      final response = await _apiClient.patch('/users/$id/toggle-status');

      if (response.statusCode == 200) {
        final userResponse = UserResponse.fromJson(response.data);
        return Right(userResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to toggle user status',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  Future<Either<Failure, UserStatsResponse>> getUserStats() async {
    try {
      final response = await _apiClient.get('/users/stats');

      if (response.statusCode == 200) {
        final statsResponse = UserStatsResponse.fromJson(response.data);
        return Right(statsResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get user stats',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  Future<Either<Failure, RolesResponse>> getRoles() async {
    try {
      final response = await _apiClient.get('/users/roles');

      if (response.statusCode == 200) {
        final rolesResponse = RolesResponse.fromJson(response.data);
        return Right(rolesResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get roles',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }
}