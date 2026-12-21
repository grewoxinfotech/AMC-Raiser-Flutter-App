import 'package:raiser_amc/core/utils/json_parser.dart';

class EquipmentListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  EquipmentListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  EquipmentListModal.fromJson(Map<String, dynamic> json) {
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
  List<Equipments>? equipments;
  Pagination? pagination;

  Data({this.equipments, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['equipments'] != null) {
      equipments = <Equipments>[];
      json['equipments'].forEach((v) {
        equipments!.add(new Equipments.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.equipments != null) {
      data['equipments'] = this.equipments!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
  }
}

class Equipments {
  int? id;
  String? name;
  String? itemType;
  String? category;
  String? brand;
  String? modelNumber;
  String? serialNumber;
  var capacity;
  var location;
  var mapUrl;
  String? description;
  String? installationDate;
  String? warrantyExpiry;
  String? price;
  String? hsnCode;
  String? taxRate;
  var clientId;
  String? createdAt;
  String? updatedAt;
  int? companyId;
  Company? company;
  var client;

  Equipments(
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
        this.client});

  Equipments.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    itemType = JsonParser.asString(json['itemType']);
    category = JsonParser.asString(json['category']);
    brand = JsonParser.asString(json['brand']);
    modelNumber = JsonParser.asString(json['modelNumber']);
    serialNumber = JsonParser.asString(json['serialNumber']);
    capacity = json['capacity'];
    location = json['location'];
    mapUrl = json['mapUrl'];
    description = JsonParser.asString(json['description']);
    installationDate = JsonParser.asString(json['installationDate']);
    warrantyExpiry = JsonParser.asString(json['warrantyExpiry']);
    price = JsonParser.asString(json['price']);
    hsnCode = JsonParser.asString(json['hsnCode']);
    taxRate = JsonParser.asString(json['taxRate']);
    clientId = json['clientId'];
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    companyId = JsonParser.asInt(json['companyId']);
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    client = json['client'];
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
    data['client'] = this.client;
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
