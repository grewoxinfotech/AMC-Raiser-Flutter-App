import 'package:raiser_amc/core/utils/json_parser.dart';

class CreateAmcModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreateAmcModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CreateAmcModal.fromJson(Map<String, dynamic> json) {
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
  String? contractNumber;
  String? clientId;
  String? equipmentId;
  int? companyId;
  String? startDate;
  String? endDate;
  String? serviceFrequency;
  int? totalAmount;
  String? hsnCode;
  int? taxRate;
  String? terms;
  String? status;
  String? amcType;
  int? numberOfServices;
  String? assignedTechnicianId;
  String? paymentStatus;
  int? paidAmount;
  String? updatedAt;
  String? createdAt;

  Data(
      {this.id,
        this.contractNumber,
        this.clientId,
        this.equipmentId,
        this.companyId,
        this.startDate,
        this.endDate,
        this.serviceFrequency,
        this.totalAmount,
        this.hsnCode,
        this.taxRate,
        this.terms,
        this.status,
        this.amcType,
        this.numberOfServices,
        this.assignedTechnicianId,
        this.paymentStatus,
        this.paidAmount,
        this.updatedAt,
        this.createdAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
    clientId = JsonParser.asString(json['clientId']);
    equipmentId = JsonParser.asString(json['equipmentId']);
    companyId = JsonParser.asInt(json['companyId']);
    startDate = JsonParser.asString(json['startDate']);
    endDate = JsonParser.asString(json['endDate']);
    serviceFrequency = JsonParser.asString(json['serviceFrequency']);
    totalAmount = JsonParser.asInt(json['totalAmount']);
    hsnCode = JsonParser.asString(json['hsnCode']);
    taxRate = JsonParser.asInt(json['taxRate']);
    terms = JsonParser.asString(json['terms']);
    status = JsonParser.asString(json['status']);
    amcType = JsonParser.asString(json['amcType']);
    numberOfServices = JsonParser.asInt(json['numberOfServices']);
    assignedTechnicianId = JsonParser.asString(json['assignedTechnicianId']);
    paymentStatus = JsonParser.asString(json['paymentStatus']);
    paidAmount = JsonParser.asInt(json['paidAmount']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    createdAt = JsonParser.asString(json['createdAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contractNumber'] = this.contractNumber;
    data['clientId'] = this.clientId;
    data['equipmentId'] = this.equipmentId;
    data['companyId'] = this.companyId;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['serviceFrequency'] = this.serviceFrequency;
    data['totalAmount'] = this.totalAmount;
    data['hsnCode'] = this.hsnCode;
    data['taxRate'] = this.taxRate;
    data['terms'] = this.terms;
    data['status'] = this.status;
    data['amcType'] = this.amcType;
    data['numberOfServices'] = this.numberOfServices;
    data['assignedTechnicianId'] = this.assignedTechnicianId;
    data['paymentStatus'] = this.paymentStatus;
    data['paidAmount'] = this.paidAmount;
    data['updatedAt'] = this.updatedAt;
    data['createdAt'] = this.createdAt;
    return data;
  }
}
