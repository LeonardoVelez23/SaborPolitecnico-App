import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';

abstract interface class PrivacyRepository {
  Future<Result<MyData>> getMyData();

  /// Elimina la cuenta del cliente; [password] la confirma.
  Future<Result<void>> deleteAccount(String password);
}
