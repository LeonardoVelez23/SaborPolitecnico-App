import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/platform_form_rules.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_admin_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/platform_form_viewmodel.dart';

enum AdminField { identification, names, surnames, email, phone, password }

/// Crear el administrador de [restaurantId]: el cargo es fijo
/// (`admin_restaurante`) y nunca se ofrece `superadmin`.
class AdminFormViewModel
    extends PlatformFormViewModel<AdminField, RestaurantAdmin> {
  AdminFormViewModel(this._create, {required this.restaurantId});

  final CreateRestaurantAdminUseCase _create;
  final int restaurantId;

  Future<bool> submit({
    required String identification,
    required String names,
    required String surnames,
    required String email,
    required String phone,
    required String password,
  }) {
    final phoneText = phone.trim();
    return run(
      {
        AdminField.identification: PlatformFormRules.identification(
          identification,
        ),
        AdminField.names: PlatformFormRules.firstNames(names),
        AdminField.surnames: PlatformFormRules.surnames(surnames),
        AdminField.email: PlatformFormRules.requiredEmail(email),
        AdminField.phone: PlatformFormRules.phone(phone),
        AdminField.password: Validators.password(password),
      },
      () {
        return _create(
          RestaurantAdminInput(
            restauranteId: restaurantId,
            identificacion: identification.trim(),
            nombres: names.trim(),
            apellidos: surnames.trim(),
            correo: email.trim().toLowerCase(),
            telefono: phoneText.isEmpty ? null : phoneText,
            contrasenia: password,
          ),
        );
      },
    );
  }
}
