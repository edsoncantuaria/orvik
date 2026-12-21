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
  String get landingTitle =>
      'El día completo en un tablero, del despacho al recibo';

  @override
  String get startNow => 'Armar la ruta del día';

  @override
  String get iHaveAccount => 'Acceder a la cuenta';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get email => 'Correo';

  @override
  String get password => 'Contraseña';

  @override
  String get enter => 'Entrar';

  @override
  String get createAccount => 'Crear cuenta de la empresa';

  @override
  String get companyName => 'Nombre de la empresa';

  @override
  String get yourName => 'Nombre';

  @override
  String get forgotPassword => 'Recuperar contraseña';

  @override
  String get recoverTitle => 'Recuperar contraseña';

  @override
  String get recoverBody =>
      'Correo para recibir un enlace de nueva contraseña.';

  @override
  String get sendRecovery => 'Enviar enlace';

  @override
  String get recoverySent =>
      'Si este correo tiene cuenta, el enlace ya va en camino.';

  @override
  String get back => 'Volver';

  @override
  String get routeToday => 'Ruta';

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
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncedOk => 'Todo sincronizado.';

  @override
  String get conflictTitle => 'Conflicto de sincronización';

  @override
  String get conflictBody =>
      'Esta ficha cambió en el servidor durante el trabajo sin conexión. Revisar ambas versiones antes de decidir.';

  @override
  String get savedOffline =>
      'Guardado en este equipo. Sincronización cuando vuelva la señal.';

  @override
  String get newOrder => 'Nueva orden';

  @override
  String get orderTitle => 'Trabajo';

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
  String get takePhoto => 'Tomar foto';

  @override
  String get chooseGallery => 'Elegir de la galería';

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
  String get partsUsed => 'Piezas utilizadas';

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
  String get iAmOnTheWay => 'En camino';

  @override
  String get iStarted => 'Iniciar trabajo';

  @override
  String get iPause => 'Pausar';

  @override
  String get iFinish => 'Terminar trabajo';

  @override
  String get openMap => 'Abrir en el mapa';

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
  String get payPartial => 'Registrar pago';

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
  String get logout => 'Salir de la cuenta';

  @override
  String get emptyRoute =>
      'Ninguna orden en la ruta de hoy. Agregar la primera.';

  @override
  String get emptyClients => 'Ningún cliente todavía.';

  @override
  String get emptyStock => 'Ninguna pieza todavía.';

  @override
  String get emptyCharges => 'Ningún cobro todavía.';

  @override
  String get emptyDayOrders => 'Ninguna orden este día.';

  @override
  String get emptyEquipments => 'Ningún equipo todavía.';

  @override
  String get emptyQuotes => 'Ningún presupuesto todavía.';

  @override
  String get copyPix => 'Copiar Pix';

  @override
  String get moreActions => 'Más acciones';

  @override
  String get noResults => 'Nada coincide con esta búsqueda.';

  @override
  String get openCheckout => 'Abrir checkout';

  @override
  String get pixCopied => 'Pix copiado.';

  @override
  String get searchClients => 'Buscar por nombre';

  @override
  String get searchParts => 'Buscar por nombre o SKU';

  @override
  String get loading => 'Cargando…';

  @override
  String get errorGeneric => 'Algo salió mal. Intentar de nuevo.';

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

  @override
  String get landingSupport =>
      'Ruta del día, ficha de orden con checklist, fotos antes y después, repuestos, firma y cobro Pix — incluso sin señal, con conflicto de versión visible.';

  @override
  String get offlineProofLabel => 'Sin señal — guardado en este equipo';

  @override
  String get syncedProofLabel => 'Señal de vuelta — sincronizado';

  @override
  String get demoStop1Service => 'Mantenimiento preventivo del split del local';

  @override
  String get demoStop2Service => 'Cambio de capacitor del condensador';

  @override
  String get demoStop3Service => 'Instalación de split 12.000 BTU';

  @override
  String get demoStop4Service => 'Reparación de fuga en la tubería';

  @override
  String get demoCheck1 => 'Revisar energía y disyuntor';

  @override
  String get demoCheck2 => 'Fotografiar antes del trabajo';

  @override
  String get demoCheck3 => 'Probar con el cliente';

  @override
  String get demoPhotoTag => 'Antes y después registrados';

  @override
  String get demoSignedTag => 'Firma recogida en pantalla';

  @override
  String get demoChargeTag => 'Pix · 3x · R\$ 380,00';

  @override
  String get demoPartsTag => 'Filtro de aire split · Capacitor 35uF';

  @override
  String get resume => 'Reanudar servicio';

  @override
  String get boardTitle => 'Tablero del día';

  @override
  String get unassigned => 'Sin técnico';

  @override
  String get nextVisit => 'Próxima visita';

  @override
  String get openSheet => 'Abrir ficha completa';

  @override
  String get reschedule => 'Reprogramar';

  @override
  String get cancelOrder => 'Cancelar orden';

  @override
  String get cancelOrderBody =>
      'La orden sale de la ruta y de la agenda. El registro queda en el historial.';

  @override
  String get orderCancelled => 'Orden cancelada.';

  @override
  String get orderRescheduled => 'Horario actualizado.';

  @override
  String get assignedTo => 'Responsable';

  @override
  String get conflictPending => 'Conflicto de versión pendiente';

  @override
  String get inspectorEmpty => 'Seleccionar una orden abre la ficha aquí.';

  @override
  String get inspectorHide => 'Plegar ficha';

  @override
  String get technician => 'Técnico';

  @override
  String get ruleOffline =>
      'Sin señal el trabajo sigue: ficha, checklist y fotos quedan en el aparato.';

  @override
  String get ruleConflict =>
      'Dos versiones divergentes se vuelven un conflicto visible en la ficha, nunca una sobrescritura silenciosa.';

  @override
  String get ruleSync =>
      'Cuando vuelve la señal, la fila sincroniza una sola vez, sin duplicar.';

  @override
  String get photoCaption => 'Técnico instalando una unidad de aire en campo';

  @override
  String get photoCredit =>
      'Foto: SuperTech HVAC Services · Flickr · CC BY-SA 2.0';

  @override
  String get proofTitle => 'Del despacho al recibo sin señal — sigue la prueba';

  @override
  String get proofStepOpen => 'Abrir ficha';

  @override
  String get proofStepPhoto => 'Fotos';

  @override
  String get proofStepOffline => 'Concluir sin señal';

  @override
  String get proofStepCharge => 'Cobrar';

  @override
  String get proofRestart => 'Reiniciar';

  @override
  String get proofDone => 'Prueba completa: ficha, fotos, fila y recibo.';

  @override
  String get proofDayBar => 'Ruta del día · 4 paradas';

  @override
  String get proofReceiptPaid => 'Pago total · Pix 3x';

  @override
  String get nextStepCharge => 'Próximo paso: generar el cobro de la orden.';

  @override
  String get nextStepSignalBack =>
      'Próximo paso: sincronizar cuando vuelva la señal.';

  @override
  String get chargeOpen => 'Abierta';

  @override
  String get chargePartial => 'Parcial';

  @override
  String get chargePaid => 'Pagada';

  @override
  String get chargeCancelled => 'Cancelada';

  @override
  String get cancelCharge => 'Cancelar cobro';

  @override
  String get cancelChargeBody =>
      'El saldo deja de ser exigible. Los pagos ya recibidos y sus recibos se conservan.';

  @override
  String get chargeCancelledToast => 'Cobro cancelado. Recibos conservados.';

  @override
  String get chargeCancelledNote => 'Cancelado, valor pagado conservado';

  @override
  String get conflictKeepMine => 'Reenviar la edición del dispositivo';

  @override
  String get conflictKeepServer => 'Mantener versión del servidor';

  @override
  String get conflictResolvedToast => 'Conflicto resuelto.';
}
