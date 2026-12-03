class AmcOverviewModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  AmcOverviewModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  AmcOverviewModal.fromJson(Map<String, dynamic> json) {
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
  Technician? technician;
  int? technicianVisits;
  int? completedVisits;
  int? totalVisits;
  String? lastVisitDate;
  int? totalComplaints;
  int? pendingComplaints;
  int? resolvedComplaints;
  List<Visits>? visits;
  List<LatestComplaints>? latestComplaints;

  Data(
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
        this.equipment,
        this.technician,
        this.technicianVisits,
        this.completedVisits,
        this.totalVisits,
        this.lastVisitDate,
        this.totalComplaints,
        this.pendingComplaints,
        this.resolvedComplaints,
        this.visits,
        this.latestComplaints});

  Data.fromJson(Map<String, dynamic> json) {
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
    technician = json['technician'] != null
        ? new Technician.fromJson(json['technician'])
        : null;
    technicianVisits = json['technicianVisits'];
    completedVisits = json['completedVisits'];
    totalVisits = json['totalVisits'];
    lastVisitDate = json['lastVisitDate'];
    totalComplaints = json['totalComplaints'];
    pendingComplaints = json['pendingComplaints'];
    resolvedComplaints = json['resolvedComplaints'];
    if (json['visits'] != null) {
      visits = <Visits>[];
      json['visits'].forEach((v) {
        visits!.add(new Visits.fromJson(v));
      });
    }
    if (json['latestComplaints'] != null) {
      latestComplaints = <LatestComplaints>[];
      json['latestComplaints'].forEach((v) {
        latestComplaints!.add(new LatestComplaints.fromJson(v));
      });
    }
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
    if (this.technician != null) {
      data['technician'] = this.technician!.toJson();
    }
    data['technicianVisits'] = this.technicianVisits;
    data['completedVisits'] = this.completedVisits;
    data['totalVisits'] = this.totalVisits;
    data['lastVisitDate'] = this.lastVisitDate;
    data['totalComplaints'] = this.totalComplaints;
    data['pendingComplaints'] = this.pendingComplaints;
    data['resolvedComplaints'] = this.resolvedComplaints;
    if (this.visits != null) {
      data['visits'] = this.visits!.map((v) => v.toJson()).toList();
    }
    if (this.latestComplaints != null) {
      data['latestComplaints'] =
          this.latestComplaints!.map((v) => v.toJson()).toList();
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
  var notes;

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
        this.notes});

  Client.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    uuid = json['uuid'];
    name = json['name'];
    businessName = json['businessName'];
    email = json['email'];
    phone = json['phone'];
    alternatePhone = json['alternatePhone'];
    gstNumber = json['gstNumber'];
    street = json['street'];
    landmark = json['landmark'];
    city = json['city'];
    state = json['state'];
    postalCode = json['postalCode'];
    country = json['country'];
    mapUrl = json['mapUrl'];
    notes = json['notes'];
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
    data['notes'] = this.notes;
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
    id = json['id'];
    name = json['name'];
    itemType = json['itemType'];
    category = json['category'];
    brand = json['brand'];
    modelNumber = json['modelNumber'];
    serialNumber = json['serialNumber'];
    capacity = json['capacity'];
    location = json['location'];
    mapUrl = json['mapUrl'];
    description = json['description'];
    installationDate = json['installationDate'];
    warrantyExpiry = json['warrantyExpiry'];
    price = json['price'];
    hsnCode = json['hsnCode'];
    taxRate = json['taxRate'];
    clientId = json['clientId'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    companyId = json['companyId'];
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

class Technician {
  int? id;
  String? uuid;
  String? name;
  String? email;
  String? phone;

  Technician({this.id, this.uuid, this.name, this.email, this.phone});

  Technician.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    uuid = json['uuid'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['uuid'] = this.uuid;
    data['name'] = this.name;
    data['email'] = this.email;
    data['phone'] = this.phone;
    return data;
  }
}

class Visits {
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
  Technician? technician;

  Visits(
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
        this.technician});

  Visits.fromJson(Map<String, dynamic> json) {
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
    if (this.technician != null) {
      data['technician'] = this.technician!.toJson();
    }
    return data;
  }
}

class LatestComplaints {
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

  LatestComplaints(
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
        this.updatedAt});

  LatestComplaints.fromJson(Map<String, dynamic> json) {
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
    return data;
  }
}
