import 'package:raiser_amc/core/utils/json_parser.dart';

class EquipmentOverviewModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  EquipmentOverviewModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  EquipmentOverviewModal.fromJson(Map<String, dynamic> json) {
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
  Company? company;
  Client? client;
  List<Amcs>? amcs;

  Data(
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
        this.companyId,
        this.company,
        this.client,
        this.amcs});

  Data.fromJson(Map<String, dynamic> json) {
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
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    client =
    json['client'] != null ? new Client.fromJson(json['client']) : null;
    if (json['amcs'] != null) {
      amcs = <Amcs>[];
      json['amcs'].forEach((v) {
        amcs!.add(new Amcs.fromJson(v));
      });
    }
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
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    if (this.client != null) {
      data['client'] = this.client!.toJson();
    }
    if (this.amcs != null) {
      data['amcs'] = this.amcs!.map((v) => v.toJson()).toList();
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
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    businessName = json['businessName'];
    phone = JsonParser.asString(json['phone']);
    alternatePhone = json['alternatePhone'];
    email = JsonParser.asString(json['email']);
    street = JsonParser.asString(json['street']);
    landmark = json['landmark'];
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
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

class Amcs {
  int? id;
  String? contractNumber;
  String? amcType;
  String? startDate;
  String? endDate;
  String? status;
  String? serviceFrequency;
  int? numberOfServices;
  String? totalAmount;
  String? paymentStatus;
  Technician? technician;
  List<ServiceVisits>? serviceVisits;
  List<Complaints>? complaints;

  Amcs(
      {this.id,
        this.contractNumber,
        this.amcType,
        this.startDate,
        this.endDate,
        this.status,
        this.serviceFrequency,
        this.numberOfServices,
        this.totalAmount,
        this.paymentStatus,
        this.technician,
        this.serviceVisits,
        this.complaints});

  Amcs.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
    amcType = JsonParser.asString(json['amcType']);
    startDate = JsonParser.asString(json['startDate']);
    endDate = JsonParser.asString(json['endDate']);
    status = JsonParser.asString(json['status']);
    serviceFrequency = JsonParser.asString(json['serviceFrequency']);
    numberOfServices = JsonParser.asInt(json['numberOfServices']);
    totalAmount = JsonParser.asString(json['totalAmount']);
    paymentStatus = JsonParser.asString(json['paymentStatus']);
    technician = json['technician'] != null
        ? new Technician.fromJson(json['technician'])
        : null;
    if (json['serviceVisits'] != null) {
      serviceVisits = <ServiceVisits>[];
      json['serviceVisits'].forEach((v) {
        serviceVisits!.add(new ServiceVisits.fromJson(v));
      });
    }
    if (json['complaints'] != null) {
      complaints = <Complaints>[];
      json['complaints'].forEach((v) {
        complaints!.add(new Complaints.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contractNumber'] = this.contractNumber;
    data['amcType'] = this.amcType;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['status'] = this.status;
    data['serviceFrequency'] = this.serviceFrequency;
    data['numberOfServices'] = this.numberOfServices;
    data['totalAmount'] = this.totalAmount;
    data['paymentStatus'] = this.paymentStatus;
    if (this.technician != null) {
      data['technician'] = this.technician!.toJson();
    }
    if (this.serviceVisits != null) {
      data['serviceVisits'] =
          this.serviceVisits!.map((v) => v.toJson()).toList();
    }
    if (this.complaints != null) {
      data['complaints'] = this.complaints!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Technician {
  int? id;
  String? name;
  String? phone;

  Technician({this.id, this.name, this.phone});

  Technician.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    phone = JsonParser.asString(json['phone']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['phone'] = this.phone;
    return data;
  }
}

class ServiceVisits {
  int? id;
  String? status;
  String? scheduledDate;
  String? completedDate;

  ServiceVisits({this.id, this.status, this.scheduledDate, this.completedDate});

  ServiceVisits.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    status = JsonParser.asString(json['status']);
    scheduledDate = JsonParser.asString(json['scheduledDate']);
    completedDate = JsonParser.asString(json['completedDate']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['status'] = this.status;
    data['scheduledDate'] = this.scheduledDate;
    data['completedDate'] = this.completedDate;
    return data;
  }
}

class Complaints {
  int? id;
  String? status;
  String? priority;

  Complaints({this.id, this.status, this.priority});

  Complaints.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    status = JsonParser.asString(json['status']);
    priority = JsonParser.asString(json['priority']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['status'] = this.status;
    data['priority'] = this.priority;
    return data;
  }
}
