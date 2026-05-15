import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../models/case_input.dart';
import '../models/prediction_result.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl:        AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody:  true,
      responseBody: true,
      logPrint:     (o) => print('[API] $o'),
    ));
  }

  Future<PredictionResult> predict(CaseInput input) async {
    try {
      final response = await _dio.post(
        AppConstants.predictPath,
        data: input.toJson(),
      );
      return PredictionResult.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getHealth() async {
    try {
      final response = await _dio.get(AppConstants.healthPath);
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> trainModel({int nSamples = 5000}) async {
    try {
      final response = await _dio.post(
        AppConstants.trainPath,
        data: {'n_samples': nSamples},
      );
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception('Connection timed out. Check if the backend is running.');
    }
    if (e.type == DioExceptionType.connectionError) {
      return Exception('Cannot connect to server. Ensure backend is running on ${AppConstants.baseUrl}');
    }
    final msg = (e.response?.data as Map?)?['error'] ?? e.message;
    return Exception(msg);
  }
}
