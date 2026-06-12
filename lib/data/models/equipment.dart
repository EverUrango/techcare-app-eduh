/// Modelo de datos que representa un equipo tecnológico.
/// Contiene campos comunes a todos los tipos de equipos y campos
/// específicos para computadores, impresoras, cámaras y videoproyectores.
class Equipment {
  final int? id;
  final String categoryId;        // ID de la categoría a la que pertenece
  final String name;              // Nombre del recurso tecnológico
  final String plate;             // Placa o identificación del equipo
  final String location;          // Dependencia o ubicación física
  final String responsible;       // Funcionario responsable del equipo
  final String email;             // Correo del responsable
  final String brand;             // Marca o fabricante
  final String model;             // Modelo del equipo
  final String serial;            // Número de serie
  final String supplier;          // Nombre del proveedor
  final String supplierAddress;   // Dirección del proveedor
  final String supplierEmail;     // Correo del proveedor
  final String supplierPhone;     // Teléfono del proveedor
  final String purchaseDate;      // Fecha de compra
  final String serviceDate;       // Fecha de puesta en servicio

  // Campos exclusivos de computadores (desktop y laptop)
  final String processor;         // Nombre del procesador
  final String processorSpeed;    // Velocidad del procesador
  final String ram;               // Capacidad de memoria RAM
  final String ramSpeed;          // Velocidad de la RAM
  final String hddBrand;          // Marca del disco duro
  final String hddCapacity;       // Capacidad del disco duro
  final String hddTech;           // Tecnología del disco: Magnético / SSD / NVMe
  final String softwareList;      // Lista de software instalado

  // Campos exclusivos de impresoras
  final String printType;         // Tipo de impresión (láser, inyección, etc.)
  final String connectivity;      // Conectividad (USB, WiFi, Ethernet)
  final String consumable;        // Consumibles (tóner, tinta)

  // Campos exclusivos de cámaras de vigilancia
  final String resolution;        // Resolución de la cámara
  final String lensType;          // Tipo de lente
  final String recordingMode;     // Modo de grabación
  final String cameraConnectivity; // Conectividad de la cámara

  // Campos exclusivos de videoproyectores
  final String projResolution;    // Resolución del proyector
  final String lumens;            // Brillo en lúmenes ANSI
  final String projConnectivity;  // Conectividad del proyector
  final String lampHours;         // Horas de uso de la lámpara

  const Equipment({
    this.id,
    required this.categoryId,
    required this.name,
    this.plate = '',
    this.location = '',
    this.responsible = '',
    this.email = '',
    this.brand = '',
    this.model = '',
    this.serial = '',
    this.supplier = '',
    this.supplierAddress = '',
    this.supplierEmail = '',
    this.supplierPhone = '',
    this.purchaseDate = '',
    this.serviceDate = '',
    this.processor = '',
    this.processorSpeed = '',
    this.ram = '',
    this.ramSpeed = '',
    this.hddBrand = '',
    this.hddCapacity = '',
    this.hddTech = '',
    this.softwareList = '',
    this.printType = '',
    this.connectivity = '',
    this.consumable = '',
    this.resolution = '',
    this.lensType = '',
    this.recordingMode = '',
    this.cameraConnectivity = '',
    this.projResolution = '',
    this.lumens = '',
    this.projConnectivity = '',
    this.lampHours = '',
  });

  /// Convierte el objeto a un mapa para almacenarlo en SQLite
  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'categoryId': categoryId,
    'name': name,
    'plate': plate,
    'location': location,
    'responsible': responsible,
    'email': email,
    'brand': brand,
    'model': model,
    'serial': serial,
    'supplier': supplier,
    'supplierAddress': supplierAddress,
    'supplierEmail': supplierEmail,
    'supplierPhone': supplierPhone,
    'purchaseDate': purchaseDate,
    'serviceDate': serviceDate,
    'processor': processor,
    'processorSpeed': processorSpeed,
    'ram': ram,
    'ramSpeed': ramSpeed,
    'hddBrand': hddBrand,
    'hddCapacity': hddCapacity,
    'hddTech': hddTech,
    'softwareList': softwareList,
    'printType': printType,
    'connectivity': connectivity,
    'consumable': consumable,
    'resolution': resolution,
    'lensType': lensType,
    'recordingMode': recordingMode,
    'cameraConnectivity': cameraConnectivity,
    'projResolution': projResolution,
    'lumens': lumens,
    'projConnectivity': projConnectivity,
    'lampHours': lampHours,
  };

  /// Construye un objeto Equipment a partir de un registro de la base de datos
  factory Equipment.fromMap(Map<String, dynamic> m) => Equipment(
    id: m['id'] as int?,
    categoryId: m['categoryId'] as String,
    name: m['name'] as String,
    plate: m['plate'] as String? ?? '',
    location: m['location'] as String? ?? '',
    responsible: m['responsible'] as String? ?? '',
    email: m['email'] as String? ?? '',
    brand: m['brand'] as String? ?? '',
    model: m['model'] as String? ?? '',
    serial: m['serial'] as String? ?? '',
    supplier: m['supplier'] as String? ?? '',
    supplierAddress: m['supplierAddress'] as String? ?? '',
    supplierEmail: m['supplierEmail'] as String? ?? '',
    supplierPhone: m['supplierPhone'] as String? ?? '',
    purchaseDate: m['purchaseDate'] as String? ?? '',
    serviceDate: m['serviceDate'] as String? ?? '',
    processor: m['processor'] as String? ?? '',
    processorSpeed: m['processorSpeed'] as String? ?? '',
    ram: m['ram'] as String? ?? '',
    ramSpeed: m['ramSpeed'] as String? ?? '',
    hddBrand: m['hddBrand'] as String? ?? '',
    hddCapacity: m['hddCapacity'] as String? ?? '',
    hddTech: m['hddTech'] as String? ?? '',
    softwareList: m['softwareList'] as String? ?? '',
    printType: m['printType'] as String? ?? '',
    connectivity: m['connectivity'] as String? ?? '',
    consumable: m['consumable'] as String? ?? '',
    resolution: m['resolution'] as String? ?? '',
    lensType: m['lensType'] as String? ?? '',
    recordingMode: m['recordingMode'] as String? ?? '',
    cameraConnectivity: m['cameraConnectivity'] as String? ?? '',
    projResolution: m['projResolution'] as String? ?? '',
    lumens: m['lumens'] as String? ?? '',
    projConnectivity: m['projConnectivity'] as String? ?? '',
    lampHours: m['lampHours'] as String? ?? '',
  );

  /// Crea una copia del equipo con los campos modificados indicados
  Equipment copyWith({
    int? id, String? categoryId, String? name, String? plate, String? location,
    String? responsible, String? email, String? brand, String? model, String? serial,
    String? supplier, String? supplierAddress, String? supplierEmail, String? supplierPhone,
    String? purchaseDate, String? serviceDate, String? processor, String? processorSpeed,
    String? ram, String? ramSpeed, String? hddBrand, String? hddCapacity, String? hddTech,
    String? softwareList, String? printType, String? connectivity, String? consumable,
    String? resolution, String? lensType, String? recordingMode, String? cameraConnectivity,
    String? projResolution, String? lumens, String? projConnectivity, String? lampHours,
  }) => Equipment(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    name: name ?? this.name,
    plate: plate ?? this.plate,
    location: location ?? this.location,
    responsible: responsible ?? this.responsible,
    email: email ?? this.email,
    brand: brand ?? this.brand,
    model: model ?? this.model,
    serial: serial ?? this.serial,
    supplier: supplier ?? this.supplier,
    supplierAddress: supplierAddress ?? this.supplierAddress,
    supplierEmail: supplierEmail ?? this.supplierEmail,
    supplierPhone: supplierPhone ?? this.supplierPhone,
    purchaseDate: purchaseDate ?? this.purchaseDate,
    serviceDate: serviceDate ?? this.serviceDate,
    processor: processor ?? this.processor,
    processorSpeed: processorSpeed ?? this.processorSpeed,
    ram: ram ?? this.ram,
    ramSpeed: ramSpeed ?? this.ramSpeed,
    hddBrand: hddBrand ?? this.hddBrand,
    hddCapacity: hddCapacity ?? this.hddCapacity,
    hddTech: hddTech ?? this.hddTech,
    softwareList: softwareList ?? this.softwareList,
    printType: printType ?? this.printType,
    connectivity: connectivity ?? this.connectivity,
    consumable: consumable ?? this.consumable,
    resolution: resolution ?? this.resolution,
    lensType: lensType ?? this.lensType,
    recordingMode: recordingMode ?? this.recordingMode,
    cameraConnectivity: cameraConnectivity ?? this.cameraConnectivity,
    projResolution: projResolution ?? this.projResolution,
    lumens: lumens ?? this.lumens,
    projConnectivity: projConnectivity ?? this.projConnectivity,
    lampHours: lampHours ?? this.lampHours,
  );
}
