import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/platform_form_rules.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/update_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/platform_form_viewmodel.dart';

enum RestaurantField { name, ruc, phone, email }

/// Crear o editar los datos de un restaurante. Con [editingId] edita
/// (`PUT`, sin tocar estado ni membresía); sin él crea (`POST`).
class RestaurantFormViewModel
    extends PlatformFormViewModel<RestaurantField, Restaurant> {
  RestaurantFormViewModel(this._create, this._update, {this.editingId});

  final CreateRestaurantUseCase _create;
  final UpdateRestaurantUseCase _update;
  final int? editingId;

  bool get isEditing => editingId != null;

  Future<bool> submit({
    required String name,
    required String ruc,
    required String phone,
    required String email,
  }) {
    final input = RestaurantInput(
      nombre: name.trim(),
      ruc: _blank(ruc),
      telefono: _blank(phone),
      correo: _blank(email)?.toLowerCase(),
    );
    final id = editingId;
    return run({
      RestaurantField.name: PlatformFormRules.restaurantName(name),
      RestaurantField.ruc: PlatformFormRules.ruc(ruc),
      RestaurantField.phone: PlatformFormRules.phone(phone),
      RestaurantField.email: PlatformFormRules.optionalEmail(email),
    }, () => id == null ? _create(input) : _update(id, input));
  }
}

String? _blank(String value) {
  final v = value.trim();
  return v.isEmpty ? null : v;
}
