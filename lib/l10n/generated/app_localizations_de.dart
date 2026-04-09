// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'GitFlowy';

  @override
  String get appDescription =>
      'Ein einfacher und sicherer Git-Desktop-Client für Entwickler, die Klarheit ohne Komplexität wollen.';

  @override
  String get appVersion => '1.1.0';

  @override
  String get menuFile => 'Datei';

  @override
  String get menuRepository => 'Repository';

  @override
  String get menuView => 'Ansicht';

  @override
  String get menuHelp => 'Hilfe';

  @override
  String get menuAddRepository => 'Repository hinzufügen';

  @override
  String get menuRemoveRepository => 'Repository entfernen';

  @override
  String get menuExit => 'Beenden';

  @override
  String get menuFetch => 'Abrufen';

  @override
  String get menuPullSafePull => 'Pull (Sicherer Pull)';

  @override
  String get menuRefresh => 'Aktualisieren';

  @override
  String get menuToggleExplorer => 'Explorer ein-/ausblenden';

  @override
  String get menuToggleChanges => 'Änderungen ein-/ausblenden';

  @override
  String get menuLanguage => 'Sprache';

  @override
  String get menuLanguageSystem => 'Systemstandard';

  @override
  String get menuAbout => 'Über';

  @override
  String get buttonTryAgain => 'Erneut versuchen';

  @override
  String get buttonCheckForUpdates => 'Nach Updates suchen';

  @override
  String get buttonSyncChanges => 'Änderungen synchronisieren';

  @override
  String get buttonViewChanges => 'Änderungen anzeigen';

  @override
  String get buttonOpenRepository => 'Repository öffnen';

  @override
  String get buttonCancel => 'Abbrechen';

  @override
  String get buttonRemove => 'Entfernen';

  @override
  String get labelRepository => 'Repository';

  @override
  String labelBranch(String branchName) {
    return 'Branch: $branchName';
  }

  @override
  String get labelChangedFiles => 'Geänderte Dateien';

  @override
  String get labelLocalChanges => 'Lokale Änderungen';

  @override
  String get labelIncomingUpdates => 'Eingehende Aktualisierungen';

  @override
  String get labelExplorer => 'EXPLORER';

  @override
  String get labelRepositories => 'REPOSITORIES';

  @override
  String get labelNoIncomingUpdates => 'Keine eingehenden Aktualisierungen';

  @override
  String labelIncomingUpdatesCount(int count) {
    return 'Eingehende Aktualisierungen ($count)';
  }

  @override
  String get messageNoRepositorySelected => 'Kein Repository ausgewählt';

  @override
  String get messageAddRepositoryHint =>
      'Füge ein Repository über das Datei-Menü hinzu, um zu beginnen.';

  @override
  String get messageAddRepositoryToStart =>
      'Füge ein Repository hinzu, um zu beginnen';

  @override
  String get messageSuccessfullyCheckedForUpdates =>
      'Erfolgreich nach Aktualisierungen gesucht.';

  @override
  String get messageConflictsDetected =>
      'Konflikte erkannt — bitte zuerst auflösen';

  @override
  String get messageNoLocalChanges => 'Keine lokalen Änderungen';

  @override
  String get messageWorkingTreeClean => 'Dein Arbeitsverzeichnis ist sauber.';

  @override
  String get messageNoIncomingUpdates => 'Keine eingehenden Aktualisierungen';

  @override
  String get messageBranchUpToDate =>
      'Dein Branch ist auf dem neuesten Stand mit dem Remote.';

  @override
  String get messageWelcome => 'Willkommen bei GitFlowy';

  @override
  String get messageOpenFolderHint =>
      'Öffne einen Ordner mit einem Git-Projekt, um zu beginnen.';

  @override
  String get messageSomethingWentWrong => 'Etwas ist schiefgelaufen';

  @override
  String get messageBinaryFile =>
      'Binärdatei — Änderungen können nicht angezeigt werden';

  @override
  String get messageSelectFileToView => 'Datei zum Anzeigen auswählen';

  @override
  String get messageEmptyDirectory => 'Leeres Verzeichnis';

  @override
  String get messageErrorLoading => 'Fehler beim Laden';

  @override
  String get messageNoRepositories => 'Keine Repositories';

  @override
  String filesChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien geändert',
      one: '1 Datei geändert',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$_temp0';
  }

  @override
  String updatesAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktualisierungen vom Remote verfügbar',
      one: '1 Aktualisierung vom Remote verfügbar',
    );
    return '$_temp0';
  }

  @override
  String commitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Commits',
      one: '1 Commit',
    );
    return '$_temp0';
  }

  @override
  String commitsBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Commits',
      one: 'Commit',
    );
    return 'Dein Branch ist $count $_temp0 hinter dem Remote';
  }

  @override
  String get dialogSelectGitFolder => 'Git-Repository-Ordner auswählen';

  @override
  String get dialogRemoveRepositoryTitle => 'Repository entfernen';

  @override
  String dialogRemoveRepositoryContent(String name) {
    return '\"$name\" aus deinem Workspace entfernen?\nDies löscht keine Dateien auf der Festplatte.';
  }

  @override
  String get errorNotGitRepository =>
      'Dieser Ordner ist kein Git-Projekt. Bitte wähle einen Ordner, der ein Git-Repository enthält.';

  @override
  String get tooltipRefresh => 'Aktualisieren';

  @override
  String get tooltipBackToDashboard => 'Zurück zum Dashboard';
}
