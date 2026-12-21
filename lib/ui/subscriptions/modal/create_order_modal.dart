import 'package:raiser_amc/core/utils/json_parser.dart';

class CreateOrderModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreateOrderModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CreateOrderModal.fromJson(Map<String, dynamic> json) {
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
  String? orderId;
  int? amount;
  num? amountInRupees;
  String? currency;
  String? keyId;
  Plan? plan;
  Company? company;

  Data(
      {this.orderId,
        this.amount,
        this.amountInRupees,
        this.currency,
        this.keyId,
        this.plan,
        this.company});

  Data.fromJson(Map<String, dynamic> json) {
    orderId = JsonParser.asString(json['orderId']);
    amount = (json['amount'] as num?)?.toInt();
    amountInRupees = json['amountInRupees'] as num?;
    currency = JsonParser.asString(json['currency']);
    keyId = JsonParser.asString(json['keyId']);
    plan = json['plan'] != null ? new Plan.fromJson(json['plan']) : null;
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['orderId'] = this.orderId;
    data['amount'] = this.amount;
    data['amountInRupees'] = this.amountInRupees;
    data['currency'] = this.currency;
    data['keyId'] = this.keyId;
    if (this.plan != null) {
      data['plan'] = this.plan!.toJson();
    }
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    return data;
  }
}

class Plan {
  int? id;
  String? displayName;
  String? billingCycle;

  Plan({this.id, this.displayName, this.billingCycle});

  Plan.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    displayName = JsonParser.asString(json['displayName']);
    billingCycle = JsonParser.asString(json['billingCycle']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['displayName'] = this.displayName;
    data['billingCycle'] = this.billingCycle;
    return data;
  }
}

class Company {
  int? id;
  String? name;
  String? email;
  String? phone;

  Company({this.id, this.name, this.email, this.phone});

  Company.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    phone = JsonParser.asString(json['phone']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['phone'] = this.phone;
    return data;
  }
}
