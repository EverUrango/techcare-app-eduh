import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/equipment_view_model.dart';
import '../../../data/models/category.dart';
import '../../../data/models/equipment.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/app_validator.dart';
import '../../widgets/app_form_field.dart';

class EquipmentFormScreen extends StatefulWidget {
  final EquipmentCategory categoria;
  final Equipment? equipment;
  const EquipmentFormScreen({super.key, required this.categoria, this.equipment});

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _initialized = false;

  // Controladores comunes a todos los tipos de equipo
  late final TextEditingController _nameCtrl, _plateCtrl, _locationCtrl;
  late final TextEditingController _responsibleCtrl, _emailCtrl, _brandCtrl;
  late final TextEditingController _modelCtrl, _serialCtrl, _supplierCtrl;
  late final TextEditingController _supplierAddressCtrl, _supplierEmailCtrl, _supplierPhoneCtrl;
  late final TextEditingController _purchaseDateCtrl, _serviceDateCtrl;

  // Controladores exclusivos de computadores y portátiles
  late final TextEditingController _processorCtrl, _processorSpeedCtrl;
  late final TextEditingController _ramCtrl, _ramSpeedCtrl;
  late final TextEditingController _hddBrandCtrl, _hddCapacityCtrl, _hddTechCtrl;
  late final TextEditingController _softwareListCtrl;

  // Controladores exclusivos de impresoras
  late final TextEditingController _printTypeCtrl, _connectivityCtrl, _consumableCtrl;

  // Controladores exclusivos de cámaras de vigilancia
  late final TextEditingController _resolutionCtrl, _lensTypeCtrl;
  late final TextEditingController _recordingModeCtrl, _cameraConnCtrl;

  // Controladores exclusivos de videoproyectores
  late final TextEditingController _projResCtrl, _lumensCtrl;
  late final TextEditingController _projConnCtrl, _lampHoursCtrl;

  String get _catId => widget.categoria.id;
  bool get _isComputer => _catId == 'desktop' || _catId == 'laptop';
  bool get _isPrinter => _catId == 'printer';
  bool get _isCamera => _catId == 'camera';
  bool get _isProjector => _catId == 'projector';

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _plateCtrl = TextEditingController();
    _locationCtrl = TextEditingController();
    _responsibleCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _brandCtrl = TextEditingController();
    _modelCtrl = TextEditingController();
    _serialCtrl = TextEditingController();
    _supplierCtrl = TextEditingController();
    _supplierAddressCtrl = TextEditingController();
    _supplierEmailCtrl = TextEditingController();
    _supplierPhoneCtrl = TextEditingController();
    _purchaseDateCtrl = TextEditingController();
    _serviceDateCtrl = TextEditingController();
    _processorCtrl = TextEditingController();
    _processorSpeedCtrl = TextEditingController();
    _ramCtrl = TextEditingController();
    _ramSpeedCtrl = TextEditingController();
    _hddBrandCtrl = TextEditingController();
    _hddCapacityCtrl = TextEditingController();
    _hddTechCtrl = TextEditingController();
    _softwareListCtrl = TextEditingController();
    _printTypeCtrl = TextEditingController();
    _connectivityCtrl = TextEditingController();
    _consumableCtrl = TextEditingController();
    _resolutionCtrl = TextEditingController();
    _lensTypeCtrl = TextEditingController();
    _recordingModeCtrl = TextEditingController();
    _cameraConnCtrl = TextEditingController();
    _projResCtrl = TextEditingController();
    _lumensCtrl = TextEditingController();
    _projConnCtrl = TextEditingController();
    _lampHoursCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final eq = widget.equipment;
      if (eq != null) {
        _nameCtrl.text = eq.name;
        _plateCtrl.text = eq.plate;
        _locationCtrl.text = eq.location;
        _responsibleCtrl.text = eq.responsible;
        _emailCtrl.text = eq.email;
        _brandCtrl.text = eq.brand;
        _modelCtrl.text = eq.model;
        _serialCtrl.text = eq.serial;
        _supplierCtrl.text = eq.supplier;
        _supplierAddressCtrl.text = eq.supplierAddress;
        _supplierEmailCtrl.text = eq.supplierEmail;
        _supplierPhoneCtrl.text = eq.supplierPhone;
        _purchaseDateCtrl.text = eq.purchaseDate;
        _serviceDateCtrl.text = eq.serviceDate;
        _processorCtrl.text = eq.processor;
        _processorSpeedCtrl.text = eq.processorSpeed;
        _ramCtrl.text = eq.ram;
        _ramSpeedCtrl.text = eq.ramSpeed;
        _hddBrandCtrl.text = eq.hddBrand;
        _hddCapacityCtrl.text = eq.hddCapacity;
        _hddTechCtrl.text = eq.hddTech;
        _softwareListCtrl.text = eq.softwareList;
        _printTypeCtrl.text = eq.printType;
        _connectivityCtrl.text = eq.connectivity;
        _consumableCtrl.text = eq.consumable;
        _resolutionCtrl.text = eq.resolution;
        _lensTypeCtrl.text = eq.lensType;
        _recordingModeCtrl.text = eq.recordingMode;
        _cameraConnCtrl.text = eq.cameraConnectivity;
        _projResCtrl.text = eq.projResolution;
        _lumensCtrl.text = eq.lumens;
        _projConnCtrl.text = eq.projConnectivity;
        _lampHoursCtrl.text = eq.lampHours;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    for (final ctrl in [
      _nameCtrl, _plateCtrl, _locationCtrl, _responsibleCtrl, _emailCtrl,
      _brandCtrl, _modelCtrl, _serialCtrl, _supplierCtrl, _supplierAddressCtrl,
      _supplierEmailCtrl, _supplierPhoneCtrl, _purchaseDateCtrl, _serviceDateCtrl,
      _processorCtrl, _processorSpeedCtrl, _ramCtrl, _ramSpeedCtrl,
      _hddBrandCtrl, _hddCapacityCtrl, _hddTechCtrl, _softwareListCtrl,
      _printTypeCtrl, _connectivityCtrl, _consumableCtrl,
      _resolutionCtrl, _lensTypeCtrl, _recordingModeCtrl, _cameraConnCtrl,
      _projResCtrl, _lumensCtrl, _projConnCtrl, _lampHoursCtrl,
    ]) { ctrl.dispose(); }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: widget.categoria.color),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      ctrl.text = picked.toIso8601String().split('T').first;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<EquipmentViewModel>();
    final success = await vm.guardar(
      existente: widget.equipment,
      categoriaId: widget.categoria.id,
      nombre: _nameCtrl.text.trim(),
      placa: _plateCtrl.text.trim(),
      ubicacion: _locationCtrl.text.trim(),
      responsable: _responsibleCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      marca: _brandCtrl.text.trim(),
      modelo: _modelCtrl.text.trim(),
      serie: _serialCtrl.text.trim(),
      proveedor: _supplierCtrl.text.trim(),
      direccionProveedor: _supplierAddressCtrl.text.trim(),
      emailProveedor: _supplierEmailCtrl.text.trim(),
      telefonoProveedor: _supplierPhoneCtrl.text.trim(),
      fechaCompra: _purchaseDateCtrl.text.trim(),
      fechaServicio: _serviceDateCtrl.text.trim(),
      procesador: _processorCtrl.text.trim(),
      velocidadProcesador: _processorSpeedCtrl.text.trim(),
      ram: _ramCtrl.text.trim(),
      velocidadRam: _ramSpeedCtrl.text.trim(),
      marcaHdd: _hddBrandCtrl.text.trim(),
      capacidadHdd: _hddCapacityCtrl.text.trim(),
      tecnologiaHdd: _hddTechCtrl.text.trim(),
      softwareInstalado: _softwareListCtrl.text.trim(),
      tipoImpresion: _printTypeCtrl.text.trim(),
      conectividad: _connectivityCtrl.text.trim(),
      consumibles: _consumableCtrl.text.trim(),
      resolucion: _resolutionCtrl.text.trim(),
      tipoLente: _lensTypeCtrl.text.trim(),
      modoGrabacion: _recordingModeCtrl.text.trim(),
      conectividadCamara: _cameraConnCtrl.text.trim(),
      resolucionProyector: _projResCtrl.text.trim(),
      lumenes: _lumensCtrl.text.trim(),
      conectividadProyector: _projConnCtrl.text.trim(),
      horasLampara: _lampHoursCtrl.text.trim(),
    );
    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.equipment == null ? 'Equipo registrado exitosamente' : 'Equipo actualizado'),
        backgroundColor: Colors.green,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.equipment != null;
    final cat = widget.categoria;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? AppStrings.editEquipment : AppStrings.addEquipment),
        backgroundColor: cat.color,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_rounded, color: Colors.white),
            label: const Text(AppStrings.save, style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Información general ───────────────────────────────────────────
            const SectionHeader(title: 'Información general', icon: Icons.info_outline_rounded),
            AppFormField(controller: _nameCtrl, label: 'Nombre del recurso tecnológico *',
              hint: 'Ej: Computador sala de sistemas',
              icon: Icons.label_rounded, validator: AppValidator.required),
            AppFormField(controller: _plateCtrl, label: 'Identificación / Placa',
              hint: 'Ej: TI-001', icon: Icons.qr_code_rounded),
            AppFormField(controller: _locationCtrl, label: 'Dependencia / Ubicación',
              hint: 'Ej: Sala 301', icon: Icons.location_on_rounded),
            AppFormField(controller: _responsibleCtrl, label: 'Funcionario responsable',
              icon: Icons.person_rounded),
            AppFormField(controller: _emailCtrl, label: 'Correo electrónico',
              icon: Icons.email_rounded, keyboardType: TextInputType.emailAddress),

            // ── Marca y modelo ────────────────────────────────────────────────
            const SectionHeader(title: 'Marca y modelo', icon: Icons.devices_rounded),
            AppFormField(controller: _brandCtrl, label: 'Marca / Fabricante',
              hint: 'Ej: HP, Dell, Canon', icon: Icons.business_rounded),
            AppFormField(controller: _modelCtrl, label: 'Modelo',
              icon: Icons.model_training_rounded),
            AppFormField(controller: _serialCtrl, label: 'Serie',
              icon: Icons.numbers_rounded),

            // ── Proveedor ─────────────────────────────────────────────────────
            const SectionHeader(title: 'Proveedor', icon: Icons.store_rounded),
            AppFormField(controller: _supplierCtrl, label: 'Proveedor', icon: Icons.store_rounded),
            AppFormField(controller: _supplierAddressCtrl, label: 'Dirección del proveedor',
              icon: Icons.map_rounded),
            AppFormField(controller: _supplierEmailCtrl, label: 'Email del proveedor',
              icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
            AppFormField(controller: _supplierPhoneCtrl, label: 'Teléfono del proveedor',
              icon: Icons.phone_rounded, keyboardType: TextInputType.phone),

            // ── Fechas ────────────────────────────────────────────────────────
            const SectionHeader(title: 'Fechas', icon: Icons.calendar_today_rounded),
            AppFormField(controller: _purchaseDateCtrl, label: 'Fecha de compra',
              icon: Icons.shopping_cart_rounded, readOnly: true,
              onTap: () => _pickDate(_purchaseDateCtrl)),
            AppFormField(controller: _serviceDateCtrl, label: 'Fecha puesta en servicio',
              icon: Icons.play_circle_rounded, readOnly: true,
              onTap: () => _pickDate(_serviceDateCtrl)),

            // ── Campos exclusivos de computadores y portátiles ───────────────
            if (_isComputer) ...[
              const SectionHeader(title: 'Configuración de hardware', icon: Icons.memory_rounded),
              AppFormField(controller: _processorCtrl, label: 'Procesador',
                hint: 'Ej: Intel Core i7', icon: Icons.developer_board_rounded),
              AppFormField(controller: _processorSpeedCtrl, label: 'Velocidad del procesador',
                hint: 'Ej: 2.8 GHz', icon: Icons.speed_rounded),
              AppFormField(controller: _ramCtrl, label: 'Memoria RAM',
                hint: 'Ej: 8 GB', icon: Icons.memory_rounded),
              AppFormField(controller: _ramSpeedCtrl, label: 'Velocidad RAM',
                hint: 'Ej: DDR4 3200 MHz', icon: Icons.speed_rounded),
              AppFormField(controller: _hddBrandCtrl, label: 'Disco Duro — Marca',
                hint: 'Ej: Seagate, Samsung', icon: Icons.storage_rounded),
              AppFormField(controller: _hddCapacityCtrl, label: 'Disco Duro — Capacidad',
                hint: 'Ej: 500 GB, 1 TB', icon: Icons.storage_rounded),
              AppFormField(controller: _hddTechCtrl, label: 'Disco Duro — Tecnología',
                hint: 'Magnético / SSD / NVMe', icon: Icons.disc_full_rounded),

              const SectionHeader(title: 'Software instalado', icon: Icons.apps_rounded),
              AppFormField(controller: _softwareListCtrl, label: 'Software instalado',
                hint: 'Ej: Windows 11, Office 365, Antivirus...',
                icon: Icons.list_alt_rounded, maxLines: 4),
            ],

            // ── Campos exclusivos de impresoras ──────────────────────────────
            if (_isPrinter) ...[
              const SectionHeader(title: 'Especificaciones de impresora', icon: Icons.print_rounded),
              AppFormField(controller: _printTypeCtrl, label: 'Tipo de impresión',
                hint: 'Ej: Láser, Inyección de tinta, Multifuncional', icon: Icons.print_rounded),
              AppFormField(controller: _connectivityCtrl, label: 'Conectividad',
                hint: 'Ej: USB, WiFi, Ethernet', icon: Icons.wifi_rounded),
              AppFormField(controller: _consumableCtrl, label: 'Consumibles',
                hint: 'Ej: Tóner HP 85A, Tinta negra/color', icon: Icons.inventory_rounded),
            ],

            // ── Campos exclusivos de cámaras de vigilancia ───────────────────
            if (_isCamera) ...[
              const SectionHeader(title: 'Especificaciones de cámara', icon: Icons.videocam_rounded),
              AppFormField(controller: _resolutionCtrl, label: 'Resolución',
                hint: 'Ej: 2 MP, 4K, 1080p', icon: Icons.hd_rounded),
              AppFormField(controller: _lensTypeCtrl, label: 'Tipo de lente',
                hint: 'Ej: Gran angular, Zoom óptico, Fisheye', icon: Icons.camera_rounded),
              AppFormField(controller: _recordingModeCtrl, label: 'Modo de grabación',
                hint: 'Ej: Continua, Por movimiento, Programada', icon: Icons.fiber_manual_record_rounded),
              AppFormField(controller: _cameraConnCtrl, label: 'Conectividad',
                hint: 'Ej: IP/PoE, Analógica, WiFi', icon: Icons.cable_rounded),
            ],

            // ── Campos exclusivos de videoproyectores ────────────────────────
            if (_isProjector) ...[
              const SectionHeader(title: 'Especificaciones de videoproyector', icon: Icons.video_camera_back_rounded),
              AppFormField(controller: _projResCtrl, label: 'Resolución',
                hint: 'Ej: 1080p, WXGA, 4K', icon: Icons.hd_rounded),
              AppFormField(controller: _lumensCtrl, label: 'Brillo (Lúmenes)',
                hint: 'Ej: 3200 ANSI Lm', icon: Icons.light_mode_rounded,
                keyboardType: TextInputType.number),
              AppFormField(controller: _projConnCtrl, label: 'Conectividad',
                hint: 'Ej: HDMI, VGA, USB, WiFi', icon: Icons.cable_rounded),
              AppFormField(controller: _lampHoursCtrl, label: 'Horas de lámpara',
                hint: 'Ej: 500 h usadas / 5000 h máx', icon: Icons.timer_rounded),
            ],

            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text(AppStrings.save, style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: cat.color,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
