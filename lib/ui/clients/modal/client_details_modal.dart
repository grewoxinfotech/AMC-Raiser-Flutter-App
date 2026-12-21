import 'package:raiser_amc/core/utils/json_parser.dart';

class ClientDetailsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ClientDetailsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  ClientDetailsModal.fromJson(Map<String, dynamic> json) {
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
  String? uuid;
  String? name;
  String? email;
  String? role;
  String? phone;
  String? alternatePhone;
  String? businessName;
  String? gstNumber;
  String? street;
  String? landmark;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  var mapUrl;
  String? notes;
  String? documentStatus;
  String? status;
  var otpCreatedAt;
  int? otpAttempts;
  var otpBlockExpires;
  String? createdAt;
  String? updatedAt;
  int? companyId;

  Data(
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
        this.companyId});

  Data.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    uuid = JsonParser.asString(json['uuid']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    role = JsonParser.asString(json['role']);
    phone = JsonParser.asString(json['phone']);
    alternatePhone = JsonParser.asString(json['alternatePhone']);
    businessName = JsonParser.asString(json['businessName']);
    gstNumber = JsonParser.asString(json['gstNumber']);
    street = JsonParser.asString(json['street']);
    landmark = JsonParser.asString(json['landmark']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    mapUrl = json['mapUrl'];
    notes = JsonParser.asString(json['notes']);
    documentStatus = JsonParser.asString(json['documentStatus']);
    status = JsonParser.asString(json['status']);
    otpCreatedAt = json['otpCreatedAt'];
    otpAttempts = JsonParser.asInt(json['otpAttempts']);
    otpBlockExpires = json['otpBlockExpires'];
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    companyId = JsonParser.asInt(json['companyId']);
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
    return data;
  }
}
