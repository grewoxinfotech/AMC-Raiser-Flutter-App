import 'package:raiser_amc/core/utils/json_parser.dart';

class TechniciansDetailsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  TechniciansDetailsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  TechniciansDetailsModal.fromJson(Map<String, dynamic> json) {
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
  String? uuid;
  bool? otpLoginEnabled;
  int? id;
  String? name;
  String? email;
  String? role;
  String? phone;
  String? alternatePhone;
  var businessName;
  var gstNumber;
  int? companyId;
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
  String? updatedAt;
  String? createdAt;

  Data(
      {this.uuid,
        this.otpLoginEnabled,
        this.id,
        this.name,
        this.email,
        this.role,
        this.phone,
        this.alternatePhone,
        this.businessName,
        this.gstNumber,
        this.companyId,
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
        this.updatedAt,
        this.createdAt});

  Data.fromJson(Map<String, dynamic> json) {
    uuid = JsonParser.asString(json['uuid']);
    otpLoginEnabled = JsonParser.asBool(json['otpLoginEnabled']);
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    role = JsonParser.asString(json['role']);
    phone = JsonParser.asString(json['phone']);
    alternatePhone = JsonParser.asString(json['alternatePhone']);
    businessName = json['businessName'];
    gstNumber = json['gstNumber'];
    companyId = JsonParser.asInt(json['companyId']);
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
    updatedAt = JsonParser.asString(json['updatedAt']);
    createdAt = JsonParser.asString(json['createdAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['uuid'] = this.uuid;
    data['otpLoginEnabled'] = this.otpLoginEnabled;
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['role'] = this.role;
    data['phone'] = this.phone;
    data['alternatePhone'] = this.alternatePhone;
    data['businessName'] = this.businessName;
    data['gstNumber'] = this.gstNumber;
    data['companyId'] = this.companyId;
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
    data['updatedAt'] = this.updatedAt;
    data['createdAt'] = this.createdAt;
    return data;
  }
}
