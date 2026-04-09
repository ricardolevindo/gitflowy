// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'GitFlowy';

  @override
  String get appDescription =>
      'Um cliente Git desktop simples e seguro para desenvolvedores que querem clareza sem complexidade.';

  @override
  String get appVersion => '1.1.0';

  @override
  String get menuFile => 'Arquivo';

  @override
  String get menuRepository => 'Repositório';

  @override
  String get menuView => 'Visualizar';

  @override
  String get menuHelp => 'Ajuda';

  @override
  String get menuAddRepository => 'Adicionar Repositório';

  @override
  String get menuRemoveRepository => 'Remover Repositório';

  @override
  String get menuExit => 'Sair';

  @override
  String get menuFetch => 'Buscar';

  @override
  String get menuPullSafePull => 'Pull (Pull Seguro)';

  @override
  String get menuRefresh => 'Atualizar';

  @override
  String get menuToggleExplorer => 'Alternar Explorador';

  @override
  String get menuToggleChanges => 'Alternar Alterações';

  @override
  String get menuLanguage => 'Idioma';

  @override
  String get menuLanguageSystem => 'Padrão do Sistema';

  @override
  String get menuAbout => 'Sobre';

  @override
  String get buttonTryAgain => 'Tentar Novamente';

  @override
  String get buttonCheckForUpdates => 'Verificar Atualizações';

  @override
  String get buttonSyncChanges => 'Sincronizar Alterações';

  @override
  String get buttonViewChanges => 'Ver Alterações';

  @override
  String get buttonOpenRepository => 'Abrir Repositório';

  @override
  String get buttonCancel => 'Cancelar';

  @override
  String get buttonRemove => 'Remover';

  @override
  String get labelRepository => 'Repositório';

  @override
  String labelBranch(String branchName) {
    return 'Branch: $branchName';
  }

  @override
  String get labelChangedFiles => 'Arquivos Alterados';

  @override
  String get labelLocalChanges => 'Alterações Locais';

  @override
  String get labelIncomingUpdates => 'Atualizações Recebidas';

  @override
  String get labelExplorer => 'EXPLORADOR';

  @override
  String get labelRepositories => 'REPOSITÓRIOS';

  @override
  String get labelNoIncomingUpdates => 'Sem Atualizações Recebidas';

  @override
  String labelIncomingUpdatesCount(int count) {
    return 'Atualizações Recebidas ($count)';
  }

  @override
  String get messageNoRepositorySelected => 'Nenhum repositório selecionado';

  @override
  String get messageAddRepositoryHint =>
      'Adicione um repositório pelo menu Arquivo para começar.';

  @override
  String get messageAddRepositoryToStart =>
      'Adicione um repositório para começar';

  @override
  String get messageSuccessfullyCheckedForUpdates =>
      'Verificação de atualizações concluída com sucesso.';

  @override
  String get messageConflictsDetected =>
      'Conflitos detectados — resolva antes de continuar';

  @override
  String get messageNoLocalChanges => 'Sem alterações locais';

  @override
  String get messageWorkingTreeClean => 'Sua árvore de trabalho está limpa.';

  @override
  String get messageNoIncomingUpdates => 'Sem atualizações recebidas';

  @override
  String get messageBranchUpToDate =>
      'Sua branch está atualizada com o remoto.';

  @override
  String get messageWelcome => 'Bem-vindo ao GitFlowy';

  @override
  String get messageOpenFolderHint =>
      'Abra uma pasta que contenha um projeto Git para começar.';

  @override
  String get messageSomethingWentWrong => 'Algo deu errado';

  @override
  String get messageBinaryFile =>
      'Arquivo binário — não é possível exibir alterações';

  @override
  String get messageSelectFileToView => 'Selecione um arquivo para visualizar';

  @override
  String get messageEmptyDirectory => 'Diretório vazio';

  @override
  String get messageErrorLoading => 'Erro ao carregar';

  @override
  String get messageNoRepositories => 'Sem repositórios';

  @override
  String filesChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos alterados',
      one: '1 arquivo alterado',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String updatesAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações disponíveis do remoto',
      one: '1 atualização disponível do remoto',
    );
    return '$_temp0';
  }

  @override
  String commitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commits',
      one: '1 commit',
    );
    return '$_temp0';
  }

  @override
  String commitsBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'commits',
      one: 'commit',
    );
    return 'Sua branch está $count $_temp0 atrás';
  }

  @override
  String get dialogSelectGitFolder => 'Selecionar pasta de repositório Git';

  @override
  String get dialogRemoveRepositoryTitle => 'Remover Repositório';

  @override
  String dialogRemoveRepositoryContent(String name) {
    return 'Remover \"$name\" do seu workspace?\nIsso não excluirá nenhum arquivo do disco.';
  }

  @override
  String get errorNotGitRepository =>
      'Esta pasta não é um projeto Git. Selecione uma pasta que contenha um repositório Git.';

  @override
  String get tooltipRefresh => 'Atualizar';

  @override
  String get tooltipBackToDashboard => 'Voltar ao Painel';
}
