import '../constants/app_strings.dart';

class AppValidator {
  AppValidator._();

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.fieldRequired;
    return null;
  }

  static String? optionalNumeric(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (double.tryParse(value) == null) return 'Ingrese un número válido';
    return null;
  }
}
