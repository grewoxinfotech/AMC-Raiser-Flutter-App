import 'package:raiser_amc/core/utils/json_parser.dart';

class PlansListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  List<Data>? data;

  PlansListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  PlansListModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    data['module'] = this.module;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  List<String>? features;
  Limits? limits;
  int? id;
  String? name;
  String? displayName;
  String? description;
  String? price;
  String? billingCycle;
  bool? isActive;
  bool? isDefault;
  bool? isTrialPlan;
  bool? isPopular;
  int? trialDays;
  String? createdAt;
  String? updatedAt;

  Data(
      {this.features,
        this.limits,
        this.id,
        this.name,
        this.displayName,
        this.description,
        this.price,
        this.billingCycle,
        this.isActive,
        this.isDefault,
        this.isTrialPlan,
        this.isPopular,
        this.trialDays,
        this.createdAt,
        this.updatedAt});

  Data.fromJson(Map<String, dynamic> json) {
    features = json['features'].cast<String>();
    limits =
    json['limits'] != null ? new Limits.fromJson(json['limits']) : null;
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    displayName = JsonParser.asString(json['displayName']);
    description = JsonParser.asString(json['description']);
    price = JsonParser.asString(json['price']);
    billingCycle = JsonParser.asString(json['billingCycle']);
    isActive = JsonParser.asBool(json['isActive']);
    isDefault = JsonParser.asBool(json['isDefault']);
    isTrialPlan = JsonParser.asBool(json['isTrialPlan']);
    isPopular = JsonParser.asBool(json['isPopular']);
    trialDays = JsonParser.asInt(json['trialDays']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['features'] = this.features;
    if (this.limits != null) {
      data['limits'] = this.limits!.toJson();
    }
    data['id'] = this.id;
    data['name'] = this.name;
    data['displayName'] = this.displayName;
    data['description'] = this.description;
    data['price'] = this.price;
    data['billingCycle'] = this.billingCycle;
    data['isActive'] = this.isActive;
    data['isDefault'] = this.isDefault;
    data['isTrialPlan'] = this.isTrialPlan;
    data['isPopular'] = this.isPopular;
    data['trialDays'] = this.trialDays;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}

class Limits {
  int? maxAMCs;
  int? maxUsers;
  int? maxEquipment;

  Limits({this.maxAMCs, this.maxUsers, this.maxEquipment});

  Limits.fromJson(Map<String, dynamic> json) {
    maxAMCs = JsonParser.asInt(json['maxAMCs']);
    maxUsers = JsonParser.asInt(json['maxUsers']);
    maxEquipment = JsonParser.asInt(json['maxEquipment']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['maxAMCs'] = this.maxAMCs;
    data['maxUsers'] = this.maxUsers;
    data['maxEquipment'] = this.maxEquipment;
    return data;
  }
}
