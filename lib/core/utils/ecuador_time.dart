/// Hora de Ecuador continental (America/Guayaquil): UTC-5 fijo, sin horario
/// de verano. Los avisos del local se muestran con ella, no con la del
/// teléfono.
const ecuadorOffset = Duration(hours: 5);

/// [moment] con los campos (año, mes, día, hora, minuto) en hora de Ecuador.
/// Solo sirve para mostrar: el resultado está marcado como UTC.
DateTime inEcuador(DateTime moment) => moment.toUtc().subtract(ecuadorOffset);
