import 'package:raiser_amc/core/utils/json_parser.dart';

class ComplaintsListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ComplaintsListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  ComplaintsListModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    data['module'] = this.module;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<Complaints>? complaints;
  Pagination? pagination;

  Data({this.complaints, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['complaints'] != null) {
      complaints = <Complaints>[];
      json['complaints'].forEach((v) {
        complaints!.add(new Complaints.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.complaints != null) {
      data['complaints'] = this.complaints!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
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
  String? resolvedAt;
  int? updatedBy;
  String? createdAt;
  String? updatedAt;
  Client? client;
  AssignedTechnician? assignedTechnician;
  Amc? amc;

  Complaints(
      {this.id,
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
        this.assignedTechnician,
        this.amc});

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
    resolvedAt = JsonParser.asString(json['resolvedAt']);
    updatedBy = JsonParser.asInt(json['updatedBy']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    client =
    json['client'] != null ? new Client.fromJson(json['client']) : null;
    assignedTechnician = json['assignedTechnician'] != null
        ? new AssignedTechnician.fromJson(json['assignedTechnician'])
        : null;
    amc = json['amc'] != null ? new Amc.fromJson(json['amc']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticketNumber'] = this.ticketNumber;
    data['amcId'] = this.amcId;
    data['clientId'] = this.clientId;
    data['assignedTechnicianId'] = this.assignedTechnicianId;
    data['issueDescription'] = this.issueDescription;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['resolutionNotes'] = this.resolutionNotes;
    data['resolvedAt'] = this.resolvedAt;
    data['updatedBy'] = this.updatedBy;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    if (this.client != null) {
      data['client'] = this.client!.toJson();
    }
    if (this.assignedTechnician != null) {
      data['assignedTechnician'] = this.assignedTechnician!.toJson();
    }
    if (this.amc != null) {
      data['amc'] = this.amc!.toJson();
    }
    return data;
  }
}

class Client {
  int? id;
  String? uuid;
  String? name;
  var businessName;
  String? email;
  String? phone;

  Client(
      {this.id,
        this.uuid,
        this.name,
        this.businessName,
        this.email,
        this.phone});

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    uuid = JsonParser.asString(json['uuid']);
    name = JsonParser.asString(json['name']);
    businessName = json['businessName'];
    email = JsonParser.asString(json['email']);
    phone = JsonParser.asString(json['phone']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['uuid'] = this.uuid;
    data['name'] = this.name;
    data['businessName'] = this.businessName;
    data['email'] = this.email;
    data['phone'] = this.phone;
    return data;
  }
}

class AssignedTechnician {
  int? id;
  String? uuid;
  String? name;
  String? phone;

  AssignedTechnician({this.id, this.uuid, this.name, this.phone});

  AssignedTechnician.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    uuid = JsonParser.asString(json['uuid']);
    name = JsonParser.asString(json['name']);
    phone = JsonParser.asString(json['phone']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['uuid'] = this.uuid;
    data['name'] = this.name;
    data['phone'] = this.phone;
    return data;
  }
}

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
  Company? company;
  Equipment? equipment;

  Amc(
      {this.id,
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
        this.company,
        this.equipment});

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
    totalAmount = JsonParser.asString(json['totalAmount']);
    hsnCode = JsonParser.asString(json['hsnCode']);
    taxRate = JsonParser.asString(json['taxRate']);
    paidAmount = JsonParser.asString(json['paidAmount']);
    paymentStatus = JsonParser.asString(json['paymentStatus']);
    status = JsonParser.asString(json['status']);
    terms = JsonParser.asString(json['terms']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    companyId = JsonParser.asInt(json['companyId']);
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    equipment = json['equipment'] != null
        ? new Equipment.fromJson(json['equipment'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contractNumber'] = this.contractNumber;
    data['clientId'] = this.clientId;
    data['equipmentId'] = this.equipmentId;
    data['amcType'] = this.amcType;
    data['numberOfServices'] = this.numberOfServices;
    data['assignedTechnicianId'] = this.assignedTechnicianId;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['serviceFrequency'] = this.serviceFrequency;
    data['totalAmount'] = this.totalAmount;
    data['hsnCode'] = this.hsnCode;
    data['taxRate'] = this.taxRate;
    data['paidAmount'] = this.paidAmount;
    data['paymentStatus'] = this.paymentStatus;
    data['status'] = this.status;
    data['terms'] = this.terms;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['companyId'] = this.companyId;
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    if (this.equipment != null) {
      data['equipment'] = this.equipment!.toJson();
    }
    return data;
  }
}

class Company {
  int? id;
  String? name;

  Company({this.id, this.name});

  Company.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}

class Equipment {
  int? id;
  String? name;
  String? category;
  String? brand;
  String? modelNumber;
  String? serialNumber;
  String? location;

  Equipment(
      {this.id,
        this.name,
        this.category,
        this.brand,
        this.modelNumber,
        this.serialNumber,
        this.location});

  Equipment.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    category = JsonParser.asString(json['category']);
    brand = JsonParser.asString(json['brand']);
    modelNumber = JsonParser.asString(json['modelNumber']);
    serialNumber = JsonParser.asString(json['serialNumber']);
    location = JsonParser.asString(json['location']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['category'] = this.category;
    data['brand'] = this.brand;
    data['modelNumber'] = this.modelNumber;
    data['serialNumber'] = this.serialNumber;
    data['location'] = this.location;
    return data;
  }
}

class Pagination {
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  Pagination({this.total, this.page, this.limit, this.totalPages});

  Pagination.fromJson(Map<String, dynamic> json) {
    total = JsonParser.asInt(json['total']);
    page = JsonParser.asInt(json['page']);
    limit = JsonParser.asInt(json['limit']);
    totalPages = JsonParser.asInt(json['totalPages']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = this.total;
    data['page'] = this.page;
    data['limit'] = this.limit;
    data['totalPages'] = this.totalPages;
    return data;
  }
}
