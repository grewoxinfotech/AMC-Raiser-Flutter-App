import 'package:raiser_amc/core/utils/json_parser.dart';

class SettingModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  SettingModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  SettingModal.fromJson(Map<String, dynamic> json) {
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
  List<Settings>? settings;

  Data({this.settings});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['settings'] != null) {
      settings = <Settings>[];
      json['settings'].forEach((v) {
        settings!.add(new Settings.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.settings != null) {
      data['settings'] = this.settings!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Settings {
  int? id;
  int? companyId;
  String? group;
  String? key;
  dynamic value;
  String? type;
  String? createdAt;
  String? updatedAt;

  Settings(
      {this.id,
        this.companyId,
        this.group,
        this.key,
        this.value,
        this.type,
        this.createdAt,
        this.updatedAt});

  Settings.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    companyId = JsonParser.asInt(json['companyId']);
    group = JsonParser.asString(json['group']);
    key = JsonParser.asString(json['key']);
    value = json['value'];
    type = JsonParser.asString(json['type']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['companyId'] = this.companyId;
    data['group'] = this.group;
    data['key'] = this.key;
    data['value'] = this.value;
    data['type'] = this.type;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
