import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';

/// Interruptor "Enviar reportes de fallos" de Privacidad (RN-37). El estado
/// es `null` mientras se lee la preferencia.
class CrashReportsViewModel extends Cubit<bool?> {
  CrashReportsViewModel(this._settings) : super(null);

  final CrashReportingSettings _settings;

  Future<void> load() async {
    final enabled = await _settings.isEnabled();
    if (!isClosed) emit(enabled);
  }

  Future<void> setEnabled({required bool enabled}) async {
    emit(enabled);
    await _settings.setEnabled(enabled: enabled);
  }
}
