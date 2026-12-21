import 'package:raiser_amc/core/utils/json_parser.dart';

class VerifyResetOtpModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  VerifyResetOtpModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  VerifyResetOtpModal.fromJson(Map<String, dynamic> json) {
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
  String? verifiedResetToken;

  Data({this.verifiedResetToken});

  Data.fromJson(Map<String, dynamic> json) {
    verifiedResetToken = JsonParser.asString(json['verifiedResetToken']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['verifiedResetToken'] = this.verifiedResetToken;
    return data;
  }
}
