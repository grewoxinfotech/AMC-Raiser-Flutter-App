import 'package:raiser_amc/core/utils/json_parser.dart';

class UpdateServiceVisitsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  UpdateServiceVisitsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  UpdateServiceVisitsModal.fromJson(Map<String, dynamic> json) {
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
  List<String>? photoUrls;
  int? id;
  int? amcId;
  int? technicianId;
  String? scheduledDate;
  var completedDate;
  String? visitType;
  String? status;
  String? serviceNotes;
  String? clientSignature;
  String? createdAt;
  String? updatedAt;

  Data(
      {this.photoUrls,
        this.id,
        this.amcId,
        this.technicianId,
        this.scheduledDate,
        this.completedDate,
        this.visitType,
        this.status,
        this.serviceNotes,
        this.clientSignature,
        this.createdAt,
        this.updatedAt});

  Data.fromJson(Map<String, dynamic> json) {
    photoUrls = json['photoUrls'].cast<String>();
    id = JsonParser.asInt(json['id']);
    amcId = JsonParser.asInt(json['amcId']);
    technicianId = JsonParser.asInt(json['technicianId']);
    scheduledDate = JsonParser.asString(json['scheduledDate']);
    completedDate = json['completedDate'];
    visitType = JsonParser.asString(json['visitType']);
    status = JsonParser.asString(json['status']);
    serviceNotes = JsonParser.asString(json['serviceNotes']);
    clientSignature = JsonParser.asString(json['clientSignature']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['photoUrls'] = this.photoUrls;
    data['id'] = this.id;
    data['amcId'] = this.amcId;
    data['technicianId'] = this.technicianId;
    data['scheduledDate'] = this.scheduledDate;
    data['completedDate'] = this.completedDate;
    data['visitType'] = this.visitType;
    data['status'] = this.status;
    data['serviceNotes'] = this.serviceNotes;
    data['clientSignature'] = this.clientSignature;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
