import 'package:raiser_amc/core/utils/json_parser.dart';

class EquipmentDetailsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  EquipmentDetailsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  EquipmentDetailsModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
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
  List<dynamic>? amcs;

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
        json['company'] != null ? Company.fromJson(json['company']) : null;
    client =
        json['client'] != null ? Client.fromJson(json['client']) : null;
    if (json['amcs'] != null) {
      amcs = <dynamic>[];
      json['amcs'].forEach((v) {
        amcs!.add(v);
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['itemType'] = itemType;
    data['category'] = category;
    data['brand'] = brand;
    data['modelNumber'] = modelNumber;
    data['serialNumber'] = serialNumber;
    data['capacity'] = capacity;
    data['location'] = location;
    data['mapUrl'] = mapUrl;
    data['description'] = description;
    data['installationDate'] = installationDate;
    data['warrantyExpiry'] = warrantyExpiry;
    data['price'] = price;
    data['hsnCode'] = hsnCode;
    data['taxRate'] = taxRate;
    data['clientId'] = clientId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['companyId'] = companyId;
    if (company != null) {
      data['company'] = company!.toJson();
    }
    if (client != null) {
      data['client'] = client!.toJson();
    }
    if (amcs != null) {
      data['amcs'] = amcs;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class Client {
  int? id;
  String? name;
  String? businessName;
  String? phone;
  String? alternatePhone;
  String? email;
  String? street;
  String? landmark;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  String? mapUrl;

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
    businessName = json['businessName']?.toString();
    phone = json['phone']?.toString();
    alternatePhone = json['alternatePhone']?.toString();
    email = JsonParser.asString(json['email']);
    street = JsonParser.asString(json['street']);
    landmark = json['landmark']?.toString();
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = json['postalCode']?.toString();
    country = JsonParser.asString(json['country']);
    mapUrl = json['mapUrl']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['businessName'] = businessName;
    data['phone'] = phone;
    data['alternatePhone'] = alternatePhone;
    data['email'] = email;
    data['street'] = street;
    data['landmark'] = landmark;
    data['city'] = city;
    data['state'] = state;
    data['postalCode'] = postalCode;
    data['country'] = country;
    data['mapUrl'] = mapUrl;
    return data;
  }
}
