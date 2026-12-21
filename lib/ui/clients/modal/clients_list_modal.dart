import 'package:raiser_amc/core/utils/json_parser.dart';

class ClientsListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ClientsListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  ClientsListModal.fromJson(Map<String, dynamic> json) {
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
  List<Users>? users;
  Pagination? pagination;

  Data({this.users, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['users'] != null) {
      users = <Users>[];
      json['users'].forEach((v) {
        users!.add(new Users.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.users != null) {
      data['users'] = this.users!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
  }
}

class Users {
  int? id;
  String? uuid;
  String? name;
  String? email;
  String? role;
  String? phone;
  var alternatePhone;
  var businessName;
  var gstNumber;
  String? street;
  var landmark;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  var mapUrl;
  var notes;
  String? documentStatus;
  String? status;
  var otpCreatedAt;
  int? otpAttempts;
  var otpBlockExpires;
  String? createdAt;
  String? updatedAt;
  int? companyId;
  Company? company;
  ClientStats? clientStats;

  Users(
      {this.id,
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
        this.otpCreatedAt,
        this.otpAttempts,
        this.otpBlockExpires,
        this.createdAt,
        this.updatedAt,
        this.companyId,
        this.company,
        this.clientStats});

  Users.fromJson(Map<String, dynamic> json) {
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
    otpCreatedAt = json['otpCreatedAt'];
    otpAttempts = JsonParser.asInt(json['otpAttempts']);
    otpBlockExpires = json['otpBlockExpires'];
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    companyId = JsonParser.asInt(json['companyId']);
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    clientStats = json['clientStats'] != null
        ? new ClientStats.fromJson(json['clientStats'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['uuid'] = this.uuid;
    data['name'] = this.name;
    data['email'] = this.email;
    data['role'] = this.role;
    data['phone'] = this.phone;
    data['alternatePhone'] = this.alternatePhone;
    data['businessName'] = this.businessName;
    data['gstNumber'] = this.gstNumber;
    data['street'] = this.street;
    data['landmark'] = this.landmark;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['country'] = this.country;
    data['mapUrl'] = this.mapUrl;
    data['notes'] = this.notes;
    data['documentStatus'] = this.documentStatus;
    data['status'] = this.status;
    data['otpCreatedAt'] = this.otpCreatedAt;
    data['otpAttempts'] = this.otpAttempts;
    data['otpBlockExpires'] = this.otpBlockExpires;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['companyId'] = this.companyId;
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    if (this.clientStats != null) {
      data['clientStats'] = this.clientStats!.toJson();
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


class ClientStats {
  int? totalEquipment;
  List<dynamic>? equipments;
  int? totalAMCs;
  int? activeAMCs;

  ClientStats({
    this.totalEquipment,
    this.equipments,
    this.totalAMCs,
    this.activeAMCs,
  });

  ClientStats.fromJson(Map<String, dynamic> json) {
    totalEquipment = JsonParser.asInt(json['totalEquipment']);
    equipments = json['equipments'] != null
        ? List<dynamic>.from(json['equipments'])
        : [];
    totalAMCs = JsonParser.asInt(json['totalAMCs']);
    activeAMCs = JsonParser.asInt(json['activeAMCs']);
  }

  Map<String, dynamic> toJson() {
    return {
      'totalEquipment': totalEquipment,
      'equipments': equipments,
      'totalAMCs': totalAMCs,
      'activeAMCs': activeAMCs,
    };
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
