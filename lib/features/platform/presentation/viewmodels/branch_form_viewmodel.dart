import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/platform_form_rules.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_branch_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/platform_form_viewmodel.dart';

enum BranchField { name, address, phone, latitude, longitude }

/// Agregar una sucursal a [restaurantId] (`POST /sucursales`).
class BranchFormViewModel
    extends PlatformFormViewModel<BranchField, PlatformBranch> {
  BranchFormViewModel(this._create, {required this.restaurantId});

  final CreateBranchUseCase _create;
  final int restaurantId;

  Future<bool> submit({
    required String name,
    required String address,
    required String phone,
    required String latitude,
    required String longitude,
  }) {
    final pair = PlatformFormRules.pair(latitude, longitude);
    final phoneText = phone.trim();
    return run(
      {
        BranchField.name: PlatformFormRules.branchName(name),
        BranchField.address: PlatformFormRules.address(address),
        BranchField.phone: PlatformFormRules.phone(phone),
        BranchField.latitude:
            PlatformFormRules.latitude(latitude) ??
            (latitude.trim().isEmpty ? pair : null),
        BranchField.longitude:
            PlatformFormRules.longitude(longitude) ??
            (longitude.trim().isEmpty ? pair : null),
      },
      () {
        final hasPoint = latitude.trim().isNotEmpty;
        return _create(
          BranchInput(
            restauranteId: restaurantId,
            nombre: name.trim(),
            direccion: address.trim(),
            telefono: phoneText.isEmpty ? null : phoneText,
            latitud: hasPoint
                ? PlatformFormRules.parseCoordinate(latitude)
                : null,
            longitud: hasPoint
                ? PlatformFormRules.parseCoordinate(longitude)
                : null,
          ),
        );
      },
    );
  }
}
