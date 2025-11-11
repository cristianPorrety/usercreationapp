import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'User Manager',
      'users': 'Users',
      'no_users': 'No users yet',
      'add_user': 'Add User',
      'add': 'Add',
      'create_user': 'Create User',
      'user_info': 'Main user information',
      'residence_info': 'Residence information',
      'first_name': 'First Name',
      'last_name': 'Last Name',
      'date_of_birth': 'Date of Birth',
      'profile_photo': 'Profile Photo',
      'country': 'Country',
      'department': 'Department/State',
      'city': 'City',
      'address': 'Address',
      'save': 'Save',
      'cancel': 'Cancel',
      'edit': 'Edit',
      'delete': 'Delete',
      'user_added': 'User successfully added',
      'user_updated': 'User successfully edited',
      'user_deleted': 'User deleted',
      'select_photo': 'Select Photo',
      'next': 'Next',
      'previous': 'Previous',
      'add_address': 'Add Address',
      'edit_address': 'Edit Address',
      'addresses': 'Addresses',
      'select_date': 'Select Date',
      'is_required': 'is required',
      'delete_address': 'Delete Address',
      'confirm_delete_address': 'Are you sure you want to delete this address?',
      'swipe_to_delete_hint': 'Swipe left to delete',
      'address_deleted': 'Address deleted',
      'undo': 'Undo',
      'choose_from_gallery': 'Choose from gallery',
      'take_photo': 'Take a photo',
      'no_addresses': 'No addresses yet',
      'no_image_selected': 'Image could not be selected.'
    },
    'es': {
      'app_title': 'Gestor de Usuarios',
      'users': 'Usuarios',
      'no_users': 'Aún no hay usuarios',
      'add_user': 'Agregar Usuario',
      'add': 'Agregar',
      'create_user': 'Crear Usuario',
      'user_info': 'Información principal del usuario',
      'residence_info': 'Información de residencia',
      'first_name': 'Nombre',
      'last_name': 'Apellido',
      'date_of_birth': 'Fecha de Nacimiento',
      'profile_photo': 'Foto de Perfil',
      'country': 'País',
      'department': 'Departamento/Estado',
      'city': 'Ciudad',
      'address': 'Dirección',
      'save': 'Guardar',
      'cancel': 'Cancelar',
      'edit': 'Editar',
      'delete': 'Eliminar',
      'user_added': 'Usuario agregado exitosamente',
      'user_updated': 'Usuario editado exitosamente',
      'user_deleted': 'Usuario eliminado',
      'select_photo': 'Seleccionar Foto',
      'next': 'Siguiente',
      'previous': 'Anterior',
      'add_address': 'Agregar Dirección',
      'edit_address': 'Editar Dirección',
      'addresses': 'Direcciones',
      'select_date': 'Seleccionar Fecha',
      'is_required': 'es requerido',
      'delete_address': 'Eliminar Dirección',
      'confirm_delete_address': '¿Estás seguro de que deseas eliminar esta dirección?',
      'swipe_to_delete_hint': 'Desliza hacia la izquierda para eliminar',
      'address_deleted': 'Dirección eliminada',
      'undo': 'Deshacer',
      'choose_from_gallery': 'Elegir de la galería',
      'take_photo': 'Tomar una foto',
      'no_addresses': 'Aún no hay direcciones',
      'no_image_selected_error': 'No se ha podido seleccionar la imagen.'
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]![key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'es'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
