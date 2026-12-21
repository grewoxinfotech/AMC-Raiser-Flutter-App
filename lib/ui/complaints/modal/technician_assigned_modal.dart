import 'package:raiser_amc/core/utils/json_parser.dart';

class TechnicianAssignedModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  TechnicianAssignedModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  TechnicianAssignedModal.fromJson(Map<String, dynamic> json) {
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
  int? id;
  String? ticketNumber;
  int? amcId;
  int? clientId;
  int? assignedTechnicianId;
  String? issueDescription;
  String? priority;
  String? status;
  String? resolutionNotes;
  var resolvedAt;
  var updatedBy;
  String? createdAt;
  String? updatedAt;
  Client? client;
  var assignedTechnician;
  var updater;
  Amc? amc;

  Data(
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
        this.updater,
        this.amc});

  Data.fromJson(Map<String, dynamic> json) {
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
    client =
    json['client'] != null ? new Client.fromJson(json['client']) : null;
    assignedTechnician = json['assignedTechnician'];
    updater = json['updater'];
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
    data['assignedTechnician'] = this.assignedTechnician;
    data['updater'] = this.updater;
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
  var alternatePhone;
  var gstNumber;
  String? street;
  var landmark;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  var mapUrl;
  String? status;
  int? companyId;

  Client(
      {this.id,
        this.uuid,
        this.name,
        this.businessName,
        this.email,
        this.phone,
        this.alternatePhone,
        this.gstNumber,
        this.street,
        this.landmark,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.mapUrl,
        this.status,
        this.companyId});

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    uuid = JsonParser.asString(json['uuid']);
    name = JsonParser.asString(json['name']);
    businessName = json['businessName'];
    email = JsonParser.asString(json['email']);
    phone = JsonParser.asString(json['phone']);
    alternatePhone = json['alternatePhone'];
    gstNumber = json['gstNumber'];
    street = JsonParser.asString(json['street']);
    landmark = json['landmark'];
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    mapUrl = json['mapUrl'];
    status = JsonParser.asString(json['status']);
    companyId = JsonParser.asInt(json['companyId']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['uuid'] = this.uuid;
    data['name'] = this.name;
    data['businessName'] = this.businessName;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['alternatePhone'] = this.alternatePhone;
    data['gstNumber'] = this.gstNumber;
    data['street'] = this.street;
    data['landmark'] = this.landmark;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['country'] = this.country;
    data['mapUrl'] = this.mapUrl;
    data['status'] = this.status;
    data['companyId'] = this.companyId;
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
    if (this.equipment != null) {
      data['equipment'] = this.equipment!.toJson();
    }
    return data;
  }
}

class Equipment {
  int? id;
  String? name;
  String? itemType;
  String? category;
  String? brand;
  String? modelNumber;
  String? serialNumber;
  String? capacity;
  String? location;
  String? mapUrl;
  String? description;
  String? installationDate;
  String? warrantyExpiry;
  String? price;
  String? hsnCode;
  String? taxRate;
  int? clientId;
  String? createdAt;
  String? updatedAt;
  int? companyId;

  Equipment(
      {this.id,
        this.name,
        this.itemType,
        this.category,
        this.brand,
        this.modelNumber,
        this.serialNumber,
        this.capacity,
        this.location,
        this.mapUrl,
        this.description,
        this.installationDate,
        this.warrantyExpiry,
        this.price,
        this.hsnCode,
        this.taxRate,
        this.clientId,
        this.createdAt,
        this.updatedAt,
        this.companyId});

  Equipment.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    itemType = JsonParser.asString(json['itemType']);
    category = JsonParser.asString(json['category']);
    brand = JsonParser.asString(json['brand']);
    modelNumber = JsonParser.asString(json['modelNumber']);
    serialNumber = JsonParser.asString(json['serialNumber']);
    capacity = JsonParser.asString(json['capacity']);
    location = JsonParser.asString(json['location']);
    mapUrl = JsonParser.asString(json['mapUrl']);
    description = JsonParser.asString(json['description']);
    installationDate = JsonParser.asString(json['installationDate']);
    warrantyExpiry = JsonParser.asString(json['warrantyExpiry']);
    price = JsonParser.asString(json['price']);
    hsnCode = JsonParser.asString(json['hsnCode']);
    taxRate = JsonParser.asString(json['taxRate']);
    clientId = JsonParser.asInt(json['clientId']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    companyId = JsonParser.asInt(json['companyId']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['itemType'] = this.itemType;
    data['category'] = this.category;
    data['brand'] = this.brand;
    data['modelNumber'] = this.modelNumber;
    data['serialNumber'] = this.serialNumber;
    data['capacity'] = this.capacity;
    data['location'] = this.location;
    data['mapUrl'] = this.mapUrl;
    data['description'] = this.description;
    data['installationDate'] = this.installationDate;
    data['warrantyExpiry'] = this.warrantyExpiry;
    data['price'] = this.price;
    data['hsnCode'] = this.hsnCode;
    data['taxRate'] = this.taxRate;
    data['clientId'] = this.clientId;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['companyId'] = this.companyId;
    return data;
  }
}
