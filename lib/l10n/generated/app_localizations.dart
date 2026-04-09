import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// Application title shown in title bar and about dialog
  ///
  /// In en, this message translates to:
  /// **'GitFlowy'**
  String get appTitle;

  /// Application description in the about dialog
  ///
  /// In en, this message translates to:
  /// **'A simple and safe Git desktop client for developers who want clarity without complexity.'**
  String get appDescription;

  /// Application version string
  ///
  /// In en, this message translates to:
  /// **'1.1.0'**
  String get appVersion;

  /// File menu label
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuFile;

  /// Repository menu label
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get menuRepository;

  /// View menu label
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get menuView;

  /// Help menu label
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get menuHelp;

  /// Menu item to add a new repository
  ///
  /// In en, this message translates to:
  /// **'Add Repository'**
  String get menuAddRepository;

  /// Menu item to remove a repository
  ///
  /// In en, this message translates to:
  /// **'Remove Repository'**
  String get menuRemoveRepository;

  /// Menu item to exit the application
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get menuExit;

  /// Menu item to fetch from remote
  ///
  /// In en, this message translates to:
  /// **'Fetch'**
  String get menuFetch;

  /// Menu item to perform a safe pull
  ///
  /// In en, this message translates to:
  /// **'Pull (Safe Pull)'**
  String get menuPullSafePull;

  /// Menu item to refresh repository state
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get menuRefresh;

  /// Menu item to toggle the file explorer sidebar
  ///
  /// In en, this message translates to:
  /// **'Toggle Explorer'**
  String get menuToggleExplorer;

  /// Menu item to toggle the changes panel
  ///
  /// In en, this message translates to:
  /// **'Toggle Changes'**
  String get menuToggleChanges;

  /// Submenu label for language selection
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// Menu option to follow system locale
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get menuLanguageSystem;

  /// Menu item to show the about dialog
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get menuAbout;

  /// Button label for retrying a failed action
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get buttonTryAgain;

  /// Button label to check for remote updates
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get buttonCheckForUpdates;

  /// Button label to sync (pull) changes
  ///
  /// In en, this message translates to:
  /// **'Sync Changes'**
  String get buttonSyncChanges;

  /// Button label to open the diff viewer
  ///
  /// In en, this message translates to:
  /// **'View Changes'**
  String get buttonViewChanges;

  /// Button label to open/add a repository folder
  ///
  /// In en, this message translates to:
  /// **'Open Repository'**
  String get buttonOpenRepository;

  /// Cancel button label for dialogs
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get buttonCancel;

  /// Remove button label for dialogs
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get buttonRemove;

  /// Repository card title on the dashboard
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get labelRepository;

  /// Branch label with current branch name
  ///
  /// In en, this message translates to:
  /// **'Branch: {branchName}'**
  String labelBranch(String branchName);

  /// Changed files card title on the dashboard
  ///
  /// In en, this message translates to:
  /// **'Changed Files'**
  String get labelChangedFiles;

  /// Title for the local changes / diff viewer panel
  ///
  /// In en, this message translates to:
  /// **'Local Changes'**
  String get labelLocalChanges;

  /// Title for the incoming commits panel
  ///
  /// In en, this message translates to:
  /// **'Incoming Updates'**
  String get labelIncomingUpdates;

  /// Section header for the file explorer
  ///
  /// In en, this message translates to:
  /// **'EXPLORER'**
  String get labelExplorer;

  /// Section header for the repository switcher
  ///
  /// In en, this message translates to:
  /// **'REPOSITORIES'**
  String get labelRepositories;

  /// Button label when there are no incoming updates
  ///
  /// In en, this message translates to:
  /// **'No Incoming Updates'**
  String get labelNoIncomingUpdates;

  /// Button label showing incoming updates count
  ///
  /// In en, this message translates to:
  /// **'Incoming Updates ({count})'**
  String labelIncomingUpdatesCount(int count);

  /// Message when no repository is selected
  ///
  /// In en, this message translates to:
  /// **'No repository selected'**
  String get messageNoRepositorySelected;

  /// Hint message on empty dashboard
  ///
  /// In en, this message translates to:
  /// **'Add a repository from the File menu to get started.'**
  String get messageAddRepositoryHint;

  /// Sidebar message when no repositories added
  ///
  /// In en, this message translates to:
  /// **'Add a repository to get started'**
  String get messageAddRepositoryToStart;

  /// Snackbar message after successful fetch
  ///
  /// In en, this message translates to:
  /// **'Successfully checked for updates.'**
  String get messageSuccessfullyCheckedForUpdates;

  /// Warning when merge conflicts are detected
  ///
  /// In en, this message translates to:
  /// **'Conflicts detected — please resolve before continuing'**
  String get messageConflictsDetected;

  /// Title when working tree is clean
  ///
  /// In en, this message translates to:
  /// **'No local changes'**
  String get messageNoLocalChanges;

  /// Subtitle when working tree is clean
  ///
  /// In en, this message translates to:
  /// **'Your working tree is clean.'**
  String get messageWorkingTreeClean;

  /// Title when there are no incoming commits
  ///
  /// In en, this message translates to:
  /// **'No incoming updates'**
  String get messageNoIncomingUpdates;

  /// Subtitle when branch is up to date
  ///
  /// In en, this message translates to:
  /// **'Your branch is up to date with the remote.'**
  String get messageBranchUpToDate;

  /// Welcome screen title
  ///
  /// In en, this message translates to:
  /// **'Welcome to GitFlowy'**
  String get messageWelcome;

  /// Welcome screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Open a folder that contains a Git project to get started.'**
  String get messageOpenFolderHint;

  /// Generic error title
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get messageSomethingWentWrong;

  /// Message shown when a diff file is binary
  ///
  /// In en, this message translates to:
  /// **'Binary file — cannot display changes'**
  String get messageBinaryFile;

  /// Empty state for file viewer panel
  ///
  /// In en, this message translates to:
  /// **'Select a file to view'**
  String get messageSelectFileToView;

  /// Message when a folder has no files
  ///
  /// In en, this message translates to:
  /// **'Empty directory'**
  String get messageEmptyDirectory;

  /// Message when folder children fail to load
  ///
  /// In en, this message translates to:
  /// **'Error loading'**
  String get messageErrorLoading;

  /// Message when workspace has no repositories
  ///
  /// In en, this message translates to:
  /// **'No repositories'**
  String get messageNoRepositories;

  /// Number of files changed in the diff view
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file changed} other{{count} files changed}}'**
  String filesChangedCount(int count);

  /// File count label on the changed files card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file} other{{count} files}}'**
  String fileCount(int count);

  /// Number of incoming updates from the remote
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 update available from the remote} other{{count} updates available from the remote}}'**
  String updatesAvailableCount(int count);

  /// Pluralized commit count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 commit} other{{count} commits}}'**
  String commitCount(int count);

  /// Message when branch is behind remote
  ///
  /// In en, this message translates to:
  /// **'Your branch is behind by {count} {count, plural, one{commit} other{commits}}'**
  String commitsBehind(int count);

  /// Title for the file picker dialog
  ///
  /// In en, this message translates to:
  /// **'Select a Git repository folder'**
  String get dialogSelectGitFolder;

  /// Title for the remove repository confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Remove Repository'**
  String get dialogRemoveRepositoryTitle;

  /// Content of the remove repository confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from your workspace?\nThis will not delete any files on disk.'**
  String dialogRemoveRepositoryContent(String name);

  /// Error when selected folder is not a Git repository
  ///
  /// In en, this message translates to:
  /// **'This folder is not a Git project. Please select a folder that contains a Git repository.'**
  String get errorNotGitRepository;

  /// Tooltip for refresh buttons
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get tooltipRefresh;

  /// Tooltip for the back to dashboard button
  ///
  /// In en, this message translates to:
  /// **'Back to Dashboard'**
  String get tooltipBackToDashboard;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
