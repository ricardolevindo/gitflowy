// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'GitFlowy';

  @override
  String get appDescription =>
      'Un cliente Git de escritorio simple y seguro para desarrolladores que quieren claridad sin complejidad.';

  @override
  String get appVersion => '1.1.0';

  @override
  String get menuFile => 'Archivo';

  @override
  String get menuRepository => 'Repositorio';

  @override
  String get menuView => 'Ver';

  @override
  String get menuHelp => 'Ayuda';

  @override
  String get menuAddRepository => 'Añadir Repositorio';

  @override
  String get menuRemoveRepository => 'Eliminar Repositorio';

  @override
  String get menuExit => 'Salir';

  @override
  String get menuFetch => 'Fetch';

  @override
  String get menuPullSafePull => 'Pull (Pull Seguro)';

  @override
  String get menuRefresh => 'Actualizar';

  @override
  String get menuToggleExplorer => 'Mostrar/Ocultar Explorador';

  @override
  String get menuToggleChanges => 'Mostrar/Ocultar Cambios';

  @override
  String get menuLanguage => 'Idioma';

  @override
  String get menuLanguageSystem => 'Predeterminado del Sistema';

  @override
  String get menuAbout => 'Acerca de';

  @override
  String get buttonTryAgain => 'Reintentar';

  @override
  String get buttonCheckForUpdates => 'Buscar Actualizaciones';

  @override
  String get buttonSyncChanges => 'Sincronizar Cambios';

  @override
  String get buttonViewChanges => 'Ver Cambios';

  @override
  String get buttonOpenRepository => 'Abrir Repositorio';

  @override
  String get buttonCancel => 'Cancelar';

  @override
  String get buttonRemove => 'Eliminar';

  @override
  String get labelRepository => 'Repositorio';

  @override
  String labelBranch(String branchName) {
    return 'Rama: $branchName';
  }

  @override
  String get labelChangedFiles => 'Archivos Modificados';

  @override
  String get labelLocalChanges => 'Cambios Locales';

  @override
  String get labelIncomingUpdates => 'Actualizaciones Entrantes';

  @override
  String get labelExplorer => 'EXPLORADOR';

  @override
  String get labelRepositories => 'REPOSITORIOS';

  @override
  String get labelNoIncomingUpdates => 'Sin Actualizaciones Entrantes';

  @override
  String labelIncomingUpdatesCount(int count) {
    return 'Actualizaciones Entrantes ($count)';
  }

  @override
  String get messageNoRepositorySelected => 'Ningún repositorio seleccionado';

  @override
  String get messageAddRepositoryHint =>
      'Añade un repositorio desde el menú Archivo para comenzar.';

  @override
  String get messageAddRepositoryToStart =>
      'Añade un repositorio para comenzar';

  @override
  String get messageSuccessfullyCheckedForUpdates =>
      'Búsqueda de actualizaciones completada con éxito.';

  @override
  String get messageConflictsDetected =>
      'Conflictos detectados — resuélvelos antes de continuar';

  @override
  String get messageNoLocalChanges => 'Sin cambios locales';

  @override
  String get messageWorkingTreeClean => 'Tu árbol de trabajo está limpio.';

  @override
  String get messageNoIncomingUpdates => 'Sin actualizaciones entrantes';

  @override
  String get messageBranchUpToDate => 'Tu rama está actualizada con el remoto.';

  @override
  String get messageWelcome => 'Bienvenido a GitFlowy';

  @override
  String get messageOpenFolderHint =>
      'Abre una carpeta que contenga un proyecto Git para comenzar.';

  @override
  String get messageSomethingWentWrong => 'Algo salió mal';

  @override
  String get messageBinaryFile =>
      'Archivo binario — no se pueden mostrar los cambios';

  @override
  String get messageSelectFileToView => 'Selecciona un archivo para ver';

  @override
  String get messageEmptyDirectory => 'Directorio vacío';

  @override
  String get messageErrorLoading => 'Error al cargar';

  @override
  String get messageNoRepositories => 'Sin repositorios';

  @override
  String filesChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos modificados',
      one: '1 archivo modificado',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String updatesAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizaciones disponibles del remoto',
      one: '1 actualización disponible del remoto',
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
    return 'Tu rama está $count $_temp0 por detrás';
  }

  @override
  String get dialogSelectGitFolder => 'Seleccionar carpeta de repositorio Git';

  @override
  String get dialogRemoveRepositoryTitle => 'Eliminar Repositorio';

  @override
  String dialogRemoveRepositoryContent(String name) {
    return '¿Eliminar \"$name\" de tu workspace?\nEsto no borrará ningún archivo del disco.';
  }

  @override
  String get errorNotGitRepository =>
      'Esta carpeta no es un proyecto Git. Selecciona una carpeta que contenga un repositorio Git.';

  @override
  String get tooltipRefresh => 'Actualizar';

  @override
  String get tooltipBackToDashboard => 'Volver al Panel';
}
