// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'GitFlowy';

  @override
  String get appDescription =>
      'Un client Git desktop semplice e sicuro per sviluppatori che desiderano chiarezza senza complessità.';

  @override
  String get appVersion => '1.1.0';

  @override
  String get menuFile => 'File';

  @override
  String get menuRepository => 'Repository';

  @override
  String get menuView => 'Vista';

  @override
  String get menuHelp => 'Aiuto';

  @override
  String get menuAddRepository => 'Aggiungi Repository';

  @override
  String get menuRemoveRepository => 'Rimuovi Repository';

  @override
  String get menuExit => 'Esci';

  @override
  String get menuFetch => 'Fetch';

  @override
  String get menuPullSafePull => 'Pull (Pull Sicuro)';

  @override
  String get menuRefresh => 'Aggiorna';

  @override
  String get menuToggleExplorer => 'Mostra/Nascondi Esplora';

  @override
  String get menuToggleChanges => 'Mostra/Nascondi Modifiche';

  @override
  String get menuLanguage => 'Lingua';

  @override
  String get menuLanguageSystem => 'Predefinito di Sistema';

  @override
  String get menuAbout => 'Informazioni';

  @override
  String get buttonTryAgain => 'Riprova';

  @override
  String get buttonCheckForUpdates => 'Controlla Aggiornamenti';

  @override
  String get buttonSyncChanges => 'Sincronizza Modifiche';

  @override
  String get buttonViewChanges => 'Visualizza Modifiche';

  @override
  String get buttonOpenRepository => 'Apri Repository';

  @override
  String get buttonCancel => 'Annulla';

  @override
  String get buttonRemove => 'Rimuovi';

  @override
  String get labelRepository => 'Repository';

  @override
  String labelBranch(String branchName) {
    return 'Branch: $branchName';
  }

  @override
  String get labelChangedFiles => 'File Modificati';

  @override
  String get labelLocalChanges => 'Modifiche Locali';

  @override
  String get labelIncomingUpdates => 'Aggiornamenti in Arrivo';

  @override
  String get labelExplorer => 'ESPLORA';

  @override
  String get labelRepositories => 'REPOSITORY';

  @override
  String get labelNoIncomingUpdates => 'Nessun Aggiornamento in Arrivo';

  @override
  String labelIncomingUpdatesCount(int count) {
    return 'Aggiornamenti in Arrivo ($count)';
  }

  @override
  String get messageNoRepositorySelected => 'Nessun repository selezionato';

  @override
  String get messageAddRepositoryHint =>
      'Aggiungi un repository dal menu File per iniziare.';

  @override
  String get messageAddRepositoryToStart =>
      'Aggiungi un repository per iniziare';

  @override
  String get messageSuccessfullyCheckedForUpdates =>
      'Controllo aggiornamenti completato con successo.';

  @override
  String get messageConflictsDetected =>
      'Conflitti rilevati — risolvili prima di continuare';

  @override
  String get messageNoLocalChanges => 'Nessuna modifica locale';

  @override
  String get messageWorkingTreeClean => 'Il tuo albero di lavoro è pulito.';

  @override
  String get messageNoIncomingUpdates => 'Nessun aggiornamento in arrivo';

  @override
  String get messageBranchUpToDate =>
      'Il tuo branch è aggiornato con il remoto.';

  @override
  String get messageWelcome => 'Benvenuto in GitFlowy';

  @override
  String get messageOpenFolderHint =>
      'Apri una cartella che contiene un progetto Git per iniziare.';

  @override
  String get messageSomethingWentWrong => 'Qualcosa è andato storto';

  @override
  String get messageBinaryFile =>
      'File binario — impossibile visualizzare le modifiche';

  @override
  String get messageSelectFileToView => 'Seleziona un file da visualizzare';

  @override
  String get messageEmptyDirectory => 'Cartella vuota';

  @override
  String get messageErrorLoading => 'Errore nel caricamento';

  @override
  String get messageNoRepositories => 'Nessun repository';

  @override
  String filesChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file modificati',
      one: '1 file modificato',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String updatesAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiornamenti disponibili dal remoto',
      one: '1 aggiornamento disponibile dal remoto',
    );
    return '$_temp0';
  }

  @override
  String commitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commit',
      one: '1 commit',
    );
    return '$_temp0';
  }

  @override
  String commitsBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'commit',
      one: 'commit',
    );
    return 'Il tuo branch è indietro di $count $_temp0';
  }

  @override
  String get dialogSelectGitFolder =>
      'Seleziona una cartella di repository Git';

  @override
  String get dialogRemoveRepositoryTitle => 'Rimuovi Repository';

  @override
  String dialogRemoveRepositoryContent(String name) {
    return 'Rimuovere \"$name\" dal tuo workspace?\nQuesto non eliminerà alcun file dal disco.';
  }

  @override
  String get errorNotGitRepository =>
      'Questa cartella non è un progetto Git. Seleziona una cartella che contenga un repository Git.';

  @override
  String get tooltipRefresh => 'Aggiorna';

  @override
  String get tooltipBackToDashboard => 'Torna alla Dashboard';
}
