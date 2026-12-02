import 'package:dio/dio.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';

import 'stub_adapter.dart';

/// [ApiClient] que responde con [adapter] en vez de la red.
ApiClient apiClientWith(StubAdapter adapter) => ApiClient(
  Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
    ..httpClientAdapter = adapter,
);
