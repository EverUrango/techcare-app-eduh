import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class EquipmentCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isCustom;

  const EquipmentCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isCustom = false,
  });

  static const List<EquipmentCategory> defaults = [
    EquipmentCategory(
      id: 'desktop',
      name: 'Computador Desktop',
      icon: Icons.desktop_windows_rounded,
      color: AppColors.desktop,
    ),
    EquipmentCategory(
      id: 'laptop',
      name: 'Portátil (Laptop)',
      icon: Icons.laptop_rounded,
      color: AppColors.laptop,
    ),
    EquipmentCategory(
      id: 'printer',
      name: 'Impresora',
      icon: Icons.print_rounded,
      color: AppColors.printer,
    ),
    EquipmentCategory(
      id: 'camera',
      name: 'Cámara de Vigilancia',
      icon: Icons.videocam_rounded,
      color: AppColors.camera,
    ),
    EquipmentCategory(
      id: 'projector',
      name: 'Videoproyector',
      icon: Icons.video_camera_back_rounded,
      color: AppColors.projector,
    ),
  ];

  static EquipmentCategory? findById(String id) {
    try {
      return defaults.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'iconCodePoint': icon.codePoint,
    'colorValue': color.value,
    'isCustom': isCustom ? 1 : 0,
  };

  factory EquipmentCategory.fromMap(Map<String, dynamic> map) =>
    EquipmentCategory(
      id: map['id'] as String,
      name: map['name'] as String,
      icon: IconData(map['iconCodePoint'] as int, fontFamily: 'MaterialIcons'),
      color: Color(map['colorValue'] as int),
      isCustom: (map['isCustom'] as int) == 1,
    );

  EquipmentCategory copyWith({String? name, IconData? icon, Color? color}) =>
    EquipmentCategory(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isCustom: isCustom,
    );
}
