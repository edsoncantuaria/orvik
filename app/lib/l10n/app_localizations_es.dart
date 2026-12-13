// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Orvik';

  @override
  String get tagline => 'Órdenes de servicio de campo que funcionan sin señal';

  @override
  String get landingTitle => 'Mi día en la calle, en una sola ficha';

  @override
  String get landingBody =>
      'Veo mi ruta, abro cada ficha, marco la lista, fotografío antes y después, recojo la firma y cobro — incluso sin internet. Cuando vuelve la señal, sincronizo todo.';

  @override
  String get landingRoute => 'Ruta de hoy';

  @override
  String get startNow => 'Empiezo ahora';

  @override
  String get iHaveAccount => 'Ya tengo cuenta';

  @override
  String get loginTitle => 'Entro en mi ruta';

  @override
  String get email => 'Correo';

  @override
  String get password => 'Contraseña';

  @override
  String get enter => 'Entrar';

  @override
  String get createAccount => 'Creo la cuenta de mi empresa';

  @override
  String get companyName => 'Nombre de la empresa';

  @override
  String get yourName => 'Mi nombre';

  @override
  String get forgotPassword => 'Olvidé mi contraseña';

  @override
  String get recoverTitle => 'Recupero mi contraseña';

  @override
  String get recoverBody =>
      'Escribo mi correo y recibo un enlace para elegir una nueva contraseña.';

  @override
  String get sendRecovery => 'Enviarme el enlace';

  @override
  String get recoverySent =>
      'Si este correo tiene cuenta, el enlace ya va en camino.';

  @override
  String get back => 'Volver';

  @override
  String get routeToday => 'Mi ruta';

  @override
  String get agenda => 'Agenda';

  @override
  String get clients => 'Clientes';

  @override
  String get stock => 'Inventario';

  @override
  String get billing => 'Cobro';

  @override
  String get settings => 'Ajustes';

  @override
  String get sync => 'Sincronización';

  @override
  String pendingSync(int count) {
    return '$count cambio(s) esperando sincronizar';
  }

  @override
  String get syncNow => 'Sincronizo ahora';

  @override
  String get syncedOk => 'Todo sincronizado.';

  @override
  String get conflictTitle => 'Conflicto de sincronización';

  @override
  String get conflictBody =>
      'Esta ficha cambió en el servidor mientras trabajaba sin conexión. Reviso ambas versiones antes de decidir.';

  @override
  String get savedOffline =>
      'Guardado en este equipo. Sincronizo cuando vuelva la señal.';

  @override
  String get newOrder => 'Nueva orden';

  @override
  String get orderTitle => '¿Qué voy a hacer?';

  @override
  String get client => 'Cliente';

  @override
  String get equipment => 'Equipo';

  @override
  String get scheduledDate => 'Fecha';

  @override
  String get scheduledTime => 'Hora';

  @override
  String get priority => 'Prioridad';

  @override
  String get description => 'Detalles';

  @override
  String get checklist => 'Lista de verificación';

  @override
  String get addChecklistItem => 'Agregar ítem';

  @override
  String get photosBefore => 'Fotos de antes';

  @override
  String get photosAfter => 'Fotos de después';

  @override
  String get takePhoto => 'Tomo una foto';

  @override
  String get chooseGallery => 'Elijo de la galería';

  @override
  String get signature => 'Firma del cliente';

  @override
  String get signHere => 'Firme aquí con el dedo';

  @override
  String get signedBy => 'Firmado por';

  @override
  String get clear => 'Limpiar';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get partsUsed => 'Piezas que usé';

  @override
  String get addPart => 'Agregar pieza';

  @override
  String get travelTime => 'Desplazamiento (min)';

  @override
  String get executionTime => 'Ejecución (min)';

  @override
  String get statusScheduled => 'Programada';

  @override
  String get statusOnTheWay => 'En camino';

  @override
  String get statusWorking => 'En ejecución';

  @override
  String get statusPaused => 'Pausada';

  @override
  String get statusDone => 'Concluida';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get iAmOnTheWay => 'Estoy en camino';

  @override
  String get iStarted => 'Empecé el trabajo';

  @override
  String get iPause => 'Pauso';

  @override
  String get iFinish => 'Terminé el trabajo';

  @override
  String get openMap => 'Abrir en mi mapa';

  @override
  String get newClient => 'Nuevo cliente';

  @override
  String get clientName => 'Nombre del cliente';

  @override
  String get address => 'Dirección';

  @override
  String get phone => 'Teléfono';

  @override
  String get facadePhoto => 'Foto de la fachada';

  @override
  String get equipments => 'Equipos';

  @override
  String get newEquipment => 'Nuevo equipo';

  @override
  String get brand => 'Marca';

  @override
  String get model => 'Modelo';

  @override
  String get serial => 'Número de serie';

  @override
  String get equipmentPhoto => 'Foto del equipo';

  @override
  String get parts => 'Piezas';

  @override
  String get newPart => 'Nueva pieza';

  @override
  String get sku => 'SKU';

  @override
  String get stockQty => 'En inventario';

  @override
  String get minStock => 'Mínimo';

  @override
  String get price => 'Precio';

  @override
  String get lowStock => 'Inventario bajo';

  @override
  String get quotes => 'Presupuestos';

  @override
  String get newQuote => 'Nuevo presupuesto';

  @override
  String get approvalLink => 'Enlace de aprobación del cliente';

  @override
  String get charges => 'Cobros';

  @override
  String get newCharge => 'Nuevo cobro';

  @override
  String get amount => 'Importe';

  @override
  String get installments => 'Cuotas';

  @override
  String get method => 'Método';

  @override
  String get payPartial => 'Registro un pago';

  @override
  String get receipt => 'Recibo';

  @override
  String paidOf(String paid, String total) {
    return '$paid de $total pagado';
  }

  @override
  String get reports => 'Informes';

  @override
  String get downloadOrdersCsv => 'Descargar CSV de órdenes';

  @override
  String get downloadChargesCsv => 'Descargar CSV de cobros';

  @override
  String get company => 'Empresa';

  @override
  String get logo => 'Logo';

  @override
  String get language => 'Idioma';

  @override
  String get team => 'Equipo de trabajo';

  @override
  String get newUser => 'Nueva persona';

  @override
  String get roleTechnician => 'Técnico';

  @override
  String get roleManager => 'Gestor';

  @override
  String get logout => 'Salgo de la cuenta';

  @override
  String get emptyRoute =>
      'Ninguna orden en mi ruta de hoy. Agrego la primera.';

  @override
  String get emptyClients => 'Ningún cliente todavía.';

  @override
  String get emptyStock => 'Ninguna pieza todavía.';

  @override
  String get loading => 'Cargando…';

  @override
  String get errorGeneric => 'Algo salió mal. Intento de nuevo.';

  @override
  String get retry => 'Intentar de nuevo';

  @override
  String get select => 'Seleccionar';

  @override
  String get none => 'Ninguno';

  @override
  String get today => 'Hoy';

  @override
  String get search => 'Buscar';

  @override
  String get demoNote => 'Datos de demostración, ficticios';
}
