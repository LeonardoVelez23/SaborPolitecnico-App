import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/privacy_repository.dart';

/// Datos personales del cliente para ver y descargar.
class GetMyDataUseCase {
  const GetMyDataUseCase(this._repository);

  final PrivacyRepository _repository;

  Future<Result<MyData>> call() => _repository.getMyData();
}
