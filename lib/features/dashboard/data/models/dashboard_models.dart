
typedef JsonMap = Map<String, dynamic>;

class Period {
  final String from;
  final String to;

  const Period({required this.from, required this.to});

  factory Period.fromJson(JsonMap json) => Period(
        from: json['from'] ?? '',
        to: json['to'] ?? '',
      );
}

class Driver {
  final String displayName;
  final String? vehicle;
  final String? vehicleClass;
  final String? contract;
  final Period? period;
  final List<String> areas;

  const Driver({
    required this.displayName,
    this.vehicle,
    this.vehicleClass,
    this.contract,
    this.period,
    this.areas = const [],
  });

  factory Driver.fromJson(JsonMap json) => Driver(
        displayName: json['display_name'] ?? '',
        vehicle: json['vehicle'],
        vehicleClass: json['vehicle_class'],
        contract: json['contract'],
        period: json['period'] == null
            ? null
            : Period.fromJson(json['period']),
        areas: List<String>.from(json['areas'] ?? []),
      );
}

class Meta {
  final String? dataAsOf;

  const Meta({this.dataAsOf});

  factory Meta.fromJson(JsonMap json) => Meta(
        dataAsOf: json['data_as_of'],
      );
}

class Band {
  final String level;
  final String? label;

  const Band({
    required this.level,
    this.label,
  });

  factory Band.fromJson(JsonMap json) => Band(
        level: json['level'] ?? '',
        label: json['label'],
      );
}

class Measure {
  final String key;
  final String label;
  final double? value;
  final String unit;
  final double? target;
  final String direction;
  final Band? band;
  final List<JsonMap> bands;
  final String? notice;

  const Measure({
    required this.key,
    required this.label,
    this.value,
    required this.unit,
    this.target,
    required this.direction,
    this.band,
    this.bands = const [],
    this.notice,
  });

  factory Measure.fromJson(JsonMap json) => Measure(
        key: json['key'] ?? '',
        label: json['label'] ?? '',
        value: (json['value'] as num?)?.toDouble(),
        unit: json['unit'] ?? '',
        target: (json['target'] as num?)?.toDouble(),
        direction: json['direction'] ?? 'higher_is_better',
        band: json['band'] == null
    ? null
    : Band.fromJson(Map<String, dynamic>.from(json['band'])),
      );
}

class PerformanceArea {
  final String area;
  final List<Measure> measures;

  const PerformanceArea({
    required this.area,
    required this.measures,
  });

  factory PerformanceArea.fromJson(JsonMap json) => PerformanceArea(
        area: json['area'] ?? '',
        measures: (json['measures'] as List? ?? [])
            .map((e) => Measure.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class PerformanceData {
  final Period? period;
  final Measure? overall;
  final List<PerformanceArea> areas;

  const PerformanceData({
    this.period,
    this.overall,
    this.areas = const [],
  });

  factory PerformanceData.fromJson(JsonMap json) => PerformanceData(
        period: json['period'] == null
            ? null
            : Period.fromJson(json['period']),
        overall: json['overall'] == null
            ? null
            : Measure.fromJson(json['overall']),
        areas: (json['areas'] as List? ?? [])
            .map((e) =>
                PerformanceArea.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class DriverResponse {
  final Driver data;
  final Meta? meta;

  const DriverResponse({required this.data, this.meta});

  factory DriverResponse.fromJson(JsonMap json) => DriverResponse(
        data: Driver.fromJson(json['data']),
        meta: json['meta'] == null ? null : Meta.fromJson(json['meta']),
      );
}

class PerformanceResponse {
  final PerformanceData data;
  final Meta? meta;

  const PerformanceResponse({required this.data, this.meta});

  factory PerformanceResponse.fromJson(JsonMap json) => PerformanceResponse(
        data: PerformanceData.fromJson(json['data']),
        meta: json['meta'] == null ? null : Meta.fromJson(json['meta']),
      );
}



class RecordsResponse {
  final List<JsonMap> records;
  final int page;
  final int pageSize;
  final int total;
  final DateTime? dataAsOf;

  const RecordsResponse({
    required this.records,
    required this.page,
    required this.pageSize,
    required this.total,
    this.dataAsOf,
  });

  factory RecordsResponse.fromJson(JsonMap json) {
    final meta = Map<String, dynamic>.from(json['meta'] ?? {});

    return RecordsResponse(
      records: (json['data'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item))
          .toList(),
      page: meta['page'] ?? 1,
      pageSize: meta['pageSize'] ?? 10,
      total: meta['total'] ?? 0,
      dataAsOf: DateTime.tryParse(meta['data_as_of'] ?? ''),
    );
  }
}
