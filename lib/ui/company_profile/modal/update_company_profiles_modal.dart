import 'package:raiser_amc/core/utils/json_parser.dart';

class UpdateCompanyProfilesModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  UpdateCompanyProfilesModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  UpdateCompanyProfilesModal.fromJson(Map<String, dynamic> json) {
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
  Company? company;
  User? user;

  Data({this.company, this.user});

  Data.fromJson(Map<String, dynamic> json) {
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    return data;
  }
}

class Company {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? street;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  String? currency;
  String? currencySymbol;
  String? gstin;
  String? website;
  var logoUrl;
  String? status;
  String? createdAt;
  String? updatedAt;

  Company(
      {this.id,
        this.name,
        this.email,
        this.phone,
        this.street,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.currency,
        this.currencySymbol,
        this.gstin,
        this.website,
        this.logoUrl,
        this.status,
        this.createdAt,
        this.updatedAt});

  Company.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    phone = JsonParser.asString(json['phone']);
    street = JsonParser.asString(json['street']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    currency = JsonParser.asString(json['currency']);
    currencySymbol = JsonParser.asString(json['currencySymbol']);
    gstin = JsonParser.asString(json['gstin']);
    website = JsonParser.asString(json['website']);
    logoUrl = json['logoUrl'];
    status = JsonParser.asString(json['status']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['street'] = this.street;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['country'] = this.country;
    data['currency'] = this.currency;
    data['currencySymbol'] = this.currencySymbol;
    data['gstin'] = this.gstin;
    data['website'] = this.website;
    data['logoUrl'] = this.logoUrl;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}

class User {
  String? id;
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
  bool? otpLoginEnabled;
  String? createdAt;
  String? updatedAt;
  int? companyId;

  User(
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
        this.otpLoginEnabled,
        this.createdAt,
        this.updatedAt,
        this.companyId});

  User.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asString(json['id']);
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
    otpLoginEnabled = JsonParser.asBool(json['otpLoginEnabled']);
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
    data['otpLoginEnabled'] = this.otpLoginEnabled;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['companyId'] = this.companyId;
    return data;
  }
}
