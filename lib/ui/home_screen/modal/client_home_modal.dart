import 'package:raiser_amc/core/utils/json_parser.dart';

class ClientHomeModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  ClientHomeData? data;

  ClientHomeModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  ClientHomeModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null
        ? ClientHomeData.fromJson(Map<String, dynamic>.from(json['data']))
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['status'] = status;
    map['statusCode'] = statusCode;
    map['module'] = module;
    map['message'] = message;
    if (data != null) {
      map['data'] = data!.toJson();
    }
    return map;
  }
}

class ClientHomeData {
  int? activeAMCs;
  int? openComplaints;
  ClientInvoicesSummary? invoices;
  List<ClientRecentComplaint>? recentComplaints;
  List<ClientRecentVisit>? recentVisits;

  ClientHomeData({
    this.activeAMCs,
    this.openComplaints,
    this.invoices,
    this.recentComplaints,
    this.recentVisits,
  });

  ClientHomeData.fromJson(Map<String, dynamic> json) {
    activeAMCs = JsonParser.asInt(json['activeAMCs']);
    openComplaints = JsonParser.asInt(json['openComplaints']);
    invoices = json['invoices'] != null
        ? ClientInvoicesSummary.fromJson(
            Map<String, dynamic>.from(json['invoices']),
          )
        : null;
    if (json['recentComplaints'] is List) {
      recentComplaints = (json['recentComplaints'] as List)
          .whereType<Map>()
          .map(
            (e) => ClientRecentComplaint.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    }
    if (json['recentVisits'] is List) {
      recentVisits = (json['recentVisits'] as List)
          .whereType<Map>()
          .map(
            (e) => ClientRecentVisit.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['activeAMCs'] = activeAMCs;
    map['openComplaints'] = openComplaints;
    if (invoices != null) {
      map['invoices'] = invoices!.toJson();
    }
    if (recentComplaints != null) {
      map['recentComplaints'] =
          recentComplaints!.map((e) => e.toJson()).toList();
    }
    if (recentVisits != null) {
      map['recentVisits'] = recentVisits!.map((e) => e.toJson()).toList();
    }
    return map;
  }
}

class ClientInvoicesSummary {
  int? paid;
  int? pending;
  int? overdue;
  int? cancelled;

  ClientInvoicesSummary({
    this.paid,
    this.pending,
    this.overdue,
    this.cancelled,
  });

  ClientInvoicesSummary.fromJson(Map<String, dynamic> json) {
    paid = JsonParser.asInt(json['Paid']);
    pending = JsonParser.asInt(json['Pending']);
    overdue = JsonParser.asInt(json['Overdue']);
    cancelled = JsonParser.asInt(json['Cancelled']);
  }

  Map<String, dynamic> toJson() {
    return {
      'Paid': paid,
      'Pending': pending,
      'Overdue': overdue,
      'Cancelled': cancelled,
    };
  }
}

class ClientRecentComplaint {
  int? id;
  String? ticketNumber;
  String? issueDescription;
  String? status;
  String? createdAt;
  ClientComplaintAmc? amc;

  ClientRecentComplaint({
    this.id,
    this.ticketNumber,
    this.issueDescription,
    this.status,
    this.createdAt,
    this.amc,
  });

  ClientRecentComplaint.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    ticketNumber = JsonParser.asString(json['ticketNumber']);
    issueDescription = JsonParser.asString(json['issueDescription']);
    status = JsonParser.asString(json['status']);
    createdAt = JsonParser.asString(json['createdAt']);
    amc = json['amc'] != null
        ? ClientComplaintAmc.fromJson(Map<String, dynamic>.from(json['amc']))
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['id'] = id;
    map['ticketNumber'] = ticketNumber;
    map['issueDescription'] = issueDescription;
    map['status'] = status;
    map['createdAt'] = createdAt;
    if (amc != null) {
      map['amc'] = amc!.toJson();
    }
    return map;
  }
}

class ClientComplaintAmc {
  int? id;
  String? contractNumber;
  ClientNamedItem? equipment;

  ClientComplaintAmc({this.id, this.contractNumber, this.equipment});

  ClientComplaintAmc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
    equipment = json['equipment'] != null
        ? ClientNamedItem.fromJson(Map<String, dynamic>.from(json['equipment']))
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['id'] = id;
    map['contractNumber'] = contractNumber;
    if (equipment != null) {
      map['equipment'] = equipment!.toJson();
    }
    return map;
  }
}

class ClientRecentVisit {
  int? id;
  String? visitType;
  String? scheduledDate;
  String? status;
  ClientVisitAmc? amc;
  ClientNamedItem? technician;

  ClientRecentVisit({
    this.id,
    this.visitType,
    this.scheduledDate,
    this.status,
    this.amc,
    this.technician,
  });

  ClientRecentVisit.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    visitType = JsonParser.asString(json['visitType']);
    scheduledDate = JsonParser.asString(json['scheduledDate']);
    status = JsonParser.asString(json['status']);
    amc = json['amc'] != null
        ? ClientVisitAmc.fromJson(Map<String, dynamic>.from(json['amc']))
        : null;
    technician = json['technician'] != null
        ? ClientNamedItem.fromJson(
            Map<String, dynamic>.from(json['technician']),
          )
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['id'] = id;
    map['visitType'] = visitType;
    map['scheduledDate'] = scheduledDate;
    map['status'] = status;
    if (amc != null) {
      map['amc'] = amc!.toJson();
    }
    if (technician != null) {
      map['technician'] = technician!.toJson();
    }
    return map;
  }
}

class ClientVisitAmc {
  int? id;
  String? contractNumber;

  ClientVisitAmc({this.id, this.contractNumber});

  ClientVisitAmc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contractNumber': contractNumber,
    };
  }
}

class ClientNamedItem {
  int? id;
  String? name;

  ClientNamedItem({this.id, this.name});

  ClientNamedItem.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
