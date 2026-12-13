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
  String get landingTitle => 'Meu dia na rua, numa ficha só';

  @override
  String get landingBody =>
      'Vejo minha rota, abro cada ficha, marco o checklist, fotografo antes e depois, colho a assinatura e cobro — mesmo sem internet. Quando o sinal volta, sincronizo tudo.';

  @override
  String get landingRoute => 'Rota de hoje';

  @override
  String get startNow => 'Eu começo agora';

  @override
  String get iHaveAccount => 'Já tenho conta';

  @override
  String get loginTitle => 'Entro na minha rota';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get enter => 'Entrar';

  @override
  String get createAccount => 'Crio a conta da minha empresa';

  @override
  String get companyName => 'Nome da empresa';

  @override
  String get yourName => 'Meu nome';

  @override
  String get forgotPassword => 'Esqueci minha senha';

  @override
  String get recoverTitle => 'Recupero minha senha';

  @override
  String get recoverBody =>
      'Informo meu e-mail e recebo um link para escolher uma nova senha.';

  @override
  String get sendRecovery => 'Enviar o link para mim';

  @override
  String get recoverySent =>
      'Se este e-mail tiver conta, o link já está a caminho.';

  @override
  String get back => 'Voltar';

  @override
  String get routeToday => 'Minha rota';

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
  String get syncNow => 'Sincronizo agora';

  @override
  String get syncedOk => 'Tudo sincronizado.';

  @override
  String get conflictTitle => 'Conflito de sincronização';

  @override
  String get conflictBody =>
      'Esta ficha mudou no servidor enquanto eu trabalhava offline. Reviso as duas versões antes de decidir.';

  @override
  String get savedOffline =>
      'Guardado neste aparelho. Sincronizo quando o sinal voltar.';

  @override
  String get newOrder => 'Nova ordem';

  @override
  String get orderTitle => 'O que vou fazer?';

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
  String get takePhoto => 'Tiro uma foto';

  @override
  String get chooseGallery => 'Escolho da galeria';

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
  String get partsUsed => 'Peças que usei';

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
  String get iAmOnTheWay => 'Estou a caminho';

  @override
  String get iStarted => 'Comecei o serviço';

  @override
  String get iPause => 'Pauso';

  @override
  String get iFinish => 'Concluí o serviço';

  @override
  String get openMap => 'Abrir no meu mapa';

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
  String get payPartial => 'Registro um pagamento';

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
  String get logout => 'Saio da conta';

  @override
  String get emptyRoute =>
      'Nenhuma ordem na minha rota de hoje. Adiciono a primeira.';

  @override
  String get emptyClients => 'Nenhum cliente ainda.';

  @override
  String get emptyStock => 'Nenhuma peça ainda.';

  @override
  String get loading => 'Carregando…';

  @override
  String get errorGeneric => 'Algo deu errado. Tento de novo.';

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
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appName => 'Orvik';

  @override
  String get tagline => 'Ordens de serviço de campo que funcionam sem sinal';

  @override
  String get landingTitle => 'Meu dia na rua, numa ficha só';

  @override
  String get landingBody =>
      'Vejo minha rota, abro cada ficha, marco o checklist, fotografo antes e depois, colho a assinatura e cobro — mesmo sem internet. Quando o sinal volta, sincronizo tudo.';

  @override
  String get landingRoute => 'Rota de hoje';

  @override
  String get startNow => 'Eu começo agora';

  @override
  String get iHaveAccount => 'Já tenho conta';

  @override
  String get loginTitle => 'Entro na minha rota';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get enter => 'Entrar';

  @override
  String get createAccount => 'Crio a conta da minha empresa';

  @override
  String get companyName => 'Nome da empresa';

  @override
  String get yourName => 'Meu nome';

  @override
  String get forgotPassword => 'Esqueci minha senha';

  @override
  String get recoverTitle => 'Recupero minha senha';

  @override
  String get recoverBody =>
      'Informo meu e-mail e recebo um link para escolher uma nova senha.';

  @override
  String get sendRecovery => 'Enviar o link para mim';

  @override
  String get recoverySent =>
      'Se este e-mail tiver conta, o link já está a caminho.';

  @override
  String get back => 'Voltar';

  @override
  String get routeToday => 'Minha rota';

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
  String get syncNow => 'Sincronizo agora';

  @override
  String get syncedOk => 'Tudo sincronizado.';

  @override
  String get conflictTitle => 'Conflito de sincronização';

  @override
  String get conflictBody =>
      'Esta ficha mudou no servidor enquanto eu trabalhava offline. Reviso as duas versões antes de decidir.';

  @override
  String get savedOffline =>
      'Guardado neste aparelho. Sincronizo quando o sinal voltar.';

  @override
  String get newOrder => 'Nova ordem';

  @override
  String get orderTitle => 'O que vou fazer?';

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
  String get takePhoto => 'Tiro uma foto';

  @override
  String get chooseGallery => 'Escolho da galeria';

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
  String get partsUsed => 'Peças que usei';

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
  String get iAmOnTheWay => 'Estou a caminho';

  @override
  String get iStarted => 'Comecei o serviço';

  @override
  String get iPause => 'Pauso';

  @override
  String get iFinish => 'Concluí o serviço';

  @override
  String get openMap => 'Abrir no meu mapa';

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
  String get payPartial => 'Registro um pagamento';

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
  String get logout => 'Saio da conta';

  @override
  String get emptyRoute =>
      'Nenhuma ordem na minha rota de hoje. Adiciono a primeira.';

  @override
  String get emptyClients => 'Nenhum cliente ainda.';

  @override
  String get emptyStock => 'Nenhuma peça ainda.';

  @override
  String get loading => 'Carregando…';

  @override
  String get errorGeneric => 'Algo deu errado. Tento de novo.';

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
}
