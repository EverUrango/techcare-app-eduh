import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/equipment_view_model.dart';
import '../../viewmodels/maintenance_view_model.dart';
import '../../../data/models/category.dart';
import '../../../data/models/equipment.dart';
import '../../../core/constants/app_strings.dart';
import 'equipment_form_screen.dart';
import '../maintenance/life_sheet_screen.dart';

class EquipmentListScreen extends StatefulWidget {
  final EquipmentCategory categoria;
  const EquipmentListScreen({super.key, required this.categoria});

  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EquipmentViewModel>().cargarEquipos(widget.categoria.id);
    });
  }

  void _goToForm({Equipment? equipment}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<EquipmentViewModel>(),
          child: EquipmentFormScreen(categoria: widget.categoria, equipment: equipment),
        ),
      ),
    );
  }

  void _goToLifeSheet(Equipment equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: context.read<EquipmentViewModel>()),
            ChangeNotifierProvider.value(value: context.read<MaintenanceViewModel>()),
          ],
          child: LifeSheetScreen(equipment: equipment, categoria: widget.categoria),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.categoria;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(cat.name),
        backgroundColor: cat.color,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _goToForm(),
        backgroundColor: cat.color,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
      body: Consumer<EquipmentViewModel>(
        builder: (_, vm, __) {
          if (vm.cargando) return const Center(child: CircularProgressIndicator());
          if (vm.equipos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(cat.icon, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(AppStrings.noEquipments, textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vm.equipos.length,
            itemBuilder: (_, i) {
              final eq = vm.equipos[i];
              final lastDate = eq.id != null ? vm.ultimasFechas[eq.id] : null;
              return _EquipmentCard(
                equipment: eq,
                categoria: cat,
                lastMaintenanceDate: lastDate,
                onTap: () => _goToLifeSheet(eq),
                onEdit: () => _goToForm(equipment: eq),
              );
            },
          );
        },
      ),
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  final Equipment equipment;
  final EquipmentCategory categoria;
  final String? lastMaintenanceDate;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const _EquipmentCard({
    required this.equipment,
    required this.categoria,
    this.lastMaintenanceDate,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    String dateLabel = 'Sin mantenimientos';
    if (lastMaintenanceDate != null && lastMaintenanceDate!.isNotEmpty) {
      try {
        final dt = DateTime.parse(lastMaintenanceDate!);
        dateLabel = 'Último: ${DateFormat('dd/MM/yyyy').format(dt)}';
      } catch (_) {
        dateLabel = 'Último: $lastMaintenanceDate';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: categoria.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(categoria.icon, color: categoria.color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(equipment.name,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    if (equipment.plate.isNotEmpty)
                      Text('Placa: ${equipment.plate}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    if (equipment.brand.isNotEmpty)
                      Text('${equipment.brand} ${equipment.model}'.trim(),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.build_rounded, size: 12,
                          color: lastMaintenanceDate != null ? Colors.green : Colors.orange),
                        const SizedBox(width: 4),
                        Text(dateLabel, style: TextStyle(
                          fontSize: 11,
                          color: lastMaintenanceDate != null ? Colors.green.shade700 : Colors.orange.shade700,
                          fontWeight: FontWeight.w500,
                        )),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_rounded, size: 20),
                onPressed: onEdit,
                color: Colors.grey.shade500,
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
