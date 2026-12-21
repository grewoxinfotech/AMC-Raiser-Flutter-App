import 'package:raiser_amc/core/utils/json_parser.dart';

class TechnicianHomeModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  TechnicianHomeModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  TechnicianHomeModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['status'] = status;
    data['statusCode'] = statusCode;
    data['module'] = module;
    data['message'] = message;

    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }

    return data;
  }
}

class Data {
  int? todayVisits;
  int? pendingComplaints;
  int? totalPendingVisits;
  List<RecentComplaints>? recentComplaints;
  List<RecentVisits>? recentVisits;

  Data({
    this.todayVisits,
    this.pendingComplaints,
    this.totalPendingVisits,
    this.recentComplaints,
    this.recentVisits,
  });

  Data.fromJson(Map<String, dynamic> json) {
    todayVisits = JsonParser.asInt(json['todayVisits']);
    pendingComplaints = JsonParser.asInt(json['pendingComplaints']);
    totalPendingVisits = JsonParser.asInt(json['totalPendingVisits']);

    if (json['recentComplaints'] != null) {
      recentComplaints = <RecentComplaints>[];
      json['recentComplaints'].forEach((v) {
        recentComplaints!.add(RecentComplaints.fromJson(v));
      });
    }

    if (json['recentVisits'] != null) {
      recentVisits = <RecentVisits>[];
      json['recentVisits'].forEach((v) {
        recentVisits!.add(RecentVisits.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['todayVisits'] = todayVisits;
    data['pendingComplaints'] = pendingComplaints;
    data['totalPendingVisits'] = totalPendingVisits;

    if (recentComplaints != null) {
      data['recentComplaints'] =
          recentComplaints!.map((v) => v.toJson()).toList();
    }

    if (recentVisits != null) {
      data['recentVisits'] =
          recentVisits!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class RecentComplaints {
  int? id;
  String? ticketNumber;
  String? issueDescription;
  String? status;
  String? createdAt;
  Client? client;
  ComplaintAmc? amc;

  RecentComplaints({
    this.id,
    this.ticketNumber,
    this.issueDescription,
    this.status,
    this.createdAt,
    this.client,
    this.amc,
  });

  RecentComplaints.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    ticketNumber = JsonParser.asString(json['ticketNumber']);
    issueDescription = JsonParser.asString(json['issueDescription']);
    status = JsonParser.asString(json['status']);
    createdAt = JsonParser.asString(json['createdAt']);

    client = json['client'] != null
        ? Client.fromJson(json['client'])
        : null;

    amc = json['amc'] != null
        ? ComplaintAmc.fromJson(json['amc'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['id'] = id;
    data['ticketNumber'] = ticketNumber;
    data['issueDescription'] = issueDescription;
    data['status'] = status;
    data['createdAt'] = createdAt;

    if (client != null) {
      data['client'] = client!.toJson();
    }

    if (amc != null) {
      data['amc'] = amc!.toJson();
    }

    return data;
  }
}

class Client {
  int? id;
  String? name;

  Client({
    this.id,
    this.name,
  });

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['id'] = id;
    data['name'] = name;

    return data;
  }
}

// AMC for Recent Complaints
class ComplaintAmc {
  int? id;
  String? contractNumber;
  Client? equipment;

  ComplaintAmc({
    this.id,
    this.contractNumber,
    this.equipment,
  });

  ComplaintAmc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);

    equipment = json['equipment'] != null
        ? Client.fromJson(json['equipment'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['id'] = id;
    data['contractNumber'] = contractNumber;

    if (equipment != null) {
      data['equipment'] = equipment!.toJson();
    }

    return data;
  }
}

class RecentVisits {
  int? id;
  String? visitType;
  String? scheduledDate;
  String? status;
  VisitAmc? amc;

  RecentVisits({
    this.id,
    this.visitType,
    this.scheduledDate,
    this.status,
    this.amc,
  });

  RecentVisits.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    visitType = JsonParser.asString(json['visitType']);
    scheduledDate = JsonParser.asString(json['scheduledDate']);
    status = JsonParser.asString(json['status']);
    amc = json['amc'] != null
        ? VisitAmc.fromJson(json['amc'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['id'] = id;
    data['visitType'] = visitType;
    data['scheduledDate'] = scheduledDate;
    data['status'] = status;

    if (amc != null) {
      data['amc'] = amc!.toJson();
    }

    return data;
  }
}

// AMC for Recent Visits
class VisitAmc {
  int? id;
  String? contractNumber;
  Client? client;

  VisitAmc({
    this.id,
    this.contractNumber,
    this.client,
  });

  VisitAmc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);

    client = json['client'] != null
        ? Client.fromJson(json['client'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['id'] = id;
    data['contractNumber'] = contractNumber;

    if (client != null) {
      data['client'] = client!.toJson();
    }

    return data;
  }
}
