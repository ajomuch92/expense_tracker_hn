import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

/// Lightweight, dependency-free localization for the app.
///
/// We keep this hand-rolled (instead of the flutter_localizations /
/// gen-l10n toolchain) so the strings can be edited directly without
/// running codegen. Supported locales: Spanish (es, default) and
/// English (en).
class AppStrings {
  AppStrings._();

  static const Map<String, Map<String, String>> _values = {
    'appTitle': {'es': 'Mis Finanzas', 'en': 'My Finances'},
    'home': {'es': 'Home', 'en': 'Home'},
    'categories': {'es': 'Categorías', 'en': 'Categories'},
    'settings': {'es': 'Settings', 'en': 'Settings'},
    'myExpenses': {'es': 'Mis Gastos', 'en': 'My Expenses'},
    'lastWeek': {'es': 'Última semana', 'en': 'Last week'},
    'lastMonth': {'es': 'Último mes', 'en': 'Last month'},
    'thisMonth': {'es': 'Este mes', 'en': 'This month'},
    'custom': {'es': 'Personalizado', 'en': 'Custom'},
    'total': {'es': 'TOTAL', 'en': 'TOTAL'},
    'recentTransactions': {
      'es': 'Transacciones Recientes',
      'en': 'Recent Transactions',
    },
    'viewAsList': {'es': 'Ver como lista', 'en': 'View as list'},
    'groupByCategory': {
      'es': 'Agrupar por categoría',
      'en': 'Group by category',
    },
    'seeAll': {'es': 'Ver todo', 'en': 'See all'},
    'allTransactions': {
      'es': 'Todas las Transacciones',
      'en': 'All Transactions',
    },
    'transactions': {'es': 'transacciones', 'en': 'transactions'},
    'noTransactions': {
      'es': 'No hay transacciones en este período',
      'en': 'No transactions in this period',
    },
    'newExpense': {'es': 'Nuevo Gasto', 'en': 'New Expense'},
    'editExpense': {'es': 'Editar Gasto', 'en': 'Edit Expense'},
    'amount': {'es': 'IMPORTE', 'en': 'AMOUNT'},
    'category': {'es': 'CATEGORÍA', 'en': 'CATEGORY'},
    'selectCategory': {'es': 'Seleccionar categoría', 'en': 'Select category'},
    'date': {'es': 'FECHA', 'en': 'DATE'},
    'notes': {'es': 'OBSERVACIONES', 'en': 'NOTES'},
    'notesHint': {
      'es': '¿En qué gastaste este dinero?',
      'en': 'What did you spend this money on?',
    },
    'ticket': {'es': 'Ticket', 'en': 'Receipt'},
    'location': {'es': 'Ubicación', 'en': 'Location'},
    'saveExpense': {'es': 'Guardar Gasto', 'en': 'Save Expense'},
    'newCategory': {'es': 'Nueva Categoría', 'en': 'New Category'},
    'editCategory': {'es': 'Editar Categoría', 'en': 'Edit Category'},
    'categoryName': {'es': 'Nombre de la Categoría', 'en': 'Category Name'},
    'categoryNameHint': {
      'es': 'Ej. Restaurantes, Gimnasio...',
      'en': 'E.g. Restaurants, Gym...',
    },
    'description': {
      'es': 'DESCRIPCIÓN (OPCIONAL)',
      'en': 'DESCRIPTION (OPTIONAL)',
    },
    'descriptionHint': {
      'es': 'Agrega una nota sobre esta categoría...',
      'en': 'Add a note about this category...',
    },
    'selectIcon': {'es': 'Seleccionar Icono', 'en': 'Select Icon'},
    'chooseIcon': {'es': 'Elegir ícono', 'en': 'Choose icon'},
    'searchIconHint': {'es': 'Buscar ícono...', 'en': 'Search icon...'},
    'noResultsFor': {
      'es': 'Sin resultados para "%s"',
      'en': 'No results for "%s"',
    },
    'autoColor': {
      'es': 'Automático (según nombre)',
      'en': 'Automatic (from name)',
    },
    'customColor': {'es': 'Personalizado', 'en': 'Custom'},
    'pickColor': {'es': 'Elegir color', 'en': 'Pick a color'},
    'visualIdentity': {'es': 'Identidad Visual', 'en': 'Visual Identity'},
    'monthlyBudget': {'es': 'Presupuesto Mensual', 'en': 'Monthly Budget'},
    'setSpendingLimit': {
      'es': 'Establecer un límite de gasto',
      'en': 'Set a spending limit',
    },
    'saveCategory': {'es': 'Guardar Categoría', 'en': 'Save Category'},
    'preview': {'es': 'VISTA PREVIA', 'en': 'PREVIEW'},
    'needMoreCategories': {
      'es': '¿Necesitas separar más tus gastos?',
      'en': 'Need to split your expenses further?',
    },
    'createCustomCategory': {
      'es': 'Crea una categoría personalizada.',
      'en': 'Create a custom category.',
    },
    'configuration': {'es': 'Configuración', 'en': 'Settings'},
    'theme': {'es': 'TEMA', 'en': 'THEME'},
    'light': {'es': 'Claro', 'en': 'Light'},
    'dark': {'es': 'Oscuro', 'en': 'Dark'},
    'system': {'es': 'Sistema', 'en': 'System'},
    'currency': {'es': 'MONEDA', 'en': 'CURRENCY'},
    'language': {'es': 'IDIOMA', 'en': 'LANGUAGE'},
    'spanish': {'es': 'Español', 'en': 'Spanish'},
    'english': {'es': 'Inglés', 'en': 'English'},
    'preferences': {'es': 'PREFERENCIAS', 'en': 'PREFERENCES'},
    'dailyNotifications': {
      'es': 'Notificaciones Diarias',
      'en': 'Daily Notifications',
    },
    'biometricLock': {'es': 'Bloqueo Biométrico', 'en': 'Biometric Lock'},
    'upgradePremium': {'es': 'Mejora a Premium', 'en': 'Upgrade to Premium'},
    'premiumDesc': {
      'es':
          'Exportaciones ilimitadas, sincronización en la nube y categorías personalizadas.',
      'en': 'Unlimited exports, cloud sync and custom categories.',
    },
    'getPro': {'es': 'Obtener Pro', 'en': 'Get Pro'},
    'totalBudget': {'es': 'PRESUPUESTO TOTAL', 'en': 'TOTAL BUDGET'},
    'spentPercent': {
      'es': 'Has gastado el %s% de tu presupuesto total este mes.',
      'en': "You've spent %s% of your total budget this month.",
    },
    'noLimit': {'es': 'Sin límite', 'en': 'No limit'},
    'confirmDelete': {
      'es': '¿Eliminar esta categoría?',
      'en': 'Delete this category?',
    },
    'confirmDeleteExpense': {
      'es': '¿Eliminar este gasto?',
      'en': 'Delete this expense?',
    },
    'confirmDeleteBody': {
      'es':
          'Esta acción no se puede deshacer. Los gastos asociados no se eliminarán.',
      'en':
          'This action cannot be undone. Associated expenses will not be deleted.',
    },
    'cancel': {'es': 'Cancelar', 'en': 'Cancel'},
    'delete': {'es': 'Eliminar', 'en': 'Delete'},
    'save': {'es': 'Guardar', 'en': 'Save'},
    'expenseSaved': {'es': 'Gasto guardado', 'en': 'Expense saved'},
    'categorySaved': {'es': 'Categoría guardada', 'en': 'Category saved'},
    'expenseDeleted': {'es': 'Gasto eliminado', 'en': 'Expense deleted'},
    'categoryDeleted': {'es': 'Categoría eliminada', 'en': 'Category deleted'},
    'unexpectedError': {
      'es': 'Ocurrió un error inesperado. Intenta de nuevo.',
      'en': 'Something went wrong. Please try again.',
    },
    'comingSoon': {'es': 'Próximamente', 'en': 'Coming soon'},
    'enterAmount': {
      'es': 'Ingresa un importe válido',
      'en': 'Enter a valid amount',
    },
    'pickCategory': {'es': 'Selecciona una categoría', 'en': 'Pick a category'},
    'enterName': {'es': 'Ingresa un nombre', 'en': 'Enter a name'},
    'from': {'es': 'Desde', 'en': 'From'},
    'to': {'es': 'Hasta', 'en': 'To'},
    'apply': {'es': 'Aplicar', 'en': 'Apply'},
    'customRange': {'es': 'Rango personalizado', 'en': 'Custom range'},
    'noCategories': {
      'es': 'Aún no tienes categorías',
      'en': "You don't have categories yet",
    },
    'addCategory': {'es': 'Agregar categoría', 'en': 'Add category'},
    'spent': {'es': 'gastado', 'en': 'spent'},
    'today': {'es': 'Hoy', 'en': 'Today'},
    'yesterday': {'es': 'Ayer', 'en': 'Yesterday'},
    'other': {'es': 'Otros', 'en': 'Other'},
    'calculator': {'es': 'Calculadora', 'en': 'Calculator'},
    'search': {'es': 'Buscar', 'en': 'Search'},
    'searchHint': {
      'es': 'Buscar por descripción o categoría...',
      'en': 'Search by description or category...',
    },
    'searchPrompt': {
      'es': 'Escribe para buscar tus gastos',
      'en': 'Type to search your expenses',
    },
    'noSearchResults': {
      'es': 'No se encontraron resultados',
      'en': 'No results found',
    },
    'filterByDate': {
      'es': 'Filtrar por fecha (opcional)',
      'en': 'Filter by date (optional)',
    },
    'results': {'es': 'resultados', 'en': 'results'},
    'data': {'es': 'DATOS', 'en': 'DATA'},
    'clearExpenses': {'es': 'Borrar todos los gastos', 'en': 'Delete all expenses'},
    'clearExpensesDesc': {
      'es': 'Elimina los gastos, conserva las categorías',
      'en': 'Removes expenses, keeps categories',
    },
    'resetAll': {'es': 'Borrar todos los datos', 'en': 'Delete all data'},
    'resetAllDesc': {
      'es': 'Elimina todo y deja las categorías por defecto',
      'en': 'Wipes everything, restores default categories',
    },
    'confirmClearExpenses': {
      'es': '¿Borrar todos los gastos?',
      'en': 'Delete all expenses?',
    },
    'confirmClearExpensesBody': {
      'es': 'Esta acción no se puede deshacer. Tus categorías se conservarán.',
      'en': 'This action cannot be undone. Your categories will be kept.',
    },
    'confirmResetAll': {
      'es': '¿Borrar todos los datos?',
      'en': 'Delete all data?',
    },
    'confirmResetAllBody': {
      'es':
          'Esta acción no se puede deshacer. Se eliminarán todos los gastos, categorías y conversaciones con la IA, dejando solo las categorías por defecto.',
      'en':
          'This action cannot be undone. All expenses, categories and AI conversations will be removed, leaving only the default categories.',
    },
    'expensesCleared': {'es': 'Gastos eliminados', 'en': 'Expenses deleted'},
    'dataReset': {'es': 'Datos restablecidos', 'en': 'Data reset'},
    'aiSection': {'es': 'ASISTENTE', 'en': 'ASSISTANT'},
    'aiAssistant': {'es': 'Asistente IA', 'en': 'AI Assistant'},
    'aiAssistantDesc': {
      'es': 'Consejos sobre tus gastos. Requiere conexión.',
      'en': 'Advice on your spending. Needs a connection.',
    },
    'aiConfigTitle': {'es': 'Configurar asistente', 'en': 'Assistant setup'},
    'aiProvider': {'es': 'PROVEEDOR', 'en': 'PROVIDER'},
    'aiApiKey': {'es': 'API KEY', 'en': 'API KEY'},
    'aiApiKeyHint': {'es': 'Pega tu API key', 'en': 'Paste your API key'},
    'aiShowKey': {'es': 'Mostrar API key', 'en': 'Show API key'},
    'aiHideKey': {'es': 'Ocultar API key', 'en': 'Hide API key'},
    'aiModel': {'es': 'MODELO', 'en': 'MODEL'},
    'aiBaseUrl': {'es': 'URL BASE', 'en': 'BASE URL'},
    'aiAccountIdHint': {
      'es': 'Reemplaza ACCOUNT_ID por el ID de tu cuenta.',
      'en': 'Replace ACCOUNT_ID with your account ID.',
    },
    'aiPrivacyNote': {
      'es':
          'Al chatear se envían al proveedor los gastos del período que elijas (montos, fechas, categorías, presupuestos y notas) y las fotos que adjuntes. La API key y las conversaciones se guardan solo en este dispositivo; las fotos no se guardan.',
      'en':
          'Chatting sends the provider the expenses in the dates you choose (amounts, dates, categories, budgets and notes) and any photos you attach. The API key and conversations are stored only on this device; photos are not saved.',
    },
    'aiTestAndSave': {'es': 'Probar y guardar', 'en': 'Test and save'},
    'aiRemove': {'es': 'Quitar configuración', 'en': 'Remove setup'},
    'aiClearConfig': {'es': 'Borrar configuración de IA', 'en': 'Delete AI setup'},
    'aiClearConfigDesc': {
      'es': 'Elimina el proveedor y la API key guardados',
      'en': 'Removes the saved provider and API key',
    },
    'confirmAiClear': {'es': '¿Borrar la configuración de IA?', 'en': 'Delete the AI setup?'},
    'confirmAiClearBody': {
      'es': 'Se eliminará la API key de este dispositivo. Tus gastos no se tocan.',
      'en': 'The API key will be removed from this device. Your expenses are not affected.',
    },
    'aiConfigCleared': {'es': 'Configuración de IA eliminada', 'en': 'AI setup deleted'},
    'aiSaved': {'es': 'Asistente configurado', 'en': 'Assistant ready'},
    'aiFillAll': {
      'es': 'Completa API key, modelo y URL base (debe empezar con https://).',
      'en': 'Fill in API key, model and base URL (it must start with https://).',
    },
    'aiRequestFailed': {
      'es': 'No se pudo obtener respuesta. Inténtalo de nuevo.',
      'en': "Couldn't get a reply. Try again.",
    },
    'aiRefused': {
      'es': 'El asistente no puede responder a eso.',
      'en': "The assistant can't answer that.",
    },
    'noConnection': {'es': 'Sin conexión a internet', 'en': 'No internet connection'},
    'aiInputHint': {'es': 'Pregunta sobre tus gastos', 'en': 'Ask about your spending'},
    'aiSend': {'es': 'Enviar', 'en': 'Send'},
    'aiThinking': {'es': 'Escribiendo respuesta', 'en': 'Writing a reply'},
    'aiEmptyTitle': {'es': '¿Qué quieres saber?', 'en': 'What do you want to know?'},
    'aiEmptyBody': {
      'es': 'Solo responde sobre tus gastos registrados en la app.',
      'en': 'It only answers about the expenses you logged in the app.',
    },
    'aiSuggestion1': {'es': '¿En qué gasté más este mes?', 'en': 'What did I spend the most on this month?'},
    'aiSuggestion2': {
      'es': '¿Cómo voy comparado con el mes pasado?',
      'en': 'How am I doing compared with last month?',
    },
    'aiSuggestion3': {'es': '¿Dónde puedo recortar gastos?', 'en': 'Where can I cut back?'},
    'aiSharedRange': {'es': 'Gastos del %s al %s', 'en': 'Expenses from %s to %s'},
    'aiChangeRange': {'es': 'Cambiar fechas', 'en': 'Change dates'},
    'aiHistory': {'es': 'Conversaciones', 'en': 'Conversations'},
    'aiNoHistory': {'es': 'Aún no tienes conversaciones guardadas', 'en': "You don't have saved conversations yet"},
    'aiNewChat': {'es': 'Nueva conversación', 'en': 'New conversation'},
    'confirmDeleteChat': {'es': '¿Eliminar esta conversación?', 'en': 'Delete this conversation?'},
    'aiAttachPhoto': {'es': 'Adjuntar foto', 'en': 'Attach photo'},
    'aiRemovePhoto': {'es': 'Quitar foto', 'en': 'Remove photo'},
    'aiTakePhoto': {'es': 'Tomar foto', 'en': 'Take photo'},
    'aiPickPhoto': {'es': 'Elegir de la galería', 'en': 'Choose from gallery'},
    'aiPhoto': {'es': 'Foto', 'en': 'Photo'},
    'aiPhotoFailed': {'es': 'No se pudo abrir la foto', 'en': "Couldn't open the photo"},
    'aiPhotoPrompt': {'es': 'Registra el gasto de esta foto', 'en': 'Record the expense in this photo'},
    'aiActionBudget': {'es': 'Presupuesto mensual', 'en': 'Monthly budget'},
    'aiActionCategory': {'es': 'Nueva categoría', 'en': 'New category'},
    'aiActionExpense': {'es': 'Nuevo gasto', 'en': 'New expense'},
    'aiConfirm': {'es': 'Confirmar', 'en': 'Confirm'},
    'aiDiscard': {'es': 'Descartar', 'en': 'Discard'},
    'aiApplied': {'es': 'Guardado', 'en': 'Saved'},
    'aiDiscarded': {'es': 'Descartado', 'en': 'Discarded'},
    'aiInvalid': {'es': 'Propuesta no válida', 'en': 'Invalid proposal'},
    'aiCategoryMissing': {
      'es': 'La categoría "%s" no existe. Créala primero.',
      'en': 'Category "%s" does not exist. Create it first.',
    },
    'aiCategoryExists': {'es': 'La categoría "%s" ya existe', 'en': 'Category "%s" already exists'},
  };

  static String of(BuildContext context, String key, [List<String>? args]) =>
      _resolve(context.watch<SettingsProvider>().languageCode, key, args);

  /// Same as [of], but reads the language without subscribing to changes.
  /// Use this outside of `build()` (e.g. inside `onPressed`/`onTap`
  /// callbacks or when eagerly building widgets before a dialog opens),
  /// where `context.watch` throws because there is no widget tree building.
  static String ofRead(
    BuildContext context,
    String key, [
    List<String>? args,
  ]) => _resolve(context.read<SettingsProvider>().languageCode, key, args);

  static String _resolve(String lang, String key, List<String>? args) {
    var text = _values[key]?[lang] ?? _values[key]?['es'] ?? key;
    if (args != null) {
      for (final a in args) {
        text = text.replaceFirst('%s', a);
      }
    }
    return text;
  }
}

extension AppStringsX on BuildContext {
  String tr(String key, [List<String>? args]) => AppStrings.of(this, key, args);

  /// Same as [tr], but safe to call outside of `build()`.
  String trRead(String key, [List<String>? args]) =>
      AppStrings.ofRead(this, key, args);
}
