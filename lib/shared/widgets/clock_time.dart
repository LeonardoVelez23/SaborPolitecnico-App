import 'package:flutter/material.dart';
import 'package:sabor_politecnico/core/utils/ecuador_time.dart';

/// Hora de Ecuador «13:40» (o «1:40 PM») con el formato del idioma y del sistema.
String clockTime(BuildContext context, DateTime moment) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(inEcuador(moment)),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
