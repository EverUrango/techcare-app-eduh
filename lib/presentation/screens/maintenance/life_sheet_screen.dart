import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/equipment_view_model.dart';
import '../../viewmodels/maintenance_view_model.dart';
import '../../../data/models/category.dart';
import '../../../data/models/equipment.dart';
import '../../../data/models/maintenance_log.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_validator.dart';
import '../../widgets/app_form_field.dart';

class LifeSheetScreen extends StatefulWidget {
  final Equipment equipment;
  final EquipmentCategory categoria;
  const LifeSheetScreen({super.key, required this.equipment, required this.categoria});

  @override
  State<LifeSheetScreen> createState() => _LifeSheetScreenState();
}

class _LifeSheetScreenState extends State<LifeSheetScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.equipment.id != null) {
        context.read<MaintenanceViewModel>().cargarRegistros(widget.equipment.id!);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteEquipment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(AppStrings.confirmDelete, style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(AppStrings.confirmDeleteMsg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AppStrings.cancel)),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted && widget.equipment.id != null) {
      final success = await context.read<EquipmentViewModel>()
          .eliminar(widget.equipment.id!, widget.categoria.id);
      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Equipo eliminado'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showAddMaintenanceSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<MaintenanceViewModel>(),
        child: _AddMaintenanceSheet(
          equipmentId: widget.equipment.id!,
          categoryColor: widget.categoria.color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eq = widget.equipment;
    final cat = widget.categoria;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(eq.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: cat.color,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            color: Colors.white,
            onPressed: _confirmDeleteEquipment,
            tooltip: 'Eliminar equipo',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.assignment_rounded), text: 'Hoja de vida'),
            Tab(icon: Icon(Icons.history_rounded), text: 'Bitácora'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMaintenanceSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Mantenimiento'),
        backgroundColor: cat.color,
        foregroundColor: Colors.white,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _LifeSheetTab(equipment: eq, categoria: cat),
          _BitacoraTab(equipmentId: eq.id!, categoryColor: cat.color),
        ],
      ),
    );
  }
}

// ── Pestaña: Hoja de vida ────────────────────────────────────────────────────
class _LifeSheetTab extends StatelessWidget {
  final Equipment equipment;
  final EquipmentCategory categoria;
  const _LifeSheetTab({required this.equipment, required this.categoria});

  Widget _infoRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Widget _card(String title, IconData icon, Color color, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: color)),
            ]),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  bool get _isComputer => categoria.id == 'desktop' || categoria.id == 'laptop';
  bool get _isPrinter => categoria.id == 'printer';
  bool get _isCamera => categoria.id == 'camera';
  bool get _isProjector => categoria.id == 'projector';

  @override
  Widget build(BuildContext context) {
    final eq = equipment;
    final c = categoria.color;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Tarjeta de encabezado con degradado del color de la categoría
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [c, c.withOpacity(0.7)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(children: [
            Icon(categoria.icon, color: Colors.white, size: 40),
            const SizedBox(width: 14),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eq.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                if (eq.plate.isNotEmpty)
                  Text('Placa: ${eq.plate}', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                if (eq.brand.isNotEmpty)
                  Text('${eq.brand} ${eq.model}'.trim(), style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
              ],
            )),
          ]),
        ),

        _card('Información general', Icons.info_outline_rounded, c, [
          _infoRow('Placa:', eq.plate),
          _infoRow('Ubicación:', eq.location),
          _infoRow('Responsable:', eq.responsible),
          _infoRow('Correo:', eq.email),
          _infoRow('Serie:', eq.serial),
          _infoRow('F. Compra:', eq.purchaseDate),
          _infoRow('F. Servicio:', eq.serviceDate),
        ]),

        if (eq.supplier.isNotEmpty)
          _card('Proveedor', Icons.store_rounded, c, [
            _infoRow('Proveedor:', eq.supplier),
            _infoRow('Dirección:', eq.supplierAddress),
            _infoRow('Email:', eq.supplierEmail),
            _infoRow('Teléfono:', eq.supplierPhone),
          ]),

        if (_isComputer) ...[
          _card('Hardware', Icons.memory_rounded, c, [
            _infoRow('Procesador:', eq.processor),
            _infoRow('Velocidad:', eq.processorSpeed),
            _infoRow('RAM:', eq.ram),
            _infoRow('Vel. RAM:', eq.ramSpeed),
            _infoRow('Disco — Marca:', eq.hddBrand),
            _infoRow('Disco — Cap.:', eq.hddCapacity),
            _infoRow('Disco — Tipo:', eq.hddTech),
          ]),
          if (eq.softwareList.isNotEmpty)
            _card('Software instalado', Icons.apps_rounded, c, [
              Text(eq.softwareList, style: const TextStyle(fontSize: 13)),
            ]),
        ],

        if (_isPrinter)
          _card('Especificaciones', Icons.print_rounded, c, [
            _infoRow('Tipo impresión:', eq.printType),
            _infoRow('Conectividad:', eq.connectivity),
            _infoRow('Consumibles:', eq.consumable),
          ]),

        if (_isCamera)
          _card('Especificaciones', Icons.videocam_rounded, c, [
            _infoRow('Resolución:', eq.resolution),
            _infoRow('Tipo lente:', eq.lensType),
            _infoRow('Modo grabación:', eq.recordingMode),
            _infoRow('Conectividad:', eq.cameraConnectivity),
          ]),

        if (_isProjector)
          _card('Especificaciones', Icons.video_camera_back_rounded, c, [
            _infoRow('Resolución:', eq.projResolution),
            _infoRow('Brillo:', eq.lumens),
            _infoRow('Conectividad:', eq.projConnectivity),
            _infoRow('Horas lámpara:', eq.lampHours),
          ]),

        Consumer<MaintenanceViewModel>(
          builder: (_, vm, __) => _card('Resumen de mantenimientos', Icons.bar_chart_rounded, c, [
            Row(children: [
              _statChip('Preventivos', vm.totalPreventivos, Colors.green),
              const SizedBox(width: 10),
              _statChip('Correctivos', vm.totalCorrectivos, Colors.red),
              const SizedBox(width: 10),
              _statChip('Total', vm.registros.length, c),
            ]),
          ]),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _statChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        Text('$count', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: color)),
        Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ── Pestaña: Bitácora de mantenimientos ─────────────────────────────────────
class _BitacoraTab extends StatelessWidget {
  final int equipmentId;
  final Color categoryColor;
  const _BitacoraTab({required this.equipmentId, required this.categoryColor});

  Color _typeColor(MaintenanceType type) {
    switch (type) {
      case MaintenanceType.preventive:   return Colors.green;
      case MaintenanceType.corrective:   return Colors.red;
      case MaintenanceType.verification: return Colors.blue;
      case MaintenanceType.followUp:     return Colors.orange;
    }
  }

  IconData _typeIcon(MaintenanceType type) {
    switch (type) {
      case MaintenanceType.preventive:   return Icons.shield_rounded;
      case MaintenanceType.corrective:   return Icons.build_rounded;
      case MaintenanceType.verification: return Icons.fact_check_rounded;
      case MaintenanceType.followUp:     return Icons.track_changes_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MaintenanceViewModel>(
      builder: (_, vm, __) {
        if (vm.cargando) return const Center(child: CircularProgressIndicator());
        if (vm.registros.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_rounded, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(AppStrings.noMaintenances, textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: vm.registros.length,
          itemBuilder: (_, i) {
            final log = vm.registros[i];
            final color = _typeColor(log.type);
            String dateLabel = log.date;
            try {
              final dt = DateTime.parse(log.date);
              dateLabel = DateFormat('dd/MM/yyyy').format(dt);
            } catch (_) {}
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                      child: Icon(_typeIcon(log.type), color: color, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: color.withOpacity(0.4)),
                                ),
                                child: Text(log.type.label,
                                  style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                              ),
                              Text(dateLabel, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                            ],
                          ),
                          if (log.process.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text('Proceso: ${log.process}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                          if (log.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(log.description, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                          ],
                          if (log.maintenanceResponsible.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.engineering_rounded, size: 12, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(log.maintenanceResponsible, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                            ]),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                      onPressed: () async {
                        if (log.id != null) {
                          await context.read<MaintenanceViewModel>().eliminarRegistro(log.id!, equipmentId);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Hoja inferior para registrar un nuevo mantenimiento ────────────────────
class _AddMaintenanceSheet extends StatefulWidget {
  final int equipmentId;
  final Color categoryColor;
  const _AddMaintenanceSheet({required this.equipmentId, required this.categoryColor});

  @override
  State<_AddMaintenanceSheet> createState() => _AddMaintenanceSheetState();
}

class _AddMaintenanceSheetState extends State<_AddMaintenanceSheet> {
  final _formKey = GlobalKey<FormState>();
  MaintenanceType _selectedType = MaintenanceType.preventive;
  final _dateCtrl = TextEditingController();
  final _processCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _responsibleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dateCtrl.text = DateTime.now().toIso8601String().split('T').first;
  }

  @override
  void dispose() {
    _dateCtrl.dispose(); _processCtrl.dispose(); _userCtrl.dispose();
    _responsibleCtrl.dispose(); _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: widget.categoryColor),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _dateCtrl.text = picked.toIso8601String().split('T').first);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await context.read<MaintenanceViewModel>().agregarRegistro(
      equipoId: widget.equipmentId,
      tipo: _selectedType,
      fecha: _dateCtrl.text,
      proceso: _processCtrl.text.trim(),
      usuarioResponsable: _userCtrl.text.trim(),
      responsableMantenimiento: _responsibleCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
    );
    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mantenimiento registrado'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Text(AppStrings.addMaintenance,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 16),

              // Selector del tipo de actividad
              const Text('Tipo de actividad:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: MaintenanceType.values.map((type) {
                  final isSelected = _selectedType == type;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedType = type),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? widget.categoryColor : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? widget.categoryColor : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(type.label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey.shade700,
                          fontWeight: FontWeight.w600, fontSize: 13,
                        )),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              AppFormField(controller: _dateCtrl, label: 'Fecha de la actividad *',
                icon: Icons.calendar_today_rounded, readOnly: true, onTap: _pickDate,
                validator: AppValidator.required),
              AppFormField(controller: _processCtrl, label: 'Proceso',
                hint: 'Ej: Limpieza interna, Cambio de disco', icon: Icons.work_rounded),
              AppFormField(controller: _userCtrl, label: 'Usuario responsable',
                icon: Icons.person_rounded),
              AppFormField(controller: _responsibleCtrl, label: 'Responsable del mantenimiento',
                icon: Icons.engineering_rounded),
              AppFormField(controller: _descCtrl, label: 'Descripción de la actividad *',
                hint: 'Detalle del trabajo realizado...',
                icon: Icons.description_rounded, maxLines: 3,
                validator: AppValidator.required),

              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Registrar mantenimiento', style: TextStyle(fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.categoryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
