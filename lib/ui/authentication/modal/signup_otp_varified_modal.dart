import 'package:raiser_amc/core/utils/json_parser.dart';

class SignupOtpVarifiedModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  SignupOtpVarifiedModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  SignupOtpVarifiedModal.fromJson(Map<String, dynamic> json) {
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
  bool? success;
  String? phone;
  String? signupProofToken;
  String? message;

  Data({this.success, this.phone, this.signupProofToken, this.message});

  Data.fromJson(Map<String, dynamic> json) {
    success = JsonParser.asBool(json['success']);
    phone = JsonParser.asString(json['phone']);
    signupProofToken = JsonParser.asString(json['signupProofToken']);
    message = JsonParser.asString(json['message']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['phone'] = this.phone;
    data['signupProofToken'] = this.signupProofToken;
    data['message'] = this.message;
    return data;
  }
}
