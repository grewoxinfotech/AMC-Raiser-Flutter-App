import 'package:raiser_amc/core/utils/json_parser.dart';

class PaymentVerifyModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  PaymentVerifyModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  PaymentVerifyModal.fromJson(Map<String, dynamic> json) {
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
  int? companyId;
  int? planId;
  String? billingCycle;
  String? startDate;
  bool? autoRenew;
  String? status;
  String? paymentStatus;
  String? lastPaymentDate;
  String? endDate;
  String? renewalDate;
  num? amount;
  var nextPaymentDate;
  String? updatedAt;
  String? createdAt;

  Data(
      {this.id,
        this.companyId,
        this.planId,
        this.billingCycle,
        this.startDate,
        this.autoRenew,
        this.status,
        this.paymentStatus,
        this.lastPaymentDate,
        this.endDate,
        this.renewalDate,
        this.amount,
        this.nextPaymentDate,
        this.updatedAt,
        this.createdAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    companyId = JsonParser.asInt(json['companyId']);
    planId = JsonParser.asInt(json['planId']);
    billingCycle = JsonParser.asString(json['billingCycle']);
    startDate = JsonParser.asString(json['startDate']);
    autoRenew = JsonParser.asBool(json['autoRenew']);
    status = JsonParser.asString(json['status']);
    paymentStatus = JsonParser.asString(json['paymentStatus']);
    lastPaymentDate = JsonParser.asString(json['lastPaymentDate']);
    endDate = JsonParser.asString(json['endDate']);
    renewalDate = JsonParser.asString(json['renewalDate']);
    amount = json['amount'] as num?;
    nextPaymentDate = json['nextPaymentDate'];
    updatedAt = JsonParser.asString(json['updatedAt']);
    createdAt = JsonParser.asString(json['createdAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['companyId'] = this.companyId;
    data['planId'] = this.planId;
    data['billingCycle'] = this.billingCycle;
    data['startDate'] = this.startDate;
    data['autoRenew'] = this.autoRenew;
    data['status'] = this.status;
    data['paymentStatus'] = this.paymentStatus;
    data['lastPaymentDate'] = this.lastPaymentDate;
    data['endDate'] = this.endDate;
    data['renewalDate'] = this.renewalDate;
    data['amount'] = this.amount;
    data['nextPaymentDate'] = this.nextPaymentDate;
    data['updatedAt'] = this.updatedAt;
    data['createdAt'] = this.createdAt;
    return data;
  }
}
