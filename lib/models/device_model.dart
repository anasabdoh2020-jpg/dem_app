class DeviceModel {
  int? id;
  String deviceNumber;
  String deviceType;
  String programmingMethod;
  String deviceStatus;
  String battalion;
  String company;
  String platoon;
  String receiverName;
  String? receiptDate;
  int antennas;
  int batteries;
  int chargingBases;
  int chargers;
  int cables;
  int braids;
  int headphones;
  int deviceBases;
  String deliveringParty;
  String month;
  String notes;
  String requirements;
  String other;
  String? entryDate;
  String? createdAt;
  String? updatedAt;

  DeviceModel({
    this.id,
    required this.deviceNumber,
    required this.deviceType,
    required this.programmingMethod,
    required this.deviceStatus,
    required this.battalion,
    required this.company,
    required this.platoon,
    required this.receiverName,
    this.receiptDate,
    required this.antennas,
    required this.batteries,
    required this.chargingBases,
    required this.chargers,
    required this.cables,
    required this.braids,
    required this.headphones,
    required this.deviceBases,
    required this.deliveringParty,
    required this.month,
    required this.notes,
    required this.requirements,
    required this.other,
    this.entryDate,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'device_number': deviceNumber,
      'device_type': deviceType,
      'programming_method': programmingMethod,
      'device_status': deviceStatus,
      'battalion': battalion,
      'company': company,
      'platoon': platoon,
      'receiver_name': receiverName,
      'receipt_date': receiptDate,
      'antennas': antennas,
      'batteries': batteries,
      'charging_bases': chargingBases,
      'chargers': chargers,
      'cables': cables,
      'braids': braids,
      'headphones': headphones,
      'device_bases': deviceBases,
      'delivering_party': deliveringParty,
      'month': month,
      'notes': notes,
      'requirements': requirements,
      'other': other,
      'entry_date': entryDate,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory DeviceModel.fromMap(Map<String, dynamic> map) {
    return DeviceModel(
      id: map['id'],
      deviceNumber: map['device_number'] ?? '',
      deviceType: map['device_type'] ?? '',
      programmingMethod: map['programming_method'] ?? '',
      deviceStatus: map['device_status'] ?? '',
      battalion: map['battalion'] ?? '',
      company: map['company'] ?? '',
      platoon: map['platoon'] ?? '',
      receiverName: map['receiver_name'] ?? '',
      receiptDate: map['receipt_date'],
      antennas: map['antennas'] ?? 0,
      batteries: map['batteries'] ?? 0,
      chargingBases: map['charging_bases'] ?? 0,
      chargers: map['chargers'] ?? 0,
      cables: map['cables'] ?? 0,
      braids: map['braids'] ?? 0,
      headphones: map['headphones'] ?? 0,
      deviceBases: map['device_bases'] ?? 0,
      deliveringParty: map['delivering_party'] ?? '',
      month: map['month'] ?? '',
      notes: map['notes'] ?? '',
      requirements: map['requirements'] ?? '',
      other: map['other'] ?? '',
      entryDate: map['entry_date'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  factory DeviceModel.fromExcelRow(Map<String, dynamic> row, int index) {
    return DeviceModel(
      id: index,
      deviceNumber: _getString(row, 'رقم الجهاز'),
      deviceType: _getString(row, 'نوع الجهاز'),
      programmingMethod: _getString(row, 'طريقة البرمجة'),
      deviceStatus: _getString(row, 'حالة الجهاز'),
      battalion: _getString(row, 'الكتيبة'),
      company: _getString(row, 'السرية'),
      platoon: _getString(row, 'الفصيلة'),
      receiverName: _getString(row, 'اسم المستلم'),
      receiptDate: _getDate(row, 'تاريخ الاستلام'),
      antennas: _getInt(row, 'عدد الهوائيات'),
      batteries: _getInt(row, 'عدد البطاريات'),
      chargingBases: _getInt(row, 'قواعد الشحن'),
      chargers: _getInt(row, 'الشواحن'),
      cables: _getInt(row, 'الكيبلات'),
      braids: _getInt(row, 'الظفائر'),
      headphones: _getInt(row, 'السماعات'),
      deviceBases: _getInt(row, 'قواعد الأجهزة'),
      deliveringParty: _getString(row, 'الجهة المسلمة'),
      month: _getString(row, 'الشهر'),
      notes: _getString(row, 'ملاحظات'),
      requirements: _getString(row, 'المتطلبات'),
      other: _getString(row, 'أخرى'),
      entryDate: _getDate(row, 'تاريخ الإدخال'),
    );
  }

  static String _getString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  static String? _getDate(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is DateTime) return value.toIso8601String();
    if (value is String) return value;
    return null;
  }

  static int _getInt(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
