// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'GitFlowy';

  @override
  String get appDescription =>
      'Un client Git de bureau simple et sûr pour les développeurs qui veulent de la clarté sans complexité.';

  @override
  String get appVersion => '1.1.0';

  @override
  String get menuFile => 'Fichier';

  @override
  String get menuRepository => 'Dépôt';

  @override
  String get menuView => 'Affichage';

  @override
  String get menuHelp => 'Aide';

  @override
  String get menuAddRepository => 'Ajouter un dépôt';

  @override
  String get menuRemoveRepository => 'Supprimer le dépôt';

  @override
  String get menuExit => 'Quitter';

  @override
  String get menuFetch => 'Récupérer';

  @override
  String get menuPullSafePull => 'Pull (Pull sécurisé)';

  @override
  String get menuRefresh => 'Actualiser';

  @override
  String get menuToggleExplorer => 'Afficher/Masquer l\'explorateur';

  @override
  String get menuToggleChanges => 'Afficher/Masquer les modifications';

  @override
  String get menuLanguage => 'Langue';

  @override
  String get menuLanguageSystem => 'Par défaut du système';

  @override
  String get menuAbout => 'À propos';

  @override
  String get buttonTryAgain => 'Réessayer';

  @override
  String get buttonCheckForUpdates => 'Vérifier les mises à jour';

  @override
  String get buttonSyncChanges => 'Synchroniser les modifications';

  @override
  String get buttonViewChanges => 'Voir les modifications';

  @override
  String get buttonOpenRepository => 'Ouvrir un dépôt';

  @override
  String get buttonCancel => 'Annuler';

  @override
  String get buttonRemove => 'Supprimer';

  @override
  String get labelRepository => 'Dépôt';

  @override
  String labelBranch(String branchName) {
    return 'Branche : $branchName';
  }

  @override
  String get labelChangedFiles => 'Fichiers modifiés';

  @override
  String get labelLocalChanges => 'Modifications locales';

  @override
  String get labelIncomingUpdates => 'Mises à jour entrantes';

  @override
  String get labelExplorer => 'EXPLORATEUR';

  @override
  String get labelRepositories => 'DÉPÔTS';

  @override
  String get labelNoIncomingUpdates => 'Aucune mise à jour entrante';

  @override
  String labelIncomingUpdatesCount(int count) {
    return 'Mises à jour entrantes ($count)';
  }

  @override
  String get messageNoRepositorySelected => 'Aucun dépôt sélectionné';

  @override
  String get messageAddRepositoryHint =>
      'Ajoutez un dépôt depuis le menu Fichier pour commencer.';

  @override
  String get messageAddRepositoryToStart => 'Ajoutez un dépôt pour commencer';

  @override
  String get messageSuccessfullyCheckedForUpdates =>
      'Vérification des mises à jour réussie.';

  @override
  String get messageConflictsDetected =>
      'Conflits détectés — veuillez les résoudre avant de continuer';

  @override
  String get messageNoLocalChanges => 'Aucune modification locale';

  @override
  String get messageWorkingTreeClean => 'Votre arbre de travail est propre.';

  @override
  String get messageNoIncomingUpdates => 'Aucune mise à jour entrante';

  @override
  String get messageBranchUpToDate =>
      'Votre branche est à jour avec le dépôt distant.';

  @override
  String get messageWelcome => 'Bienvenue dans GitFlowy';

  @override
  String get messageOpenFolderHint =>
      'Ouvrez un dossier contenant un projet Git pour commencer.';

  @override
  String get messageSomethingWentWrong => 'Une erreur est survenue';

  @override
  String get messageBinaryFile =>
      'Fichier binaire — impossible d\'afficher les modifications';

  @override
  String get messageSelectFileToView => 'Sélectionnez un fichier à afficher';

  @override
  String get messageEmptyDirectory => 'Dossier vide';

  @override
  String get messageErrorLoading => 'Erreur de chargement';

  @override
  String get messageNoRepositories => 'Aucun dépôt';

  @override
  String filesChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers modifiés',
      one: '1 fichier modifié',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String updatesAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mises à jour disponibles depuis le distant',
      one: '1 mise à jour disponible depuis le distant',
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
    return 'Votre branche est en retard de $count $_temp0';
  }

  @override
  String get dialogSelectGitFolder => 'Sélectionner un dossier de dépôt Git';

  @override
  String get dialogRemoveRepositoryTitle => 'Supprimer le dépôt';

  @override
  String dialogRemoveRepositoryContent(String name) {
    return 'Supprimer « $name » de votre espace de travail ?\nCela ne supprimera aucun fichier sur le disque.';
  }

  @override
  String get errorNotGitRepository =>
      'Ce dossier n\'est pas un projet Git. Veuillez sélectionner un dossier contenant un dépôt Git.';

  @override
  String get tooltipRefresh => 'Actualiser';

  @override
  String get tooltipBackToDashboard => 'Retour au tableau de bord';
}
