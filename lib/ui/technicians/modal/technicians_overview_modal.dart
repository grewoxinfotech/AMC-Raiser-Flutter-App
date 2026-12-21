import 'package:raiser_amc/core/utils/json_parser.dart';


class TechniciansOverviewModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  TechniciansOverviewModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  TechniciansOverviewModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null
        ? Data.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['status'] = status;
    json['statusCode'] = statusCode;
    json['module'] = module;
    json['message'] = message;
    if (data != null) {
      json['data'] = data!.toJson();
    }
    return json;
  }
}

class Data {
  Technician? technician;
  Stats? stats;
  List<ServiceVisits>? serviceVisits;
  List<Complaints>? complaints;

  Data({
    this.technician,
    this.stats,
    this.serviceVisits,
    this.complaints,
  });

  Data.fromJson(Map<String, dynamic> json) {
    technician = json['technician'] != null
        ? Technician.fromJson(json['technician'])
        : null;

    stats = json['stats'] != null
        ? Stats.fromJson(json['stats'])
        : null;

    serviceVisits = (json['serviceVisits'] as List?)
        ?.map((v) => ServiceVisits.fromJson(v))
        .toList();

    complaints = (json['complaints'] as List?)
        ?.map((v) => Complaints.fromJson(v))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    if (technician != null) {
      json['technician'] = technician!.toJson();
    }

    if (stats != null) {
      json['stats'] = stats!.toJson();
    }

    if (serviceVisits != null) {
      json['serviceVisits'] =
          serviceVisits!.map((v) => v.toJson()).toList();
    }

    if (complaints != null) {
      json['complaints'] =
          complaints!.map((v) => v.toJson()).toList();
    }

    return json;
  }
}

class Technician {
  int? id;
  String? uuid;
  String? name;
  String? email;
  String? role;
  String? phone;
  dynamic alternatePhone;
  dynamic businessName;
  dynamic gstNumber;
  String? street;
  dynamic landmark;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  dynamic mapUrl;
  dynamic notes;
  String? documentStatus;
  String? status;
  bool? otpLoginEnabled;
  String? createdAt;
  String? updatedAt;
  int? companyId;

  Technician({
    this.id,
    this.uuid,
    this.name,
    this.email,
    this.role,
    this.phone,
    this.alternatePhone,
    this.businessName,
    this.gstNumber,
    this.street,
    this.landmark,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.mapUrl,
    this.notes,
    this.documentStatus,
    this.status,
    this.otpLoginEnabled,
    this.createdAt,
    this.updatedAt,
    this.companyId,
  });

  Technician.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    uuid = JsonParser.asString(json['uuid']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    role = JsonParser.asString(json['role']);
    phone = JsonParser.asString(json['phone']);
    alternatePhone = json['alternatePhone'];
    businessName = json['businessName'];
    gstNumber = json['gstNumber'];
    street = JsonParser.asString(json['street']);
    landmark = json['landmark'];
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    mapUrl = json['mapUrl'];
    notes = json['notes'];
    documentStatus = JsonParser.asString(json['documentStatus']);
    status = JsonParser.asString(json['status']);
    otpLoginEnabled = JsonParser.asBool(json['otpLoginEnabled']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    companyId = JsonParser.asInt(json['companyId']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['id'] = id;
    json['uuid'] = uuid;
    json['name'] = name;
    json['email'] = email;
    json['role'] = role;
    json['phone'] = phone;
    json['alternatePhone'] = alternatePhone;
    json['businessName'] = businessName;
    json['gstNumber'] = gstNumber;
    json['street'] = street;
    json['landmark'] = landmark;
    json['city'] = city;
    json['state'] = state;
    json['postalCode'] = postalCode;
    json['country'] = country;
    json['mapUrl'] = mapUrl;
    json['notes'] = notes;
    json['documentStatus'] = documentStatus;
    json['status'] = status;
    json['otpLoginEnabled'] = otpLoginEnabled;
    json['createdAt'] = createdAt;
    json['updatedAt'] = updatedAt;
    json['companyId'] = companyId;

    return json;
  }
}

class Stats {
  int? totalServices;
  int? completedServices;
  int? pendingServices;
  int? inProgressServices;
  int? cancelledServices;
  int? completionRate;
  int? totalComplaints;
  int? resolvedComplaints;
  int? pendingComplaints;

  Stats({
    this.totalServices,
    this.completedServices,
    this.pendingServices,
    this.inProgressServices,
    this.cancelledServices,
    this.completionRate,
    this.totalComplaints,
    this.resolvedComplaints,
    this.pendingComplaints,
  });

  Stats.fromJson(Map<String, dynamic> json) {
    totalServices = JsonParser.asInt(json['totalServices']);
    completedServices = JsonParser.asInt(json['completedServices']);
    pendingServices = JsonParser.asInt(json['pendingServices']);
    inProgressServices = JsonParser.asInt(json['inProgressServices']);
    cancelledServices = JsonParser.asInt(json['cancelledServices']);
    completionRate = JsonParser.asInt(json['completionRate']);
    totalComplaints = JsonParser.asInt(json['totalComplaints']);
    resolvedComplaints = JsonParser.asInt(json['resolvedComplaints']);
    pendingComplaints = JsonParser.asInt(json['pendingComplaints']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['totalServices'] = totalServices;
    json['completedServices'] = completedServices;
    json['pendingServices'] = pendingServices;
    json['inProgressServices'] = inProgressServices;
    json['cancelledServices'] = cancelledServices;
    json['completionRate'] = completionRate;
    json['totalComplaints'] = totalComplaints;
    json['resolvedComplaints'] = resolvedComplaints;
    json['pendingComplaints'] = pendingComplaints;

    return json;
  }
}

class ServiceVisits {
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

  ServiceVisits({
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
  });

  ServiceVisits.fromJson(Map<String, dynamic> json) {
    photoUrls = (json['photoUrls'] as List?)
        ?.map((e) => e.toString())
        .toList();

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
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['photoUrls'] = photoUrls;
    json['id'] = id;
    json['amcId'] = amcId;
    json['technicianId'] = technicianId;
    json['scheduledDate'] = scheduledDate;
    json['completedDate'] = completedDate;
    json['visitType'] = visitType;
    json['status'] = status;
    json['serviceNotes'] = serviceNotes;
    json['clientSignature'] = clientSignature;
    json['createdAt'] = createdAt;
    json['updatedAt'] = updatedAt;

    if (amc != null) {
      json['amc'] = amc!.toJson();
    }

    return json;
  }
}

// Only ONE Amc class in the complete file.
class Amc {
  int? id;
  String? contractNumber;
  String? amcType;
  String? startDate;
  String? endDate;
  String? status;
  Client? client;
  Equipment? equipment;

  Amc({
    this.id,
    this.contractNumber,
    this.amcType,
    this.startDate,
    this.endDate,
    this.status,
    this.client,
    this.equipment,
  });

  Amc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
    amcType = JsonParser.asString(json['amcType']);
    startDate = JsonParser.asString(json['startDate']);
    endDate = JsonParser.asString(json['endDate']);
    status = JsonParser.asString(json['status']);

    client = json['client'] != null
        ? Client.fromJson(json['client'])
        : null;

    equipment = json['equipment'] != null
        ? Equipment.fromJson(json['equipment'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['id'] = id;
    json['contractNumber'] = contractNumber;
    json['amcType'] = amcType;
    json['startDate'] = startDate;
    json['endDate'] = endDate;
    json['status'] = status;

    if (client != null) {
      json['client'] = client!.toJson();
    }

    if (equipment != null) {
      json['equipment'] = equipment!.toJson();
    }

    return json;
  }
}

class Client {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? street;
  String? city;
  String? state;

  Client({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.street,
    this.city,
    this.state,
  });

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    phone = JsonParser.asString(json['phone']);
    email = JsonParser.asString(json['email']);
    street = JsonParser.asString(json['street']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['id'] = id;
    json['name'] = name;
    json['phone'] = phone;
    json['email'] = email;
    json['street'] = street;
    json['city'] = city;
    json['state'] = state;

    return json;
  }
}

class Equipment {
  int? id;
  String? name;
  String? modelNumber;

  Equipment({
    this.id,
    this.name,
    this.modelNumber,
  });

  Equipment.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    modelNumber = JsonParser.asString(json['modelNumber']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['id'] = id;
    json['name'] = name;
    json['modelNumber'] = modelNumber;

    return json;
  }
}

class Complaints {
  int? id;
  String? ticketNumber;
  int? amcId;
  int? clientId;
  int? assignedTechnicianId;
  String? issueDescription;
  String? priority;
  String? status;
  String? resolutionNotes;
  dynamic resolvedAt;
  dynamic updatedBy;
  String? createdAt;
  String? updatedAt;
  Client? client;
  Amc? amc;

  Complaints({
    this.id,
    this.ticketNumber,
    this.amcId,
    this.clientId,
    this.assignedTechnicianId,
    this.issueDescription,
    this.priority,
    this.status,
    this.resolutionNotes,
    this.resolvedAt,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.client,
    this.amc,
  });

  Complaints.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    ticketNumber = JsonParser.asString(json['ticketNumber']);
    amcId = JsonParser.asInt(json['amcId']);
    clientId = JsonParser.asInt(json['clientId']);
    assignedTechnicianId = JsonParser.asInt(json['assignedTechnicianId']);
    issueDescription = JsonParser.asString(json['issueDescription']);
    priority = JsonParser.asString(json['priority']);
    status = JsonParser.asString(json['status']);
    resolutionNotes = JsonParser.asString(json['resolutionNotes']);
    resolvedAt = json['resolvedAt'];
    updatedBy = json['updatedBy'];
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);

    client = json['client'] != null
        ? Client.fromJson(json['client'])
        : null;

    amc = json['amc'] != null
        ? Amc.fromJson(json['amc'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['id'] = id;
    json['ticketNumber'] = ticketNumber;
    json['amcId'] = amcId;
    json['clientId'] = clientId;
    json['assignedTechnicianId'] = assignedTechnicianId;
    json['issueDescription'] = issueDescription;
    json['priority'] = priority;
    json['status'] = status;
    json['resolutionNotes'] = resolutionNotes;
    json['resolvedAt'] = resolvedAt;
    json['updatedBy'] = updatedBy;
    json['createdAt'] = createdAt;
    json['updatedAt'] = updatedAt;

    if (client != null) {
      json['client'] = client!.toJson();
    }

    if (amc != null) {
      json['amc'] = amc!.toJson();
    }

    return json;
  }
}
