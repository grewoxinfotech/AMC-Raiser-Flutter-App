import 'package:raiser_amc/core/utils/json_parser.dart';

class ForgetPasswordModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ForgetPasswordModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  ForgetPasswordModal.fromJson(Map<String, dynamic> json) {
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
  String? otpToken;
  bool? smsDispatched;
  String? message;

  Data({this.otpToken, this.smsDispatched, this.message});

  Data.fromJson(Map<String, dynamic> json) {
    otpToken = JsonParser.asString(json['otpToken']);
    smsDispatched = JsonParser.asBool(json['smsDispatched']);
    message = JsonParser.asString(json['message']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['otpToken'] = this.otpToken;
    data['smsDispatched'] = this.smsDispatched;
    data['message'] = this.message;
    return data;
  }
}
