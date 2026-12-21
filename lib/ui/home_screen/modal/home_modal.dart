import 'package:raiser_amc/core/utils/json_parser.dart';


class HomeModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  HomeModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  HomeModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null
        ? Data.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statusCode': statusCode,
      'module': module,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class Data {
  int? amcCount;
  int? equipmentCount;
  int? complaintCount;
  int? userCount;
  int? activeUserCount;
  int? adminCount;
  int? techCount;
  int? clientCount;
  UsageMetrics? usageMetrics;
  List<RecentComplaints>? recentComplaints;
  List<UpcomingVisits>? upcomingVisits;
  Financials? financials;
  ComplaintBreakdown? complaintBreakdown;
  AmcBreakdown? amcBreakdown;

  Data({
    this.amcCount,
    this.equipmentCount,
    this.complaintCount,
    this.userCount,
    this.activeUserCount,
    this.adminCount,
    this.techCount,
    this.clientCount,
    this.usageMetrics,
    this.recentComplaints,
    this.upcomingVisits,
    this.financials,
    this.complaintBreakdown,
    this.amcBreakdown,
  });

  Data.fromJson(Map<String, dynamic> json) {
    amcCount = JsonParser.asInt(json['amcCount']);
    equipmentCount = JsonParser.asInt(json['equipmentCount']);
    complaintCount = JsonParser.asInt(json['complaintCount']);
    userCount = JsonParser.asInt(json['userCount']);
    activeUserCount = JsonParser.asInt(json['activeUserCount']);
    adminCount = JsonParser.asInt(json['adminCount']);
    techCount = JsonParser.asInt(json['techCount']);
    clientCount = JsonParser.asInt(json['clientCount']);

    usageMetrics = json['usageMetrics'] != null
        ? UsageMetrics.fromJson(json['usageMetrics'])
        : null;

    recentComplaints = json['recentComplaints'] != null
        ? (json['recentComplaints'] as List)
        .map((e) => RecentComplaints.fromJson(e))
        .toList()
        : [];

    upcomingVisits = json['upcomingVisits'] != null
        ? (json['upcomingVisits'] as List)
        .map((e) => UpcomingVisits.fromJson(e))
        .toList()
        : [];

    financials = json['financials'] != null
        ? Financials.fromJson(json['financials'])
        : null;

    complaintBreakdown = json['complaintBreakdown'] != null
        ? ComplaintBreakdown.fromJson(json['complaintBreakdown'])
        : null;

    amcBreakdown = json['amcBreakdown'] != null
        ? AmcBreakdown.fromJson(json['amcBreakdown'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'amcCount': amcCount,
      'equipmentCount': equipmentCount,
      'complaintCount': complaintCount,
      'userCount': userCount,
      'activeUserCount': activeUserCount,
      'adminCount': adminCount,
      'techCount': techCount,
      'clientCount': clientCount,
      'usageMetrics': usageMetrics?.toJson(),
      'recentComplaints':
      recentComplaints?.map((e) => e.toJson()).toList(),
      'upcomingVisits':
      upcomingVisits?.map((e) => e.toJson()).toList(),
      'financials': financials?.toJson(),
      'complaintBreakdown': complaintBreakdown?.toJson(),
      'amcBreakdown': amcBreakdown?.toJson(),
    };
  }
}

// ================= USAGE METRICS =================

class UsageMetrics {
  int? daysActive;
  double? avgComplaintsPerDay;
  double? avgAMCsPerDay;
  double? avgEquipmentPerDay;

  UsageMetrics({
    this.daysActive,
    this.avgComplaintsPerDay,
    this.avgAMCsPerDay,
    this.avgEquipmentPerDay,
  });

  UsageMetrics.fromJson(Map<String, dynamic> json) {
    daysActive = (json['daysActive'] as num?)?.toInt();
    avgComplaintsPerDay =
        (json['avgComplaintsPerDay'] as num?)?.toDouble();
    avgAMCsPerDay =
        (json['avgAMCsPerDay'] as num?)?.toDouble();
    avgEquipmentPerDay =
        (json['avgEquipmentPerDay'] as num?)?.toDouble();
  }

  Map<String, dynamic> toJson() {
    return {
      'daysActive': daysActive,
      'avgComplaintsPerDay': avgComplaintsPerDay,
      'avgAMCsPerDay': avgAMCsPerDay,
      'avgEquipmentPerDay': avgEquipmentPerDay,
    };
  }
}

// ================= RECENT COMPLAINTS =================

class RecentComplaints {
  int? id;
  String? ticketNumber;
  String? issueDescription;
  String? status;
  String? priority;
  String? createdAt;
  ComplaintAmc? amc;
  ComplaintClient? client;

  RecentComplaints({
    this.id,
    this.ticketNumber,
    this.issueDescription,
    this.status,
    this.priority,
    this.createdAt,
    this.amc,
    this.client,
  });

  RecentComplaints.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    ticketNumber = JsonParser.asString(json['ticketNumber']);
    issueDescription = JsonParser.asString(json['issueDescription']);
    status = JsonParser.asString(json['status']);
    priority = JsonParser.asString(json['priority']);
    createdAt = JsonParser.asString(json['createdAt']);

    amc = json['amc'] != null
        ? ComplaintAmc.fromJson(json['amc'])
        : null;

    client = json['client'] != null
        ? ComplaintClient.fromJson(json['client'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticketNumber': ticketNumber,
      'issueDescription': issueDescription,
      'status': status,
      'priority': priority,
      'createdAt': createdAt,
      'amc': amc?.toJson(),
      'client': client?.toJson(),
    };
  }
}

class ComplaintAmc {
  String? contractNumber;

  ComplaintAmc({this.contractNumber});

  ComplaintAmc.fromJson(Map<String, dynamic> json) {
    contractNumber = JsonParser.asString(json['contractNumber']);
  }

  Map<String, dynamic> toJson() {
    return {
      'contractNumber': contractNumber,
    };
  }
}

class ComplaintClient {
  String? name;

  ComplaintClient({this.name});

  ComplaintClient.fromJson(Map<String, dynamic> json) {
    name = JsonParser.asString(json['name']);
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}

// ================= UPCOMING VISITS =================

class UpcomingVisits {
  List<String>? photoUrls;
  int? id;
  int? amcId;
  int? technicianId;
  String? scheduledDate;
  String? completedDate;
  String? visitType;
  String? status;
  String? serviceNotes;
  String? clientSignature;
  String? createdAt;
  String? updatedAt;
  Amc? amc;
  Technician? technician;

  UpcomingVisits({
    this.photoUrls,
    this.id,
    this.amcId,
    this.technicianId,
    this.scheduledDate,
    this.completedDate,
    this.visitType,
    this.status,
    this.serviceNotes,
    this.clientSignature,
    this.createdAt,
    this.updatedAt,
    this.amc,
    this.technician,
  });

  UpcomingVisits.fromJson(Map<String, dynamic> json) {
    photoUrls = json['photoUrls'] != null
        ? List<String>.from(json['photoUrls'])
        : [];

    id = JsonParser.asInt(json['id']);
    amcId = JsonParser.asInt(json['amcId']);
    technicianId = JsonParser.asInt(json['technicianId']);
    scheduledDate = JsonParser.asString(json['scheduledDate']);
    completedDate = JsonParser.asString(json['completedDate']);
    visitType = JsonParser.asString(json['visitType']);
    status = JsonParser.asString(json['status']);
    serviceNotes = JsonParser.asString(json['serviceNotes']);
    clientSignature = JsonParser.asString(json['clientSignature']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);

    amc = json['amc'] != null
        ? Amc.fromJson(json['amc'])
        : null;

    technician = json['technician'] != null
        ? Technician.fromJson(json['technician'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'photoUrls': photoUrls,
      'id': id,
      'amcId': amcId,
      'technicianId': technicianId,
      'scheduledDate': scheduledDate,
      'completedDate': completedDate,
      'visitType': visitType,
      'status': status,
      'serviceNotes': serviceNotes,
      'clientSignature': clientSignature,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'amc': amc?.toJson(),
      'technician': technician?.toJson(),
    };
  }
}

// ================= AMC DETAILS =================

class Amc {
  int? id;
  String? contractNumber;
  int? clientId;
  int? equipmentId;
  String? amcType;
  int? numberOfServices;
  int? assignedTechnicianId;
  String? startDate;
  String? endDate;
  String? serviceFrequency;
  String? totalAmount;
  String? hsnCode;
  String? taxRate;
  String? paidAmount;
  String? paymentStatus;
  String? status;
  String? terms;
  String? createdAt;
  String? updatedAt;
  int? companyId;
  AmcClient? client;

  Amc({
    this.id,
    this.contractNumber,
    this.clientId,
    this.equipmentId,
    this.amcType,
    this.numberOfServices,
    this.assignedTechnicianId,
    this.startDate,
    this.endDate,
    this.serviceFrequency,
    this.totalAmount,
    this.hsnCode,
    this.taxRate,
    this.paidAmount,
    this.paymentStatus,
    this.status,
    this.terms,
    this.createdAt,
    this.updatedAt,
    this.companyId,
    this.client,
  });

  Amc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
    clientId = JsonParser.asInt(json['clientId']);
    equipmentId = JsonParser.asInt(json['equipmentId']);
    amcType = JsonParser.asString(json['amcType']);
    numberOfServices = JsonParser.asInt(json['numberOfServices']);
    assignedTechnicianId = JsonParser.asInt(json['assignedTechnicianId']);
    startDate = JsonParser.asString(json['startDate']);
    endDate = JsonParser.asString(json['endDate']);
    serviceFrequency = JsonParser.asString(json['serviceFrequency']);
    totalAmount = json['totalAmount']?.toString();
    hsnCode = JsonParser.asString(json['hsnCode']);
    taxRate = json['taxRate']?.toString();
    paidAmount = json['paidAmount']?.toString();
    paymentStatus = JsonParser.asString(json['paymentStatus']);
    status = JsonParser.asString(json['status']);
    terms = JsonParser.asString(json['terms']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    companyId = JsonParser.asInt(json['companyId']);

    client = json['client'] != null
        ? AmcClient.fromJson(json['client'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contractNumber': contractNumber,
      'clientId': clientId,
      'equipmentId': equipmentId,
      'amcType': amcType,
      'numberOfServices': numberOfServices,
      'assignedTechnicianId': assignedTechnicianId,
      'startDate': startDate,
      'endDate': endDate,
      'serviceFrequency': serviceFrequency,
      'totalAmount': totalAmount,
      'hsnCode': hsnCode,
      'taxRate': taxRate,
      'paidAmount': paidAmount,
      'paymentStatus': paymentStatus,
      'status': status,
      'terms': terms,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'companyId': companyId,
      'client': client?.toJson(),
    };
  }
}

class AmcClient {
  String? name;
  String? phone;

  AmcClient({this.name, this.phone});

  AmcClient.fromJson(Map<String, dynamic> json) {
    name = JsonParser.asString(json['name']);
    phone = JsonParser.asString(json['phone']);
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
    };
  }
}

// ================= TECHNICIAN =================

class Technician {
  String? name;

  Technician({this.name});

  Technician.fromJson(Map<String, dynamic> json) {
    name = JsonParser.asString(json['name']);
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}

// ================= FINANCIALS =================

class Financials {
  String? totalRevenue;
  String? paidRevenue;
  String? pendingRevenue;

  Financials({
    this.totalRevenue,
    this.paidRevenue,
    this.pendingRevenue,
  });

  Financials.fromJson(Map<String, dynamic> json) {
    totalRevenue = json['totalRevenue']?.toString();
    paidRevenue = json['paidRevenue']?.toString();
    pendingRevenue = json['pendingRevenue']?.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRevenue': totalRevenue,
      'paidRevenue': paidRevenue,
      'pendingRevenue': pendingRevenue,
    };
  }
}

// ================= COMPLAINT BREAKDOWN =================

class ComplaintBreakdown {
  int? total;
  int? open;
  int? assigned;
  int? inProgress;
  int? resolved;
  int? closed;

  ComplaintBreakdown({
    this.total,
    this.open,
    this.assigned,
    this.inProgress,
    this.resolved,
    this.closed,
  });

  ComplaintBreakdown.fromJson(Map<String, dynamic> json) {
    total = JsonParser.asInt(json['total']);
    open = JsonParser.asInt(json['open']);
    assigned = JsonParser.asInt(json['assigned']);
    inProgress = JsonParser.asInt(json['inProgress']);
    resolved = JsonParser.asInt(json['resolved']);
    closed = JsonParser.asInt(json['closed']);
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'open': open,
      'assigned': assigned,
      'inProgress': inProgress,
      'resolved': resolved,
      'closed': closed,
    };
  }
}

// ================= AMC BREAKDOWN =================

class AmcBreakdown {
  int? totalAMCs;
  int? activeAMCs;
  int? expiredAMCs;
  int? cancelledAMCs;

  AmcBreakdown({
    this.totalAMCs,
    this.activeAMCs,
    this.expiredAMCs,
    this.cancelledAMCs,
  });

  AmcBreakdown.fromJson(Map<String, dynamic> json) {
    totalAMCs = JsonParser.asInt(json['totalAMCs']);
    activeAMCs = JsonParser.asInt(json['activeAMCs']);
    expiredAMCs = JsonParser.asInt(json['expiredAMCs']);
    cancelledAMCs = JsonParser.asInt(json['cancelledAMCs']);
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAMCs': totalAMCs,
      'activeAMCs': activeAMCs,
      'expiredAMCs': expiredAMCs,
      'cancelledAMCs': cancelledAMCs,
    };
  }
}
