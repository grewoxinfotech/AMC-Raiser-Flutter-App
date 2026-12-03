class ComplaintsListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ComplaintsListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  ComplaintsListModal.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    module = json['module'];
    message = json['message'];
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
    id = json['id'];
    ticketNumber = json['ticketNumber'];
    amcId = json['amcId'];
    clientId = json['clientId'];
    assignedTechnicianId = json['assignedTechnicianId'];
    issueDescription = json['issueDescription'];
    priority = json['priority'];
    status = json['status'];
    resolutionNotes = json['resolutionNotes'];
    resolvedAt = json['resolvedAt'];
    updatedBy = json['updatedBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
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
    id = json['id'];
    uuid = json['uuid'];
    name = json['name'];
    businessName = json['businessName'];
    email = json['email'];
    phone = json['phone'];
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
    id = json['id'];
    uuid = json['uuid'];
    name = json['name'];
    phone = json['phone'];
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
    id = json['id'];
    contractNumber = json['contractNumber'];
    clientId = json['clientId'];
    equipmentId = json['equipmentId'];
    amcType = json['amcType'];
    numberOfServices = json['numberOfServices'];
    assignedTechnicianId = json['assignedTechnicianId'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    serviceFrequency = json['serviceFrequency'];
    totalAmount = json['totalAmount'];
    hsnCode = json['hsnCode'];
    taxRate = json['taxRate'];
    paidAmount = json['paidAmount'];
    paymentStatus = json['paymentStatus'];
    status = json['status'];
    terms = json['terms'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    companyId = json['companyId'];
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
    id = json['id'];
    name = json['name'];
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
    id = json['id'];
    name = json['name'];
    category = json['category'];
    brand = json['brand'];
    modelNumber = json['modelNumber'];
    serialNumber = json['serialNumber'];
    location = json['location'];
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
    total = json['total'];
    page = json['page'];
    limit = json['limit'];
    totalPages = json['totalPages'];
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
