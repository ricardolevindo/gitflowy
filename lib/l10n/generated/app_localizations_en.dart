// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GitFlowy';

  @override
  String get appDescription =>
      'A simple and safe Git desktop client for developers who want clarity without complexity.';

  @override
  String get appVersion => '1.1.0';

  @override
  String get menuFile => 'File';

  @override
  String get menuRepository => 'Repository';

  @override
  String get menuView => 'View';

  @override
  String get menuHelp => 'Help';

  @override
  String get menuAddRepository => 'Add Repository';

  @override
  String get menuRemoveRepository => 'Remove Repository';

  @override
  String get menuExit => 'Exit';

  @override
  String get menuFetch => 'Fetch';

  @override
  String get menuPullSafePull => 'Pull (Safe Pull)';

  @override
  String get menuRefresh => 'Refresh';

  @override
  String get menuToggleExplorer => 'Toggle Explorer';

  @override
  String get menuToggleChanges => 'Toggle Changes';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuLanguageSystem => 'System Default';

  @override
  String get menuAbout => 'About';

  @override
  String get buttonTryAgain => 'Try Again';

  @override
  String get buttonCheckForUpdates => 'Check for Updates';

  @override
  String get buttonSyncChanges => 'Sync Changes';

  @override
  String get buttonViewChanges => 'View Changes';

  @override
  String get buttonOpenRepository => 'Open Repository';

  @override
  String get buttonCancel => 'Cancel';

  @override
  String get buttonRemove => 'Remove';

  @override
  String get labelRepository => 'Repository';

  @override
  String labelBranch(String branchName) {
    return 'Branch: $branchName';
  }

  @override
  String get labelChangedFiles => 'Changed Files';

  @override
  String get labelLocalChanges => 'Local Changes';

  @override
  String get labelIncomingUpdates => 'Incoming Updates';

  @override
  String get labelExplorer => 'EXPLORER';

  @override
  String get labelRepositories => 'REPOSITORIES';

  @override
  String get labelNoIncomingUpdates => 'No Incoming Updates';

  @override
  String labelIncomingUpdatesCount(int count) {
    return 'Incoming Updates ($count)';
  }

  @override
  String get messageNoRepositorySelected => 'No repository selected';

  @override
  String get messageAddRepositoryHint =>
      'Add a repository from the File menu to get started.';

  @override
  String get messageAddRepositoryToStart => 'Add a repository to get started';

  @override
  String get messageSuccessfullyCheckedForUpdates =>
      'Successfully checked for updates.';

  @override
  String get messageConflictsDetected =>
      'Conflicts detected — please resolve before continuing';

  @override
  String get messageNoLocalChanges => 'No local changes';

  @override
  String get messageWorkingTreeClean => 'Your working tree is clean.';

  @override
  String get messageNoIncomingUpdates => 'No incoming updates';

  @override
  String get messageBranchUpToDate =>
      'Your branch is up to date with the remote.';

  @override
  String get messageWelcome => 'Welcome to GitFlowy';

  @override
  String get messageOpenFolderHint =>
      'Open a folder that contains a Git project to get started.';

  @override
  String get messageSomethingWentWrong => 'Something went wrong';

  @override
  String get messageBinaryFile => 'Binary file — cannot display changes';

  @override
  String get messageSelectFileToView => 'Select a file to view';

  @override
  String get messageEmptyDirectory => 'Empty directory';

  @override
  String get messageErrorLoading => 'Error loading';

  @override
  String get messageNoRepositories => 'No repositories';

  @override
  String filesChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files changed',
      one: '1 file changed',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String updatesAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates available from the remote',
      one: '1 update available from the remote',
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
    return 'Your branch is behind by $count $_temp0';
  }

  @override
  String get dialogSelectGitFolder => 'Select a Git repository folder';

  @override
  String get dialogRemoveRepositoryTitle => 'Remove Repository';

  @override
  String dialogRemoveRepositoryContent(String name) {
    return 'Remove \"$name\" from your workspace?\nThis will not delete any files on disk.';
  }

  @override
  String get errorNotGitRepository =>
      'This folder is not a Git project. Please select a folder that contains a Git repository.';

  @override
  String get tooltipRefresh => 'Refresh';

  @override
  String get tooltipBackToDashboard => 'Back to Dashboard';
}
