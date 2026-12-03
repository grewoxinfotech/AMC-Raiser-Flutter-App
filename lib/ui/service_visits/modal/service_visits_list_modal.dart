class ServiceVisitsListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ServiceVisitsListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  ServiceVisitsListModal.fromJson(Map<String, dynamic> json) {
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
  List<ServiceVisits>? serviceVisits;
  Pagination? pagination;

  Data({this.serviceVisits, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['serviceVisits'] != null) {
      serviceVisits = <ServiceVisits>[];
      json['serviceVisits'].forEach((v) {
        serviceVisits!.add(new ServiceVisits.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.serviceVisits != null) {
      data['serviceVisits'] =
          this.serviceVisits!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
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
  Technician? technician;

  ServiceVisits(
      {this.photoUrls,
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
        this.technician});

  ServiceVisits.fromJson(Map<String, dynamic> json) {
    photoUrls = json['photoUrls'].cast<String>();
    id = json['id'];
    amcId = json['amcId'];
    technicianId = json['technicianId'];
    scheduledDate = json['scheduledDate'];
    completedDate = json['completedDate'];
    visitType = json['visitType'];
    status = json['status'];
    serviceNotes = json['serviceNotes'];
    clientSignature = json['clientSignature'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    amc = json['amc'] != null ? new Amc.fromJson(json['amc']) : null;
    technician = json['technician'] != null
        ? new Technician.fromJson(json['technician'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['photoUrls'] = this.photoUrls;
    data['id'] = this.id;
    data['amcId'] = this.amcId;
    data['technicianId'] = this.technicianId;
    data['scheduledDate'] = this.scheduledDate;
    data['completedDate'] = this.completedDate;
    data['visitType'] = this.visitType;
    data['status'] = this.status;
    data['serviceNotes'] = this.serviceNotes;
    data['clientSignature'] = this.clientSignature;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    if (this.amc != null) {
      data['amc'] = this.amc!.toJson();
    }
    if (this.technician != null) {
      data['technician'] = this.technician!.toJson();
    }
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
  Client? client;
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
        this.client,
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
    client =
    json['client'] != null ? new Client.fromJson(json['client']) : null;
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
    if (this.client != null) {
      data['client'] = this.client!.toJson();
    }
    if (this.equipment != null) {
      data['equipment'] = this.equipment!.toJson();
    }
    return data;
  }
}

class Client {
  int? id;
  String? name;
  var businessName;
  String? phone;
  var alternatePhone;
  String? email;
  String? street;
  var landmark;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  var mapUrl;

  Client(
      {this.id,
        this.name,
        this.businessName,
        this.phone,
        this.alternatePhone,
        this.email,
        this.street,
        this.landmark,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.mapUrl});

  Client.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    businessName = json['businessName'];
    phone = json['phone'];
    alternatePhone = json['alternatePhone'];
    email = json['email'];
    street = json['street'];
    landmark = json['landmark'];
    city = json['city'];
    state = json['state'];
    postalCode = json['postalCode'];
    country = json['country'];
    mapUrl = json['mapUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['businessName'] = this.businessName;
    data['phone'] = this.phone;
    data['alternatePhone'] = this.alternatePhone;
    data['email'] = this.email;
    data['street'] = this.street;
    data['landmark'] = this.landmark;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['country'] = this.country;
    data['mapUrl'] = this.mapUrl;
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

class Technician {
  int? id;
  String? name;
  String? phone;
  String? email;

  Technician({this.id, this.name, this.phone, this.email});

  Technician.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['phone'] = this.phone;
    data['email'] = this.email;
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
