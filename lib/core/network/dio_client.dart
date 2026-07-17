import 'package:dio/dio.dart';

class DioClient {

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: "",
      connectTimeout: Duration(seconds: 30),
      receiveTimeout: Duration(seconds: 30),
    ),
  );

}
