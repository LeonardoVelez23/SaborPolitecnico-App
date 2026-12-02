import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({required this.id, required this.nombre});

  final int id;
  final String nombre;

  @override
  List<Object?> get props => [id, nombre];
}
