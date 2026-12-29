import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/create_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/update_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_state.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/presentation/views/address_form_view.dart';
import 'package:sabor_politecnico/features/addresses/presentation/views/addresses_view.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/complete_social_registration_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/link_social_account_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/social_sign_in_section.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/recover_password_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/register_view.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_delivery.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/branches_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/locations_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_title.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/reorder.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_state.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_viewmodel.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/views/deliveries_view.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_state.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_viewmodel.dart';
import 'package:sabor_politecnico/features/legal/presentation/views/legal_view.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/views/menu_view.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/data/models/payment_record_model.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/rate_order_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/orders_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payment_result_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payments_view.dart';
import 'package:sabor_politecnico/features/profile/data/models/my_data_model.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/edit_profile_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/privacy_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/profile_view.dart';
import 'package:sabor_politecnico/features/menu/presentation/widgets/product_grid_card.dart';
import 'package:sabor_politecnico/shared/widgets/favorite_button.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/store_new_order_sound_preferences.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/new_order_sound_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_products_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_profile_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/restaurant_suspended_banner.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_queue_views.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/table_detail_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/tables_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/take_order_view.dart';

import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_state.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_state.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurant_detail_view.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_branch_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_admin_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/update_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/admin_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/branch_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/admin_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/branch_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurant_form_view.dart';

import 'package:sabor_politecnico/features/platform/presentation/views/restaurants_view.dart';

import '../helpers/fake_session_controller.dart';
import '../helpers/fake_token_storage.dart';
import '../helpers/fake_tile_provider.dart';
import '../helpers/location_fakes.dart';
import '../helpers/platform_fixtures.dart';
import '../helpers/menu_fixtures.dart';

/// Comprueba que las pantallas se adaptan a teléfonos pequeños y grandes,
/// horizontal, tabletas y letra grande (accesibilidad): ningún desborde
/// ("RenderFlex overflowed") ni error de layout.

class _Menu extends MockCubit<MenuState> implements MenuViewModel {
  _Menu(MenuState state) {
    whenListen(this, const Stream<MenuState>.empty(), initialState: state);
  }
}

class _Branches extends MockCubit<BranchState> implements BranchViewModel {
  _Branches(BranchState state) {
    whenListen(this, const Stream<BranchState>.empty(), initialState: state);
  }
}

class _Locations extends MockCubit<LocationsState>
    implements LocationsViewModel {
  _Locations(LocationsState state) {
    whenListen(this, const Stream<LocationsState>.empty(), initialState: state);
  }
}

class _RatingRepository extends Mock implements OrdersRepository {}

class _Cart extends MockCubit<CartState> implements CartViewModel {
  _Cart(CartState state) {
    whenListen(this, const Stream<CartState>.empty(), initialState: state);
  }
}

class _DeliveryQuote extends MockCubit<DeliveryQuoteState>
    implements DeliveryQuoteViewModel {
  _DeliveryQuote(DeliveryQuoteState state) {
    whenListen(
      this,
      const Stream<DeliveryQuoteState>.empty(),
      initialState: state,
    );
  }

  @override
  void sync({
    required int? sucursalId,
    required int? addressId,
    required double subtotal,
  }) {}
}

class _Addresses extends MockCubit<AddressesState>
    implements AddressesViewModel {
  _Addresses(AddressesState state) {
    whenListen(this, const Stream<AddressesState>.empty(), initialState: state);
  }
}

class _MockAddressesRepo extends Mock implements AddressesRepository {}

class _Orders extends MockCubit<OrdersState> implements OrdersViewModel {
  _Orders(OrdersState state) {
    whenListen(this, const Stream<OrdersState>.empty(), initialState: state);
  }
}

class _Payments extends MockCubit<PaymentsState> implements PaymentsViewModel {
  _Payments(PaymentsState state) {
    whenListen(this, const Stream<PaymentsState>.empty(), initialState: state);
  }
}

class _Profile extends MockCubit<ProfileState> implements ProfileViewModel {
  _Profile(ProfileState state) {
    whenListen(this, const Stream<ProfileState>.empty(), initialState: state);
  }
}

class _Privacy extends MockCubit<PrivacyState> implements PrivacyViewModel {
  _Privacy(PrivacyState state) {
    whenListen(this, const Stream<PrivacyState>.empty(), initialState: state);
  }
}

class _Legal extends MockCubit<LegalState> implements LegalViewModel {
  _Legal(LegalState state) {
    whenListen(this, const Stream<LegalState>.empty(), initialState: state);
    when(() => type).thenReturn(LegalDocumentType.privacidad);
  }
}

class _Login extends MockCubit<LoginState> implements LoginViewModel {
  _Login(LoginState state) {
    whenListen(this, const Stream<LoginState>.empty(), initialState: state);
  }
}

class _Social extends MockCubit<SocialLoginState>
    implements SocialLoginViewModel {
  _Social(SocialLoginState state) {
    whenListen(
      this,
      const Stream<SocialLoginState>.empty(),
      initialState: state,
    );
  }
}

Widget _social({bool dividerBelow = false}) =>
    BlocProvider<SocialLoginViewModel>.value(
      value: _Social(
        const SocialLoginState(providers: [SocialProvider.google]),
      ),
      child: SocialSignInSection(dividerBelow: dividerBelow),
    );

class _CompleteSocial extends MockCubit<CompleteSocialRegistrationState>
    implements CompleteSocialRegistrationViewModel {
  _CompleteSocial(CompleteSocialRegistrationState state) {
    whenListen(
      this,
      const Stream<CompleteSocialRegistrationState>.empty(),
      initialState: state,
    );
  }
}

class _LinkSocial extends MockCubit<LinkSocialAccountState>
    implements LinkSocialAccountViewModel {
  _LinkSocial(LinkSocialAccountState state) {
    whenListen(
      this,
      const Stream<LinkSocialAccountState>.empty(),
      initialState: state,
    );
  }
}

class _Register extends MockCubit<RegisterState> implements RegisterViewModel {
  _Register(RegisterState state) {
    whenListen(this, const Stream<RegisterState>.empty(), initialState: state);
  }
}

class _Recover extends MockCubit<RecoverPasswordState>
    implements RecoverPasswordViewModel {
  _Recover(RecoverPasswordState state) {
    whenListen(
      this,
      const Stream<RecoverPasswordState>.empty(),
      initialState: state,
    );
  }
}

/// Tamaños lógicos (dp) que cubren los dispositivos habituales.
const _sizes = {
  'teléfono pequeño 320×568': Size(320, 568),
  'teléfono 360×800': Size(360, 800),
  'teléfono horizontal 800×360': Size(800, 360),
  'tableta 800×1280': Size(800, 1280),
  'tableta horizontal 1280×800': Size(1280, 800),
};

/// 1.0 = normal; 2.0 = la letra más grande de Android.
const _textScales = [1.0, 2.0];

const _largo =
    'Pollo a la Plancha con Champiñones y Arroz Integral de la Casa Politécnica';

final _menuState = MenuState(
  status: MenuStatus.ready,
  categories: const [
    almuerzos,
    bebidas,
    Category(id: 3, nombre: 'Postres y dulces tradicionales'),
    Category(id: 4, nombre: 'Platos Fuertes'),
  ],
  products: [
    product(id: 1, nombre: _largo, precio: 14.9),
    product(id: 2, nombre: 'Jugo', categoriaId: 2, precio: 1.25),
    product(id: 3, nombre: 'Seco de chivo', stock: 0),
    product(id: 4, nombre: 'Flan', disponible: false),
  ],
);

const _notaLarga =
    'Sin cebolla ni picante, bien cocido y todo separado por favor, '
    'es para una persona alérgica al maní';

const _cartState = CartState(
  cart: Cart([
    CartItem(
      product: CartProduct(id: 1, nombre: _largo, precio: 14.9, stock: 50),
      cantidad: 50,
      nota: _notaLarga,
    ),
    CartItem(
      product: CartProduct(id: 2, nombre: 'Jugo', precio: 1, stock: 3),
      cantidad: 2,
    ),
  ]),
);

Map<String, dynamic> _pedidoJson(
  int id,
  String estado, {
  bool pagado = false,
}) => {
  'id': id,
  'fecha': '2026-11-13',
  'hora': '12:05:00',
  'modalidad': 'en línea',
  'estado': estado,
  'valor_total': 1234.5,
  'sucursal': _sucursalJson,
  'hora_retiro': '2026-11-13T18:30:00.000Z',
  'codigo_retiro': '4821',
  if (estado == 'en preparación') 'listo_estimado_en': '2026-11-13T18:45:00Z',
  'detalles': [
    {
      'id': 1,
      'cantidad': 50,
      'precio_unitario': 14.9,
      'subtotal': 745,
      'nota': _notaLarga,
      'producto': {'id': 1, 'nombre': _largo, 'imagen_codigo': 'bandeja_paisa'},
    },
    {
      'id': 2,
      'cantidad': 1,
      'precio_unitario': 1,
      'subtotal': 1,
      'producto': {'id': 2, 'nombre': 'Jugo', 'imagen_codigo': null},
    },
  ],
  'pago': pagado
      ? {
          'id': 5,
          'fecha': '2026-11-13T17:05:00.000Z',
          'valor': 1234.5,
          'metodo_pago': 'tarjeta',
          'numero_referencia': 'Payphone 123456789012345',
          'estado': 'aprobado',
        }
      : null,
};

/// Nombres largos: deben bajar de línea sin desbordar.
const _sucursalJson = {
  'id': 1,
  'nombre': 'Sucursal Campus Politécnico Bloque Norte',
  'restaurante': {
    'id': 1,
    'nombre': 'Restaurante Sabor Politécnico de Calceta',
  },
};

const _branches = [
  Branch(
    id: 1,
    nombre: 'Sucursal Campus Politécnico Bloque Norte',
    direccion:
        'Av. 10 de Agosto y calle Granda Centeno, junto al bloque de laboratorios',
    restauranteId: 1,
    restauranteNombre: 'Restaurante Sabor Politécnico de Calceta',
    abierta: true,
    telefono: '0999999999',
    latitud: -0.8462,
    longitud: -80.1652,
    envio: BranchDelivery(radioKm: 5, costo: 1.5, minimo: 6, minutosExtra: 20),
  ),
  Branch(
    id: 2,
    nombre: 'Centro',
    direccion: 'Calle Bolívar',
    restauranteId: 2,
    restauranteNombre: 'Cafetería',
    abierta: false,
  ),
];

const _ratedBranches = [
  Branch(
    id: 1,
    nombre: 'Sucursal Campus Politécnico Bloque Norte',
    direccion: 'Av. 10 de Agosto y calle Granda Centeno',
    restauranteId: 1,
    restauranteNombre: 'Restaurante Sabor Politécnico de Calceta',
    abierta: true,
    latitud: -0.8462,
    longitud: -80.1652,
    cuisineTags: ['mariscos', 'comida_tipica', 'parrilla', 'bebidas'],
    ratingAverage: 4.6,
    ratingCount: 1234,
  ),
  Branch(
    id: 2,
    nombre: 'Centro',
    direccion: 'Calle Bolívar',
    restauranteId: 2,
    restauranteNombre: 'Cafetería',
    abierta: false,
    cuisineTags: ['cafeteria'],
    ratingAverage: 3.0,
    ratingCount: 1,
  ),
];

final _ordersState = OrdersState(
  status: OrdersStatus.ready,
  orders: [
    OrderModel.fromJson(_pedidoJson(42, 'en preparación')),
    OrderModel.fromJson(_pedidoJson(41, 'entregado', pagado: true)),
    OrderModel.fromJson(_pedidoJson(40, 'cancelado')),
  ],
);

final _paymentsState = PaymentsState(
  status: PaymentsStatus.ready,
  payments: [
    for (final (id, estado) in [
      (1, 'aprobado'),
      (2, 'reembolsado'),
      (3, 'pendiente'),
    ])
      PaymentRecordModel.fromJson({
        'id': id,
        'fecha': '2026-11-13T17:05:00.000Z',
        'valor': 1234.5,
        'metodo_pago': 'tarjeta',
        'numero_referencia': 'Payphone 123456789012345',
        'estado': estado,
        'pedido': {
          'id': 40 + id,
          'fecha': '2026-11-13',
          'hora': '12:05:00',
          'estado': 'entregado',
          'valor_total': 1234.5,
          'sucursal': _sucursalJson,
        },
      }),
  ],
);

const _profile = UserProfile(
  identificacion: '1312345678',
  nombres: 'María de los Ángeles Guadalupe',
  apellidos: 'Zambrano Vélez de la Cruz',
  correo: 'maria.de.los.angeles.zambrano.velez@espam.edu.ec',
  telefono: '0987654321',
);

final _privacyState = PrivacyState(
  status: PrivacyStatus.ready,
  data: MyDataModel.fromJson({
    'generado_en': '2026-11-13T15:00:00.000Z',
    'cliente': {
      'identificacion': '1312345678',
      'nombres': _profile.nombres,
      'apellidos': _profile.apellidos,
      'correo_electronico': _profile.correo,
      'telefono': '0987654321',
      'tipo_cliente': 'Personal Administrativo',
    },
    'aceptacion_legal': {
      'version': '2026-11-16.4',
      'aceptado_en': '2026-11-13T14:00:00.000Z',
    },
    'pedidos': [],
  }),
);

final _legalState = LegalState(
  status: LegalStatus.ready,
  document: LegalDocument(
    type: LegalDocumentType.privacidad,
    titulo: 'Política de tratamiento de datos personales de Sabor Politécnico',
    version: '2026-11-16.4',
    secciones: [
      LegalSection(
        titulo: '1. Responsable del tratamiento de los datos personales',
        parrafos: ['Texto de prueba. ' * 30],
      ),
    ],
  ),
);

class _Deliveries extends MockCubit<DeliveriesState>
    implements DeliveriesViewModel {
  _Deliveries(DeliveriesState state) {
    whenListen(
      this,
      const Stream<DeliveriesState>.empty(),
      initialState: state,
    );
  }
}

class _StaffOrders extends MockCubit<StaffOrdersState>
    implements StaffOrdersViewModel {
  _StaffOrders(StaffOrdersState state, this.actor) {
    whenListen(
      this,
      const Stream<StaffOrdersState>.empty(),
      initialState: state,
    );
  }

  @override
  final StaffActor actor;
}

class _StaffProducts extends MockCubit<StaffProductsState>
    implements StaffProductsViewModel {
  _StaffProducts(StaffProductsState state) {
    whenListen(
      this,
      const Stream<StaffProductsState>.empty(),
      initialState: state,
    );
  }
}

class _BranchPause extends MockCubit<BranchPauseState>
    implements BranchPauseViewModel {
  _BranchPause(BranchPauseState state) {
    whenListen(
      this,
      const Stream<BranchPauseState>.empty(),
      initialState: state,
    );
  }
}

class _Tables extends MockCubit<TablesState> implements TablesViewModel {
  _Tables(TablesState state) {
    whenListen(this, const Stream<TablesState>.empty(), initialState: state);
  }
}

class _TakeOrder extends MockCubit<TakeOrderState>
    implements TakeOrderViewModel {
  _TakeOrder(TakeOrderState state) {
    whenListen(this, const Stream<TakeOrderState>.empty(), initialState: state);
  }
}

class _Restaurants extends MockCubit<RestaurantsState>
    implements RestaurantsViewModel {
  _Restaurants(RestaurantsState state) {
    whenListen(
      this,
      const Stream<RestaurantsState>.empty(),
      initialState: state,
    );
  }
}

class _RestaurantDetail extends MockCubit<RestaurantDetailState>
    implements RestaurantDetailViewModel {
  _RestaurantDetail(RestaurantDetailState state) {
    whenListen(
      this,
      const Stream<RestaurantDetailState>.empty(),
      initialState: state,
    );
  }
}

final _platformRestaurants = [
  Restaurant(
    id: 1,
    nombre: 'Restaurante de la Plaza Mayor del Centro Histórico',
    suspendido: true,
    motivo: 'Pago mensual pendiente; contacta a la plataforma para reactivar.',
    membership: MembershipStatus.vencida,
    venceEn: DateTime(2026, 11, 28),
    diasRestantes: -5,
    sucursalesTotal: 12,
  ),
  Restaurant(
    id: 2,
    nombre: 'Sabor Politécnico',
    suspendido: false,
    membership: MembershipStatus.porVencer,
    venceEn: DateTime(2026, 12, 6),
    diasRestantes: 3,
    sucursalesTotal: 1,
  ),
  const Restaurant(
    id: 3,
    nombre: 'Café',
    suspendido: false,
    membership: MembershipStatus.sinFecha,
  ),
];

final _staffNow = DateTime(2026, 11, 24, 13);

StaffOrder _staffOrder(int id, StaffOrderStatus estado, {TableRef? mesa}) =>
    StaffOrder(
      id: id,
      createdAt: _staffNow.subtract(Duration(minutes: 7 * id)),
      estado: estado,
      enLinea: mesa == null,
      total: 1234.5,
      mesa: mesa,
      clienteNombre: mesa == null
          ? 'María de los Ángeles Guadalupe Zambrano Vélez de la Cruz'
          : null,
      horaRetiro: mesa == null
          ? _staffNow.add(const Duration(minutes: 40))
          : null,
      lines: const [
        StaffOrderLine(
          nombre: 'Canastitas de Verde con Camarón',
          cantidad: 12,
          nota: _notaLarga,
        ),
        StaffOrderLine(nombre: 'Limonada de Coco Frappé', cantidad: 3),
      ],
    );

const _mesa = TableRef(id: 4, nombre: 'Mesa de la terraza 14');

final _staffOrdersState = StaffOrdersState(
  status: StaffOrdersStatus.ready,
  paymentsKnown: true,
  updatedAt: _staffNow,
  orders: [
    _staffOrder(1, StaffOrderStatus.solicitado, mesa: _mesa),
    _staffOrder(2, StaffOrderStatus.confirmado),
    _staffOrder(3, StaffOrderStatus.enPreparacion, mesa: _mesa),
    _staffOrder(9, StaffOrderStatus.listo, mesa: _mesa),
    StaffOrder(
      id: 10,
      createdAt: _staffNow.subtract(const Duration(minutes: 15)),
      estado: StaffOrderStatus.listo,
      enLinea: false,
      modalidad: StaffOrderModality.domicilio,
      total: 18.75,
      clienteNombre: 'María de los Ángeles Guadalupe Zambrano Vélez',
      lines: const [
        StaffOrderLine(
          nombre: 'Canastitas de Verde con Camarón',
          cantidad: 2,
          nota: _notaLarga,
        ),
      ],
    ),
    StaffOrder(
      id: 11,
      createdAt: _staffNow.subtract(const Duration(minutes: 25)),
      estado: StaffOrderStatus.enCamino,
      enLinea: false,
      modalidad: StaffOrderModality.domicilio,
      repartidorId: 8,
      repartidorNombre: 'Carlos Alejandro Mendoza Zambrano',
      codigoBloqueado: true,
      payment: const StaffPayment(
        id: 77,
        orderId: 11,
        estado: StaffPaymentStatus.aprobado,
        metodo: StaffPaymentMethod.tarjeta,
      ),
      total: 24.5,
      clienteNombre: 'María de los Ángeles Guadalupe Zambrano Vélez',
      lines: const [
        StaffOrderLine(nombre: 'Encebollado Mixto Grande', cantidad: 3),
      ],
    ),
  ],
);

final _deliveriesState = DeliveriesState(
  status: DeliveriesStatus.ready,
  offline: true,
  updatedAt: _staffNow,
  mias: [
    DeliveryOrder(
      id: 21,
      estado: DeliveryStatus.enCamino,
      total: 1234.5,
      costoEnvio: 2.5,
      distanciaKm: 3.4,
      pagado: false,
      isMine: true,
      readySince: _staffNow.subtract(const Duration(minutes: 18)),
      cliente: const DeliveryCustomer(
        nombre: 'María de los Ángeles Guadalupe Zambrano Vélez',
        telefono: '0987654321',
      ),
      direccion: const DeliveryDestination(
        alias: 'Casa del campus norte',
        calle:
            'Av. 10 de Agosto y calle Granda Centeno, junto a los laboratorios',
        referencia: 'Edificio esquinero color crema, timbre del segundo piso',
        latitud: -0.8462,
        longitud: -80.1652,
      ),
      lines: const [
        DeliveryLine(nombre: _largo, cantidad: 4, nota: _notaLarga),
      ],
    ),
    DeliveryOrder(
      id: 22,
      estado: DeliveryStatus.listo,
      total: 14.0,
      costoEnvio: 1.5,
      distanciaKm: 0.65,
      pagado: true,
      isMine: true,
      readySince: _staffNow.subtract(const Duration(minutes: 4)),
      cliente: const DeliveryCustomer(nombre: 'Ana Mera'),
      direccion: const DeliveryDestination(
        alias: 'Oficina',
        calle: 'Calle Bolívar 123',
      ),
      lines: const [DeliveryLine(nombre: 'Limonada', cantidad: 2)],
    ),
  ],
  disponibles: [
    DeliveryOrder(
      id: 23,
      estado: DeliveryStatus.listo,
      total: 29.9,
      costoEnvio: 2.0,
      distanciaKm: 2.7,
      pagado: false,
      isMine: false,
      readySince: _staffNow.subtract(const Duration(minutes: 9)),
      lines: const [DeliveryLine(nombre: _largo, cantidad: 2)],
    ),
  ],
);

StaffOrdersViewModel _staffOrdersVm(StaffRole role) => _StaffOrders(
  _staffOrdersState,
  StaffActor(id: 1, role: role, sucursalId: 1),
);

final _screens = <String, Widget Function()>{
  'Login': () => BlocProvider<LoginViewModel>.value(
    value: _Login(const LoginState(biometricEnabled: true)),
    child: LoginView(sessionExpired: true, social: _social()),
  ),
  'Registro': () => BlocProvider<RegisterViewModel>.value(
    value: _Register(
      const RegisterState(
        legalStatus: LegalVersionStatus.ready,
        legalVersion: '2026-11-16.4',
      ),
    ),
    child: RegisterView(social: _social(dividerBelow: true)),
  ),
  'Completar registro con Google': () =>
      BlocProvider<CompleteSocialRegistrationViewModel>.value(
        value: _CompleteSocial(
          const CompleteSocialRegistrationState(
            legalStatus: LegalVersionStatus.ready,
            legalVersion: '2026-12-01',
          ),
        ),
        child: const CompleteSocialRegistrationView(
          profile: SocialProfile(
            provider: SocialProvider.google,
            nombres: 'Ana María de los Ángeles',
            apellidos: 'Mera Zambrano',
            correo: 'ana.maria.de.los.angeles.mera@gmail.com',
          ),
        ),
      ),
  'Vincular cuenta con Google': () =>
      BlocProvider<LinkSocialAccountViewModel>.value(
        value: _LinkSocial(const LinkSocialAccountState()),
        child: const LinkSocialAccountView(
          email: 'ana.maria.de.los.angeles.mera@espam.edu.ec',
        ),
      ),
  'Recuperar contraseña': () => BlocProvider<RecoverPasswordViewModel>.value(
    value: _Recover(
      const RecoverPasswordState(
        step: RecoverStep.code,
        email: 'ana@espam.edu.ec',
      ),
    ),
    child: const RecoverPasswordView(),
  ),
  'Menú': () => BlocProvider<MenuViewModel>.value(
    value: _Menu(_menuState),
    child: MenuView(
      title: BranchTitle(branch: _branches.first, onTap: () {}),
      notice:
          'Esta sucursal está cerrada ahora. Puedes ver el menú, pero no '
          'recibirá pedidos hasta que abra.',
      favoriteProductIds: const {1},
      favoriteAction: (p, {overImage = false}) => FavoriteButton(
        isFavorite: p.id == 1,
        elevated: overImage,
        onPressed: () {},
      ),
    ),
  ),
  'Menú (búsqueda vacía)': () => BlocProvider<MenuViewModel>.value(
    value: _Menu(_menuState.copyWith(query: 'ceviche de camarón')),
    child: MenuView(
      title: BranchTitle(branch: _branches.first, onTap: () {}),
    ),
  ),
  'Locales': () => MultiBlocProvider(
    providers: [
      BlocProvider<BranchViewModel>.value(
        value: _Branches(
          BranchState(
            status: BranchStatus.ready,
            branches: _branches,
            selected: _branches.first,
            userLocation: const GeoPoint(-0.8460, -80.1650),
            distances: const {1: 1234567},
          ),
        ),
      ),
      BlocProvider(create: (_) => LocationsViewModel()),
    ],
    child: LocationsView(
      favoriteBranchIds: const {1},
      favoriteAction: (branch, {floating = false}) =>
          FavoriteButton(isFavorite: branch.id == 1, onPressed: () {}),
      onChoose: (_) async {},
      tileProvider: FakeTileProvider(),
    ),
  ),
  'Locales (en pausa de pedidos)': () {
    final paused = [
      for (final branch in _branches)
        Branch(
          id: branch.id,
          nombre: branch.nombre,
          direccion: branch.direccion,
          restauranteId: branch.restauranteId,
          restauranteNombre: branch.restauranteNombre,
          abierta: true,
          latitud: branch.latitud,
          longitud: branch.longitud,
          pausadaHasta: DateTime.now().add(const Duration(hours: 2)),
          motivoPausa: 'Se acabó el gas y estamos esperando el cilindro nuevo',
        ),
    ];
    return MultiBlocProvider(
      providers: [
        BlocProvider<BranchViewModel>.value(
          value: _Branches(
            BranchState(
              status: BranchStatus.ready,
              branches: paused,
              selected: paused.first,
              userLocation: const GeoPoint(-0.8460, -80.1650),
              distances: const {1: 1234567},
            ),
          ),
        ),
        BlocProvider(create: (_) => LocationsViewModel()),
      ],
      child: LocationsView(
        onChoose: (_) async {},
        tileProvider: FakeTileProvider(),
      ),
    );
  },
  'Carrito (local en pausa)': () => BlocProvider<CartViewModel>.value(
    value: _Cart(_cartState),
    child: CartView(
      pickupInfoOf: (_) =>
          PickupInfo(pausedUntil: DateTime.now().add(const Duration(hours: 2))),
    ),
  ),
  'Sucursales': () => BlocProvider<BranchViewModel>.value(
    value: _Branches(
      BranchState(
        status: BranchStatus.ready,
        branches: _branches,
        selected: _branches.first,
        // Con distancia: la etiqueta cabe junto al nombre largo.
        distances: const {1: 1234567, 2: 350},
      ),
    ),
    child: BranchesView(onSelected: (_) {}),
  ),
  'Carrito': () => BlocProvider<CartViewModel>.value(
    value: _Cart(_cartState),
    child: const CartView(),
  ),
  'Carrito (hora programada y aviso de pedir de nuevo)': () =>
      BlocProvider<CartViewModel>.value(
        value: _Cart(
          CartState(
            cart: _cartState.cart,
            pickupAt: DateTime.now().add(const Duration(hours: 2)),
            reorderNotice: const ReorderNotice(
              added: 2,
              unavailable: [_largo, 'Postre de la casa'],
              priceChanged: ['Jugo'],
              adjusted: [_largo],
            ),
          ),
        ),
        child: CartView(
          pickupInfoOf: (_) => const PickupInfo(estimatedMinutes: 25),
        ),
      ),
  'Carrito (local cerrado)': () => BlocProvider<CartViewModel>.value(
    value: _Cart(_cartState),
    child: CartView(pickupInfoOf: (_) => const PickupInfo(isOpenNow: false)),
  ),
  'Carrito (a domicilio)': () {
    const address = DeliveryAddress(
      id: 1,
      alias: 'Casa de la Familia Zambrano Vélez',
      calle:
          'Av. 10 de Agosto y calle Granda Centeno, edificio esquinero piso 3',
      referencia: 'Portón metálico color azul junto a la farmacia',
      latitud: -0.8462,
      longitud: -80.1652,
    );
    const cart = Cart([
      CartItem(
        product: CartProduct(
          id: 1,
          nombre: _largo,
          precio: 14.9,
          stock: 50,
          sucursalId: 1,
        ),
        cantidad: 2,
      ),
    ]);
    return MultiBlocProvider(
      providers: [
        BlocProvider<CartViewModel>.value(
          value: _Cart(const CartState(cart: cart, mode: OrderMode.domicilio)),
        ),
        BlocProvider<DeliveryQuoteViewModel>.value(
          value: _DeliveryQuote(
            const DeliveryQuoteState(
              status: DeliveryQuoteStatus.ready,
              addressId: 1,
              sucursalId: 1,
              subtotal: 29.8,
              quote: DeliveryQuote(
                disponible: true,
                costoEnvio: 1.5,
                minimo: 6,
                minutosExtra: 20,
                sucursalId: 1,
                direccionId: 1,
                subtotal: 29.8,
              ),
            ),
          ),
        ),
      ],
      child: CartView(
        pickupInfoOf: (_) => const PickupInfo(hasDelivery: true),
        addresses: const [address],
        onAddAddress: () async => null,
      ),
    );
  },
  'Carrito (a domicilio fuera de cobertura)': () {
    const address = DeliveryAddress(
      id: 1,
      alias: 'Casa',
      calle: 'Av. 10 de Agosto',
      latitud: -0.8462,
      longitud: -80.1652,
    );
    const cart = Cart([
      CartItem(
        product: CartProduct(
          id: 1,
          nombre: _largo,
          precio: 5,
          stock: 10,
          sucursalId: 1,
        ),
        cantidad: 1,
      ),
    ]);
    return MultiBlocProvider(
      providers: [
        BlocProvider<CartViewModel>.value(
          value: _Cart(const CartState(cart: cart, mode: OrderMode.domicilio)),
        ),
        BlocProvider<DeliveryQuoteViewModel>.value(
          value: _DeliveryQuote(
            const DeliveryQuoteState(
              status: DeliveryQuoteStatus.ready,
              addressId: 1,
              sucursalId: 1,
              subtotal: 5,
              quote: DeliveryQuote(
                disponible: false,
                motivo: DeliveryUnavailableReason.fueraDeCobertura,
                distanciaKm: 12.4,
                costoEnvio: 1.5,
                minimo: 6,
                minutosExtra: 20,
                sucursalId: 1,
                direccionId: 1,
                subtotal: 5,
              ),
            ),
          ),
        ),
      ],
      child: CartView(
        pickupInfoOf: (_) => const PickupInfo(hasDelivery: true),
        addresses: const [address],
        onAddAddress: () async => null,
      ),
    );
  },
  'Mis direcciones': () => BlocProvider<AddressesViewModel>.value(
    value: _Addresses(
      AddressesState(
        status: AddressesStatus.ready,
        addresses: [
          for (var i = 1; i <= 5; i++)
            DeliveryAddress(
              id: i,
              alias: 'Casa de la Familia Zambrano $i',
              calle:
                  'Av. 10 de Agosto y calle Granda Centeno, bloque norte #$i',
              referencia: 'Portón azul frente al parque central de Calceta',
              latitud: -0.8462,
              longitud: -80.1652,
            ),
        ],
      ),
    ),
    child: AddressesView(onAdd: () {}, onEdit: (_) {}),
  ),
  'Nueva dirección (formulario con mapa)': () {
    final repo = _MockAddressesRepo();
    final vm = AddressFormViewModel(
      CreateAddressUseCase(repo),
      UpdateAddressUseCase(repo),
    )..submit(alias: '', street: '', point: const GeoPoint(-0.8462, -80.1652));
    return BlocProvider.value(
      value: vm,
      child: AddressFormView(
        onSaved: (_) {},
        locationProvider: FakeLocationProvider(),
        tileProvider: FakeTileProvider(),
        openUrl: (_) async => true,
      ),
    );
  },
  'Detalle del pedido (a domicilio en camino)': () =>
      BlocProvider<OrdersViewModel>.value(
        value: _Orders(
          OrdersState(
            status: OrdersStatus.ready,
            orders: [
              OrderModel.fromJson({
                ..._pedidoJson(99, 'en camino'),
                'modalidad': 'domicilio',
                'costo_envio': 1.5,
                'valor_total': 1236.0,
                'en_camino_en': '2026-11-13T18:20:00.000Z',
                'llegada_estimada_en': '2026-11-13T18:55:00.000Z',
                'direccion_entrega': const {
                  'alias': 'Casa de la Familia Zambrano Vélez',
                  'calle':
                      'Av. 10 de Agosto y calle Granda Centeno, edificio esquinero',
                  'referencia': 'Portón metálico azul junto a la farmacia',
                  'latitud': -0.8462,
                  'longitud': -80.1652,
                },
              }),
            ],
          ),
        ),
        child: const OrderDetailView(orderId: 99),
      ),
  'Mis pedidos': () => BlocProvider<OrdersViewModel>.value(
    value: _Orders(_ordersState),
    child: const OrdersView(),
  ),
  'Locales con recomendados': () => MultiBlocProvider(
    providers: [
      BlocProvider<BranchViewModel>.value(
        value: _Branches(
          BranchState(
            status: BranchStatus.ready,
            branches: _ratedBranches,
            selected: _ratedBranches.first,
            userLocation: const GeoPoint(-0.8460, -80.1650),
            distances: const {1: 1234567},
          ),
        ),
      ),
      BlocProvider<LocationsViewModel>.value(
        value: _Locations(
          LocationsState(
            searchQuery: 'ceviche',
            recommendationsQuery: 'ceviche',
            recommendations: [
              for (final branch in _ratedBranches)
                BranchRecommendation(
                  branch: branch,
                  score: 5,
                  distanceKm: 1234.5,
                  matches: const [
                    'Producto: Ceviche de camarón con patacones y mucho más',
                  ],
                ),
            ],
          ),
        ),
      ),
    ],
    child: LocationsView(
      onChoose: (_) async {},
      tileProvider: FakeTileProvider(),
    ),
  ),
  'Detalle del pedido (calificar)': () => BlocProvider<OrdersViewModel>.value(
    value: _Orders(_ordersState),
    child: OrderDetailView(
      orderId: 41,
      onReorder: (_) async => const Success(true),
      createRatingViewModel: (id) => OrderRatingViewModel(
        RateOrderUseCase(_RatingRepository()),
        orderId: id,
      ),
    ),
  ),
  'Detalle del pedido (calificado)': () => BlocProvider<OrdersViewModel>.value(
    value: _Orders(
      OrdersState(
        status: OrdersStatus.ready,
        orders: [
          OrderModel.fromJson({
            ..._pedidoJson(41, 'entregado', pagado: true),
            'calificacion': 4,
          }),
        ],
      ),
    ),
    child: const OrderDetailView(orderId: 41),
  ),
  'Detalle del pedido': () => BlocProvider<OrdersViewModel>.value(
    value: _Orders(_ordersState),
    child: const OrderDetailView(orderId: 42),
  ),
  'Resultado del pago': () {
    final orders = _Orders(_ordersState);
    when(orders.load).thenAnswer((_) async {});
    return BlocProvider<OrdersViewModel>.value(
      value: orders,
      child: const PaymentResultView(orderId: 41),
    );
  },
  'Mis pagos': () => BlocProvider<PaymentsViewModel>.value(
    value: _Payments(_paymentsState),
    child: PaymentsView(now: DateTime(2026, 11, 16)),
  ),
  'Perfil': () => BlocProvider<ProfileViewModel>.value(
    value: _Profile(
      const ProfileState(status: ProfileStatus.ready, profile: _profile),
    ),
    child: const ProfileView(biometricTile: ListTile(title: Text('Huella'))),
  ),
  'Editar perfil': () => BlocProvider<ProfileViewModel>.value(
    value: _Profile(
      const ProfileState(status: ProfileStatus.ready, profile: _profile),
    ),
    child: const EditProfileView(),
  ),
  'Privacidad': () => BlocProvider<PrivacyViewModel>.value(
    value: _Privacy(_privacyState),
    child: const PrivacyView(),
  ),
  'Texto legal': () => BlocProvider<LegalViewModel>.value(
    value: _Legal(_legalState),
    child: const LegalView(),
  ),
  'Pedidos (caja)': () => BlocProvider<StaffOrdersViewModel>.value(
    value: _staffOrdersVm(StaffRole.cajero),
    child: const StaffBoardView(),
  ),
  'Cocina': () => BlocProvider<StaffOrdersViewModel>.value(
    value: _staffOrdersVm(StaffRole.cocinero),
    child: const KitchenView(),
  ),
  'Productos (personal)': () => MultiBlocProvider(
    providers: [
      BlocProvider<StaffProductsViewModel>.value(
        value: _StaffProducts(
          StaffProductsState(
            status: StaffProductsStatus.ready,
            products: [
              const StaffProduct(
                id: 1,
                nombre: 'Limonada de Coco Frappé con Hielo y Menta Fresca',
                disponible: false,
                categoria: 'Bebidas frías y naturales de temporada',
                precio: 1234.5,
              ),
              for (var i = 2; i <= 7; i++)
                StaffProduct(
                  id: i,
                  nombre: 'Bandeja Paisa Especial de la Casa $i',
                  disponible: i.isOdd,
                  categoria: 'Almuerzos',
                  precio: 14.9,
                ),
            ],
          ),
        ),
      ),
      BlocProvider<BranchPauseViewModel>.value(
        value: _BranchPause(const BranchPauseState()),
      ),
    ],
    child: const StaffProductsView(),
  ),
  'Productos (personal, con pausa)': () => MultiBlocProvider(
    providers: [
      BlocProvider<StaffProductsViewModel>.value(
        value: _StaffProducts(
          const StaffProductsState(
            status: StaffProductsStatus.ready,
            products: [
              StaffProduct(id: 1, nombre: 'Limonada', disponible: true),
            ],
          ),
        ),
      ),
      BlocProvider<BranchPauseViewModel>.value(
        value: _BranchPause(
          BranchPauseState(
            pause: BranchPause(
              until: DateTime.now().add(const Duration(minutes: 30)),
              reason: 'Se acabó el gas y estamos esperando el cilindro nuevo',
            ),
            now: DateTime.now(),
          ),
        ),
      ),
    ],
    child: const StaffProductsView(),
  ),
  'Cocina (con pausa)': () => MultiBlocProvider(
    providers: [
      BlocProvider<StaffOrdersViewModel>.value(
        value: _staffOrdersVm(StaffRole.cocinero),
      ),
      BlocProvider<BranchPauseViewModel>.value(
        value: _BranchPause(
          BranchPauseState(
            pause: BranchPause(
              until: DateTime.now().add(const Duration(minutes: 30)),
              reason: 'Se acabó el gas y estamos esperando el cilindro nuevo',
            ),
            now: DateTime.now(),
          ),
        ),
      ),
    ],
    child: const KitchenView(pauseControls: true),
  ),
  'Perfil del personal (sonido de pedidos)': () => MultiBlocProvider(
    providers: [
      BlocProvider<SessionCubit>.value(
        value: createTestSessionCubit(FakeTokenStorage()),
      ),
      BlocProvider<NewOrderSoundViewModel>.value(
        value: NewOrderSoundViewModel(
          StoreNewOrderSoundPreferences(MemoryKeyValueStore()),
        ),
      ),
    ],
    child: const StaffProfileView(showSoundSwitch: true),
  ),
  'Mesas': () => BlocProvider<TablesViewModel>.value(
    value: _Tables(
      TablesState(
        status: TablesStatus.ready,
        tables: [
          for (var i = 1; i <= 7; i++)
            DiningTable(
              id: i,
              nombre: i.isEven ? 'Mesa de la terraza $i' : 'Mesa $i',
              ocupada: i.isOdd,
              pedidosAbiertos: i,
              totalPendiente: 1234.5,
            ),
        ],
      ),
    ),
    child: TablesView(onOpen: (_) {}),
  ),
  'Aviso de restaurante suspendido': () => Scaffold(
    body: SafeArea(
      child: RestaurantSuspendedBanner(
        status: RestaurantStatus(
          id: 1,
          nombre: 'Sabor',
          suspendido: true,
          motivo:
              'Falta el pago de la mensualidad de diciembre; escribe a la '
              'plataforma para reactivar el restaurante.',
          suspendidoEn: DateTime(2026, 12, 2),
        ),
      ),
    ),
  ),
  'Restaurantes (superadmin)': () => BlocProvider<RestaurantsViewModel>.value(
    value: _Restaurants(
      RestaurantsState(
        status: RestaurantsStatus.ready,
        restaurants: _platformRestaurants,
      ),
    ),
    child: RestaurantsView(onOpen: (_) {}, onCreate: () {}),
  ),
  'Restaurante (detalle)': () => BlocProvider<RestaurantDetailViewModel>.value(
    value: _RestaurantDetail(
      RestaurantDetailState(
        status: RestaurantDetailStatus.ready,
        restaurant: _platformRestaurants.first,
        admins: const [
          RestaurantAdmin(
            id: 1,
            restauranteId: 1,
            nombres: 'María de los Ángeles Guadalupe',
            apellidos: 'Zambrano Vélez de la Cruz',
            correo: 'administrador.del.restaurante@plazamayor.com.ec',
          ),
        ],
        branches: const [
          PlatformBranch(
            id: 1,
            restauranteId: 1,
            nombre: 'Sucursal del Centro Histórico de la Ciudad',
            direccion: 'Avenida Principal 123 y Calle Secundaria, Quito',
            activa: true,
          ),
          PlatformBranch(
            id: 2,
            restauranteId: 1,
            nombre: 'Norte',
            direccion: 'Calle 2',
            activa: false,
          ),
        ],
      ),
    ),
    child: RestaurantDetailView(
      onEdit: (_) async => false,
      onAddBranch: () async => false,
      onAddAdmin: () async => false,
    ),
  ),
  'Restaurante nuevo (formulario)': () {
    final viewModel = RestaurantFormViewModel(
      CreateRestaurantUseCase(FakePlatformRepository()),
      UpdateRestaurantUseCase(FakePlatformRepository()),
    )..submit(name: '', ruc: '123', phone: '', email: 'sin-arroba');
    return BlocProvider.value(
      value: viewModel,
      child: RestaurantFormView(onSaved: (_) {}),
    );
  },
  'Sucursal nueva (formulario con mapa)': () {
    final viewModel =
        BranchFormViewModel(
          CreateBranchUseCase(FakePlatformRepository()),
          restaurantId: 1,
        )..submit(
          name: '',
          address: '',
          phone: '',
          latitude: '-0.8',
          longitude: '',
        );
    return BlocProvider.value(
      value: viewModel,
      child: BranchFormView(
        onSaved: (_) {},
        locationProvider: FakeLocationProvider(),
        tileProvider: FakeTileProvider(),
        openUrl: (_) async => true,
      ),
    );
  },
  'Administrador nuevo (formulario)': () {
    final viewModel =
        AdminFormViewModel(
          CreateRestaurantAdminUseCase(FakePlatformRepository()),
          restaurantId: 1,
        )..submit(
          identification: '',
          names: '',
          surnames: '',
          email: 'sin-arroba',
          phone: '',
          password: 'abc',
        );
    return BlocProvider.value(
      value: viewModel,
      child: AdminFormView(onSaved: (_) {}),
    );
  },
  'Aviso de membresía': () => Scaffold(
    body: SafeArea(
      child: MembershipNoticeBanner(
        status: RestaurantStatus(
          id: 1,
          nombre: 'Sabor',
          suspendido: false,
          membershipNotice: MembershipNotice.expiring,
          membershipEndsOn: DateTime(2026, 12, 9),
        ),
      ),
    ),
  ),
  'Mesa (detalle)': () => BlocProvider<StaffOrdersViewModel>.value(
    value: _staffOrdersVm(StaffRole.mesero),
    child: TableDetailView(
      tableId: 4,
      tableName: _mesa.nombre,
      onNewRound: () {},
    ),
  ),
  'Nueva ronda': () => BlocProvider<TakeOrderViewModel>.value(
    value: _TakeOrder(
      const TakeOrderState(
        status: TakeOrderStatus.ready,
        quantities: {1: 12},
        products: [
          TakeOrderProduct(
            id: 1,
            nombre: 'Canastitas de Verde con Camarón y Salsa de la Casa',
            precio: 5.5,
            stock: 20,
            categoria: 'Entradas',
          ),
          TakeOrderProduct(
            id: 2,
            nombre: 'Limonada de Coco Frappé',
            precio: 3,
            stock: 0,
            categoria: 'Bebidas',
          ),
        ],
      ),
    ),
    child: TakeOrderView(tableName: _mesa.nombre, onPlaced: () {}),
  ),
  'Entregas (repartidor)': () => BlocProvider<DeliveriesViewModel>.value(
    value: _Deliveries(_deliveriesState),
    child: const DeliveriesView(),
  ),
  'Entregas (vacío)': () => BlocProvider<DeliveriesViewModel>.value(
    value: _Deliveries(const DeliveriesState(status: DeliveriesStatus.ready)),
    child: const DeliveriesView(),
  ),
};

/// Carga Roboto del SDK de Flutter: la fuente de pruebas por defecto dibuja
/// cada letra como un cuadrado y exagera los anchos. Sin el SDK a mano,
/// se sigue con la de pruebas (más exigente).
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in ['Regular', 'Medium', 'Bold']) {
    final file = File('$dir/Roboto-$name.ttf');
    if (!file.existsSync()) return;
    loader.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await loader.load();
}

/// "Row  ...  lib/x.dart:12:34" del widget que desbordó, si se conoce.
String _describe(FlutterErrorDetails details) {
  final first = details.exceptionAsString().split('\n').first;
  final where = RegExp(
    r'(\w+):file:\S*?(lib/\S+?\.dart:\d+)',
  ).firstMatch(details.toDiagnosticsNode().toStringDeep());
  return where == null ? first : '$first  [${where[1]} ${where[2]}]';
}

void main() {
  setUpAll(_loadRealFont);

  testWidgets('en tableta el contenido se centra con ancho máximo', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1280, 800);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: _screens['Menú']!(),
      ),
    );
    await tester.pump();

    // Cuadrícula: todas las tarjetas caben en el ancho máximo centrado.
    final cards = find.byType(ProductGridCard);
    expect(cards, findsWidgets);
    final rects = [
      for (final e in cards.evaluate()) tester.getRect(find.byWidget(e.widget)),
    ];
    final left = rects.map((r) => r.left).reduce((a, b) => a < b ? a : b);
    final right = rects.map((r) => r.right).reduce((a, b) => a > b ? a : b);
    const margin = (1280 - ContentWidth.list) / 2 + 16;
    expect(left, closeTo(margin, 1));
    expect(right, lessThanOrEqualTo(1280 - margin + 1));
  });

  for (final MapEntry(key: name, value: build) in _screens.entries) {
    testWidgets('$name se adapta a todos los tamaños y a la letra grande', (
      tester,
    ) async {
      final problems = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        problems.add(_describe(details));
      };
      addTearDown(tester.view.reset);

      try {
        await _pumpAllSizes(tester, build, problems);
      } finally {
        // Antes del expect: si no, el fallo se pierde en el manejador.
        FlutterError.onError = previous;
      }

      expect(problems, isEmpty, reason: problems.toSet().join('\n'));
    });
  }
}

Future<void> _pumpAllSizes(
  WidgetTester tester,
  Widget Function() build,
  List<String> problems,
) async {
  for (final MapEntry(key: label, value: size) in _sizes.entries) {
    for (final scale in _textScales) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      final before = problems.length;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: build(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = before; i < problems.length; i++) {
        problems[i] = '$label, letra ×$scale: ${problems[i]}';
      }
    }
  }
  await tester.pumpWidget(const SizedBox());
}
