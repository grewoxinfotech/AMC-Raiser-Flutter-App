import 'package:raiser_amc/core/utils/json_parser.dart';


class NotificationsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  NotificationData? data;

  NotificationsModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  NotificationsModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null
        ? NotificationData.fromJson(json['data'])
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

// Main API Response Data
class NotificationData {
  List<Notifications>? notifications;
  int? unreadCount;
  Pagination? pagination;

  NotificationData({
    this.notifications,
    this.unreadCount,
    this.pagination,
  });

  NotificationData.fromJson(Map<String, dynamic> json) {
    if (json['notifications'] != null) {
      notifications = <Notifications>[];
      json['notifications'].forEach((v) {
        notifications!.add(Notifications.fromJson(v));
      });
    }

    unreadCount = JsonParser.asInt(json['unreadCount']);
    pagination = json['pagination'] != null
        ? Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'notifications': notifications?.map((v) => v.toJson()).toList(),
      'unreadCount': unreadCount,
      'pagination': pagination?.toJson(),
    };
  }
}

// Individual Notification Model
class Notifications {
  NotificationDetails? data;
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

  Notifications({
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

  Notifications.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null
        ? NotificationDetails.fromJson(json['data'])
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

// Notification Additional Details
class NotificationDetails {
  num? dueAmount;
  int? invoiceId;
  String? invoiceNumber;
  int? complaintId;
  String? ticketNumber;

  NotificationDetails({
    this.dueAmount,
    this.invoiceId,
    this.invoiceNumber,
    this.complaintId,
    this.ticketNumber,
  });

  NotificationDetails.fromJson(Map<String, dynamic> json) {
    dueAmount = JsonParser.asNum(json['dueAmount']);
    invoiceId = JsonParser.asInt(json['invoiceId']);
    invoiceNumber = JsonParser.asString(json['invoiceNumber']);
    complaintId = JsonParser.asInt(json['complaintId']);
    ticketNumber = JsonParser.asString(json['ticketNumber']);
  }

  Map<String, dynamic> toJson() {
    return {
      'dueAmount': dueAmount,
      'invoiceId': invoiceId,
      'invoiceNumber': invoiceNumber,
      'complaintId': complaintId,
      'ticketNumber': ticketNumber,
    };
  }
}

// Pagination Model
class Pagination {
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  Pagination({
    this.total,
    this.page,
    this.limit,
    this.totalPages,
  });

  Pagination.fromJson(Map<String, dynamic> json) {
    total = JsonParser.asInt(json['total']);
    page = JsonParser.asInt(json['page']);
    limit = JsonParser.asInt(json['limit']);
    totalPages = JsonParser.asInt(json['totalPages']);
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }
}
