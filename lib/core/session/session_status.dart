/// `expired`: sin sesión porque venció (20 minutos desde el login o
/// inactividad sin usar la app). El login lo avisa.
enum SessionStatus { unknown, authenticated, unauthenticated, expired }
