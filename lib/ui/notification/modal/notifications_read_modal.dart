import 'package:raiser_amc/core/utils/json_parser.dart';


class NotificationsReadModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  NotificationReadData? data;

  NotificationsReadModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  NotificationsReadModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);

    data = json['data'] != null
        ? NotificationReadData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statusCode': statusCode,
      'module': module,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

// Main Notification Response Data
class NotificationReadData {
  NotificationReadDetails? data;
  int? id;
  String? uuid;
  int? userId;
  int? companyId;
  String? title;
  String? message;
  String? type;
  String? link;
  bool? isRead;
  String? readAt;
  String? createdAt;
  String? updatedAt;

  NotificationReadData({
    this.data,
    this.id,
    this.uuid,
    this.userId,
    this.companyId,
    this.title,
    this.message,
    this.type,
    this.link,
    this.isRead,
    this.readAt,
    this.createdAt,
    this.updatedAt,
  });

  NotificationReadData.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null
        ? NotificationReadDetails.fromJson(json['data'])
        : null;

    id = JsonParser.asInt(json['id']);
    uuid = JsonParser.asString(json['uuid']);
    userId = JsonParser.asInt(json['userId']);
    companyId = JsonParser.asInt(json['companyId']);
    title = JsonParser.asString(json['title']);
    message = JsonParser.asString(json['message']);
    type = JsonParser.asString(json['type']);
    link = JsonParser.asString(json['link']);
    isRead = JsonParser.asBool(json['isRead']);
    readAt = JsonParser.asString(json['readAt']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data?.toJson(),
      'id': id,
      'uuid': uuid,
      'userId': userId,
      'companyId': companyId,
      'title': title,
      'message': message,
      'type': type,
      'link': link,
      'isRead': isRead,
      'readAt': readAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

// Additional Notification Details
class NotificationReadDetails {
  num? dueAmount;
  int? invoiceId;
  String? invoiceNumber;

  NotificationReadDetails({
    this.dueAmount,
    this.invoiceId,
    this.invoiceNumber,
  });

  NotificationReadDetails.fromJson(Map<String, dynamic> json) {
    dueAmount = JsonParser.asNum(json['dueAmount']);
    invoiceId = JsonParser.asInt(json['invoiceId']);
    invoiceNumber = JsonParser.asString(json['invoiceNumber']);
  }

  Map<String, dynamic> toJson() {
    return {
      'dueAmount': dueAmount,
      'invoiceId': invoiceId,
      'invoiceNumber': invoiceNumber,
    };
  }
}
