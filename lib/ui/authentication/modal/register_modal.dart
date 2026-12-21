import 'package:raiser_amc/core/utils/json_parser.dart';

class RegisterModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  RegisterModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  RegisterModal.fromJson(Map<String, dynamic> json) {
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
  User? user;
  Company? company;
  String? accessToken;

  Data({this.user, this.company, this.accessToken});

  Data.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    accessToken = JsonParser.asString(json['accessToken']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    data['accessToken'] = this.accessToken;
    return data;
  }
}

class User {
  String? id;
  String? name;
  String? email;
  String? role;
  int? companyId;
  String? phone;

  User({this.id, this.name, this.email, this.role, this.companyId, this.phone});

  User.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asString(json['id']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    role = JsonParser.asString(json['role']);
    companyId = JsonParser.asInt(json['companyId']);
    phone = JsonParser.asString(json['phone']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['role'] = this.role;
    data['companyId'] = this.companyId;
    data['phone'] = this.phone;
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
