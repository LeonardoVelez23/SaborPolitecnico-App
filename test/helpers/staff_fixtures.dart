import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';

final staffBase = DateTime(2026, 11, 24, 12);

StaffOrder staffOrder({
  int id = 1,
  StaffOrderStatus estado = StaffOrderStatus.solicitado,
  int minutesAgo = 0,
  bool enLinea = false,
  TableRef? mesa,
  int? empleadoId,
  int? preparacionId,
  StaffPayment? payment,
  double total = 5,
  bool? requiereCodigo,
  bool codigoBloqueado = false,
}) => StaffOrder(
  id: id,
  createdAt: staffBase.subtract(Duration(minutes: minutesAgo)),
  estado: estado,
  enLinea: enLinea,
  total: total,
  lines: const [StaffOrderLine(nombre: 'Seco de pollo', cantidad: 2)],
  mesa: mesa,
  empleadoId: empleadoId,
  preparacionId: preparacionId,
  payment: payment,
  requiereCodigo: requiereCodigo,
  codigoBloqueado: codigoBloqueado,
);

const mesa4 = TableRef(id: 4, nombre: 'Mesa 4');

StaffActor actorOf(StaffRole role, {int id = 9, int? sucursalId = 1}) =>
    StaffActor(id: id, role: role, sucursalId: sucursalId);

/// Repositorio en memoria que anota lo que se le pide.
class FakeStaffRepository implements StaffRepository {
  Result<List<StaffOrder>> orders = const Success([]);
  Result<List<StaffPayment>> payments = const Success([]);
  Result<List<DiningTable>> tables = const Success([]);
  Result<void> action = const Success(null);

  int getOrdersCalls = 0;
  int getPaymentsCalls = 0;
  int getTablesCalls = 0;
  final updates = <(int, StaffOrderUpdate)>[];
  final registered = <(int, StaffPaymentMethod, String?)>[];
  final approved = <(int, StaffPaymentMethod, String?)>[];
  final placed = <(int, Map<int, int>)>[];

  @override
  Future<Result<List<StaffOrder>>> getOrders() async {
    getOrdersCalls++;
    return orders;
  }

  @override
  Future<Result<List<StaffPayment>>> getPayments() async {
    getPaymentsCalls++;
    return payments;
  }

  @override
  Future<Result<void>> updateOrder(int orderId, StaffOrderUpdate update) async {
    updates.add((orderId, update));
    return action;
  }

  @override
  Future<Result<void>> registerPayment({
    required StaffOrder order,
    required StaffPaymentMethod method,
    required String? reference,
    required DateTime at,
  }) async {
    registered.add((order.id, method, reference));
    return action;
  }

  @override
  Future<Result<void>> approvePayment({
    required StaffPayment payment,
    required StaffPaymentMethod method,
    required String? reference,
  }) async {
    approved.add((payment.id, method, reference));
    return action;
  }

  @override
  Future<Result<List<DiningTable>>> getTables(int sucursalId) async {
    getTablesCalls++;
    return tables;
  }

  @override
  Future<Result<void>> placeTableOrder({
    required int tableId,
    required Map<int, int> items,
  }) async {
    placed.add((tableId, items));
    return action;
  }
}
