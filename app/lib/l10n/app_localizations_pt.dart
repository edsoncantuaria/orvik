// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Orvik';

  @override
  String get tagline => 'Ordens de serviço de campo que funcionam sem sinal';

  @override
  String get landingTitle => 'Dia na rua, numa ficha só';

  @override
  String get landingBody =>
      'Rota, ficha de cada serviço, checklist, fotos de antes e depois, assinatura e cobrança — mesmo sem internet. Com o sinal de volta, sincronização de tudo.';

  @override
  String get landingRoute => 'Rota de hoje';

  @override
  String get startNow => 'Montar a rota do dia';

  @override
  String get iHaveAccount => 'Acessar conta';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get enter => 'Entrar';

  @override
  String get createAccount => 'Criar conta da empresa';

  @override
  String get companyName => 'Nome da empresa';

  @override
  String get yourName => 'Nome';

  @override
  String get forgotPassword => 'Recuperar senha';

  @override
  String get recoverTitle => 'Recuperar senha';

  @override
  String get recoverBody => 'E-mail para receber um link de nova senha.';

  @override
  String get sendRecovery => 'Enviar link';

  @override
  String get recoverySent =>
      'Se este e-mail tiver conta, o link já está a caminho.';

  @override
  String get back => 'Voltar';

  @override
  String get routeToday => 'Rota';

  @override
  String get agenda => 'Agenda';

  @override
  String get clients => 'Clientes';

  @override
  String get stock => 'Estoque';

  @override
  String get billing => 'Cobrança';

  @override
  String get settings => 'Ajustes';

  @override
  String get sync => 'Sincronização';

  @override
  String pendingSync(int count) {
    return '$count alteração(ões) esperando sincronizar';
  }

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncedOk => 'Tudo sincronizado.';

  @override
  String get conflictTitle => 'Conflito de sincronização';

  @override
  String get conflictBody =>
      'Esta ficha mudou no servidor durante o trabalho offline. Revisar as duas versões antes de decidir.';

  @override
  String get savedOffline =>
      'Guardado neste aparelho. Sincronização quando o sinal voltar.';

  @override
  String get newOrder => 'Nova ordem';

  @override
  String get orderTitle => 'Serviço';

  @override
  String get client => 'Cliente';

  @override
  String get equipment => 'Equipamento';

  @override
  String get scheduledDate => 'Data';

  @override
  String get scheduledTime => 'Hora';

  @override
  String get priority => 'Prioridade';

  @override
  String get description => 'Detalhes';

  @override
  String get checklist => 'Checklist';

  @override
  String get addChecklistItem => 'Adicionar item';

  @override
  String get photosBefore => 'Fotos de antes';

  @override
  String get photosAfter => 'Fotos de depois';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get chooseGallery => 'Escolher da galeria';

  @override
  String get signature => 'Assinatura do cliente';

  @override
  String get signHere => 'Assine aqui com o dedo';

  @override
  String get signedBy => 'Assinado por';

  @override
  String get clear => 'Limpar';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get partsUsed => 'Peças utilizadas';

  @override
  String get addPart => 'Adicionar peça';

  @override
  String get travelTime => 'Deslocamento (min)';

  @override
  String get executionTime => 'Execução (min)';

  @override
  String get statusScheduled => 'Agendada';

  @override
  String get statusOnTheWay => 'A caminho';

  @override
  String get statusWorking => 'Em execução';

  @override
  String get statusPaused => 'Pausada';

  @override
  String get statusDone => 'Concluída';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get iAmOnTheWay => 'A caminho';

  @override
  String get iStarted => 'Iniciar serviço';

  @override
  String get iPause => 'Pausar';

  @override
  String get iFinish => 'Concluir serviço';

  @override
  String get openMap => 'Abrir no mapa';

  @override
  String get newClient => 'Novo cliente';

  @override
  String get clientName => 'Nome do cliente';

  @override
  String get address => 'Endereço';

  @override
  String get phone => 'Telefone';

  @override
  String get facadePhoto => 'Foto da fachada';

  @override
  String get equipments => 'Equipamentos';

  @override
  String get newEquipment => 'Novo equipamento';

  @override
  String get brand => 'Marca';

  @override
  String get model => 'Modelo';

  @override
  String get serial => 'Número de série';

  @override
  String get equipmentPhoto => 'Foto do equipamento';

  @override
  String get parts => 'Peças';

  @override
  String get newPart => 'Nova peça';

  @override
  String get sku => 'SKU';

  @override
  String get stockQty => 'Em estoque';

  @override
  String get minStock => 'Mínimo';

  @override
  String get price => 'Preço';

  @override
  String get lowStock => 'Estoque baixo';

  @override
  String get quotes => 'Orçamentos';

  @override
  String get newQuote => 'Novo orçamento';

  @override
  String get approvalLink => 'Link de aprovação do cliente';

  @override
  String get charges => 'Cobranças';

  @override
  String get newCharge => 'Nova cobrança';

  @override
  String get amount => 'Valor';

  @override
  String get installments => 'Parcelas';

  @override
  String get method => 'Método';

  @override
  String get payPartial => 'Registrar pagamento';

  @override
  String get receipt => 'Recibo';

  @override
  String paidOf(String paid, String total) {
    return '$paid de $total pago';
  }

  @override
  String get reports => 'Relatórios';

  @override
  String get downloadOrdersCsv => 'Baixar CSV de ordens';

  @override
  String get downloadChargesCsv => 'Baixar CSV de cobranças';

  @override
  String get company => 'Empresa';

  @override
  String get logo => 'Logo';

  @override
  String get language => 'Idioma';

  @override
  String get team => 'Equipe';

  @override
  String get newUser => 'Nova pessoa';

  @override
  String get roleTechnician => 'Técnico';

  @override
  String get roleManager => 'Gestor';

  @override
  String get logout => 'Sair da conta';

  @override
  String get emptyRoute =>
      'Nenhuma ordem na rota de hoje. Adicionar a primeira.';

  @override
  String get emptyClients => 'Nenhum cliente ainda.';

  @override
  String get emptyStock => 'Nenhuma peça ainda.';

  @override
  String get emptyCharges => 'Nenhuma cobrança ainda.';

  @override
  String get emptyDayOrders => 'Nenhuma ordem neste dia.';

  @override
  String get emptyEquipments => 'Nenhum equipamento ainda.';

  @override
  String get emptyQuotes => 'Nenhum orçamento ainda.';

  @override
  String get copyPix => 'Copiar Pix';

  @override
  String get moreActions => 'Mais ações';

  @override
  String get noResults => 'Nada encontrado para esta busca.';

  @override
  String get openCheckout => 'Abrir checkout';

  @override
  String get pixCopied => 'Pix copiado.';

  @override
  String get searchClients => 'Buscar por nome';

  @override
  String get searchParts => 'Buscar por nome ou SKU';

  @override
  String get loading => 'Carregando…';

  @override
  String get errorGeneric => 'Algo deu errado. Tentar de novo.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get select => 'Selecionar';

  @override
  String get none => 'Nenhum';

  @override
  String get today => 'Hoje';

  @override
  String get search => 'Buscar';

  @override
  String get demoNote => 'Dados de demonstração, fictícios';

  @override
  String get landingSupport =>
      'Rota numerada, ficha completa e cobrança — mesmo sem sinal.';

  @override
  String get howOfflineWorks => 'Como funciona sem sinal';

  @override
  String get offlineProofLabel => 'Sem sinal — guardado neste aparelho';

  @override
  String get syncedProofLabel => 'Sinal de volta — sincronizado';

  @override
  String get simulateSignal => 'Simular retorno do sinal';

  @override
  String get simulateOffline => 'Simular queda de sinal';

  @override
  String stopLabel(int number) {
    return 'Parada $number';
  }

  @override
  String get prevStop => 'Parada anterior';

  @override
  String get nextStop => 'Próxima parada';

  @override
  String get demoStop1Service => 'Manutenção preventiva do split da loja';

  @override
  String get demoStop2Service => 'Troca de capacitor do condensador';

  @override
  String get demoStop3Service => 'Instalação de split 12.000 BTU';

  @override
  String get demoStop4Service => 'Reparo de vazamento na tubulação';

  @override
  String get demoCheck1 => 'Conferir energia e disjuntor';

  @override
  String get demoCheck2 => 'Fotografar antes do serviço';

  @override
  String get demoCheck3 => 'Testar com o cliente';

  @override
  String get demoPhotoTag => 'Antes e depois registrados';

  @override
  String get demoSignedTag => 'Assinatura coletada na tela';

  @override
  String get demoChargeTag => 'Pix · 3x · R\$ 380,00';

  @override
  String get demoPartsTag => 'Filtro de ar split · Capacitor 35uF';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appName => 'Orvik';

  @override
  String get tagline => 'Ordens de serviço de campo que funcionam sem sinal';

  @override
  String get landingTitle => 'Dia na rua, numa ficha só';

  @override
  String get landingBody =>
      'Rota, ficha de cada serviço, checklist, fotos de antes e depois, assinatura e cobrança — mesmo sem internet. Com o sinal de volta, sincronização de tudo.';

  @override
  String get landingRoute => 'Rota de hoje';

  @override
  String get startNow => 'Montar a rota do dia';

  @override
  String get iHaveAccount => 'Acessar conta';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get enter => 'Entrar';

  @override
  String get createAccount => 'Criar conta da empresa';

  @override
  String get companyName => 'Nome da empresa';

  @override
  String get yourName => 'Nome';

  @override
  String get forgotPassword => 'Recuperar senha';

  @override
  String get recoverTitle => 'Recuperar senha';

  @override
  String get recoverBody => 'E-mail para receber um link de nova senha.';

  @override
  String get sendRecovery => 'Enviar link';

  @override
  String get recoverySent =>
      'Se este e-mail tiver conta, o link já está a caminho.';

  @override
  String get back => 'Voltar';

  @override
  String get routeToday => 'Rota';

  @override
  String get agenda => 'Agenda';

  @override
  String get clients => 'Clientes';

  @override
  String get stock => 'Estoque';

  @override
  String get billing => 'Cobrança';

  @override
  String get settings => 'Ajustes';

  @override
  String get sync => 'Sincronização';

  @override
  String pendingSync(int count) {
    return '$count alteração(ões) esperando sincronizar';
  }

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncedOk => 'Tudo sincronizado.';

  @override
  String get conflictTitle => 'Conflito de sincronização';

  @override
  String get conflictBody =>
      'Esta ficha mudou no servidor durante o trabalho offline. Revisar as duas versões antes de decidir.';

  @override
  String get savedOffline =>
      'Guardado neste aparelho. Sincronização quando o sinal voltar.';

  @override
  String get newOrder => 'Nova ordem';

  @override
  String get orderTitle => 'Serviço';

  @override
  String get client => 'Cliente';

  @override
  String get equipment => 'Equipamento';

  @override
  String get scheduledDate => 'Data';

  @override
  String get scheduledTime => 'Hora';

  @override
  String get priority => 'Prioridade';

  @override
  String get description => 'Detalhes';

  @override
  String get checklist => 'Checklist';

  @override
  String get addChecklistItem => 'Adicionar item';

  @override
  String get photosBefore => 'Fotos de antes';

  @override
  String get photosAfter => 'Fotos de depois';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get chooseGallery => 'Escolher da galeria';

  @override
  String get signature => 'Assinatura do cliente';

  @override
  String get signHere => 'Assine aqui com o dedo';

  @override
  String get signedBy => 'Assinado por';

  @override
  String get clear => 'Limpar';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get partsUsed => 'Peças utilizadas';

  @override
  String get addPart => 'Adicionar peça';

  @override
  String get travelTime => 'Deslocamento (min)';

  @override
  String get executionTime => 'Execução (min)';

  @override
  String get statusScheduled => 'Agendada';

  @override
  String get statusOnTheWay => 'A caminho';

  @override
  String get statusWorking => 'Em execução';

  @override
  String get statusPaused => 'Pausada';

  @override
  String get statusDone => 'Concluída';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get iAmOnTheWay => 'A caminho';

  @override
  String get iStarted => 'Iniciar serviço';

  @override
  String get iPause => 'Pausar';

  @override
  String get iFinish => 'Concluir serviço';

  @override
  String get openMap => 'Abrir no mapa';

  @override
  String get newClient => 'Novo cliente';

  @override
  String get clientName => 'Nome do cliente';

  @override
  String get address => 'Endereço';

  @override
  String get phone => 'Telefone';

  @override
  String get facadePhoto => 'Foto da fachada';

  @override
  String get equipments => 'Equipamentos';

  @override
  String get newEquipment => 'Novo equipamento';

  @override
  String get brand => 'Marca';

  @override
  String get model => 'Modelo';

  @override
  String get serial => 'Número de série';

  @override
  String get equipmentPhoto => 'Foto do equipamento';

  @override
  String get parts => 'Peças';

  @override
  String get newPart => 'Nova peça';

  @override
  String get sku => 'SKU';

  @override
  String get stockQty => 'Em estoque';

  @override
  String get minStock => 'Mínimo';

  @override
  String get price => 'Preço';

  @override
  String get lowStock => 'Estoque baixo';

  @override
  String get quotes => 'Orçamentos';

  @override
  String get newQuote => 'Novo orçamento';

  @override
  String get approvalLink => 'Link de aprovação do cliente';

  @override
  String get charges => 'Cobranças';

  @override
  String get newCharge => 'Nova cobrança';

  @override
  String get amount => 'Valor';

  @override
  String get installments => 'Parcelas';

  @override
  String get method => 'Método';

  @override
  String get payPartial => 'Registrar pagamento';

  @override
  String get receipt => 'Recibo';

  @override
  String paidOf(String paid, String total) {
    return '$paid de $total pago';
  }

  @override
  String get reports => 'Relatórios';

  @override
  String get downloadOrdersCsv => 'Baixar CSV de ordens';

  @override
  String get downloadChargesCsv => 'Baixar CSV de cobranças';

  @override
  String get company => 'Empresa';

  @override
  String get logo => 'Logo';

  @override
  String get language => 'Idioma';

  @override
  String get team => 'Equipe';

  @override
  String get newUser => 'Nova pessoa';

  @override
  String get roleTechnician => 'Técnico';

  @override
  String get roleManager => 'Gestor';

  @override
  String get logout => 'Sair da conta';

  @override
  String get emptyRoute =>
      'Nenhuma ordem na rota de hoje. Adicionar a primeira.';

  @override
  String get emptyClients => 'Nenhum cliente ainda.';

  @override
  String get emptyStock => 'Nenhuma peça ainda.';

  @override
  String get emptyCharges => 'Nenhuma cobrança ainda.';

  @override
  String get emptyDayOrders => 'Nenhuma ordem neste dia.';

  @override
  String get emptyEquipments => 'Nenhum equipamento ainda.';

  @override
  String get emptyQuotes => 'Nenhum orçamento ainda.';

  @override
  String get copyPix => 'Copiar Pix';

  @override
  String get moreActions => 'Mais ações';

  @override
  String get noResults => 'Nada encontrado para esta busca.';

  @override
  String get openCheckout => 'Abrir checkout';

  @override
  String get pixCopied => 'Pix copiado.';

  @override
  String get searchClients => 'Buscar por nome';

  @override
  String get searchParts => 'Buscar por nome ou SKU';

  @override
  String get loading => 'Carregando…';

  @override
  String get errorGeneric => 'Algo deu errado. Tentar de novo.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get select => 'Selecionar';

  @override
  String get none => 'Nenhum';

  @override
  String get today => 'Hoje';

  @override
  String get search => 'Buscar';

  @override
  String get demoNote => 'Dados de demonstração, fictícios';

  @override
  String get landingSupport =>
      'Rota numerada, ficha completa e cobrança — mesmo sem sinal.';

  @override
  String get howOfflineWorks => 'Como funciona sem sinal';

  @override
  String get offlineProofLabel => 'Sem sinal — guardado neste aparelho';

  @override
  String get syncedProofLabel => 'Sinal de volta — sincronizado';

  @override
  String get simulateSignal => 'Simular retorno do sinal';

  @override
  String get simulateOffline => 'Simular queda de sinal';

  @override
  String stopLabel(int number) {
    return 'Parada $number';
  }

  @override
  String get prevStop => 'Parada anterior';

  @override
  String get nextStop => 'Próxima parada';

  @override
  String get demoStop1Service => 'Manutenção preventiva do split da loja';

  @override
  String get demoStop2Service => 'Troca de capacitor do condensador';

  @override
  String get demoStop3Service => 'Instalação de split 12.000 BTU';

  @override
  String get demoStop4Service => 'Reparo de vazamento na tubulação';

  @override
  String get demoCheck1 => 'Conferir energia e disjuntor';

  @override
  String get demoCheck2 => 'Fotografar antes do serviço';

  @override
  String get demoCheck3 => 'Testar com o cliente';

  @override
  String get demoPhotoTag => 'Antes e depois registrados';

  @override
  String get demoSignedTag => 'Assinatura coletada na tela';

  @override
  String get demoChargeTag => 'Pix · 3x · R\$ 380,00';

  @override
  String get demoPartsTag => 'Filtro de ar split · Capacitor 35uF';
}
