import 'package:raiser_amc/core/utils/json_parser.dart';

class ReadAllNotificationModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;

  ReadAllNotificationModal(
      {this.status, this.statusCode, this.module, this.message});

  ReadAllNotificationModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    data['module'] = this.module;
    data['message'] = this.message;
    return data;
  }
}
