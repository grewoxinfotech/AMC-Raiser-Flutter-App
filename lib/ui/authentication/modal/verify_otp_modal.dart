import 'package:raiser_amc/core/utils/json_parser.dart';

class VerifyOtpModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  VerifyOtpModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  VerifyOtpModal.fromJson(Map<String, dynamic> json) {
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
  String? accessToken;

  Data({this.user, this.accessToken});

  Data.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    accessToken = JsonParser.asString(json['accessToken']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.user != null) {
      data['user'] = this.user!.toJson();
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

  User({this.id, this.name, this.email, this.role, this.companyId});

  User.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asString(json['id']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    role = JsonParser.asString(json['role']);
    companyId = JsonParser.asInt(json['companyId']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['role'] = this.role;
    data['companyId'] = this.companyId;
    return data;
  }
}

