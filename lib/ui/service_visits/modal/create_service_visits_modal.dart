
class CreateServiceVisitsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreateServiceVisitsModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  CreateServiceVisitsModal.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    module = json['module'];
    message = json['message'];
    data = json['data'] != null
        ? Data.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['status'] = status;
    data['statusCode'] = statusCode;
    data['module'] = module;
    data['message'] = message;

    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }

    return data;
  }
}

class Data {
  List<String>? photoUrls;
  int? id;
  String? amcId;
  String? technicianId;
  String? scheduledDate;
  String? serviceNotes;
  String? visitType;
  String? status;
  String? updatedAt;
  String? createdAt;

  Data({
    this.photoUrls,
    this.id,
    this.amcId,
    this.technicianId,
    this.scheduledDate,
    this.serviceNotes,
    this.visitType,
    this.status,
    this.updatedAt,
    this.createdAt,
  });

  Data.fromJson(Map<String, dynamic> json) {
    photoUrls = (json['photoUrls'] as List?)
        ?.whereType<String>()
        .toList() ??
        [];

    id = json['id'];
    amcId = json['amcId'];
    technicianId = json['technicianId'];
    scheduledDate = json['scheduledDate'];
    serviceNotes = json['serviceNotes'];
    visitType = json['visitType'];
    status = json['status'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['photoUrls'] = photoUrls ?? [];
    data['id'] = id;
    data['amcId'] = amcId;
    data['technicianId'] = technicianId;
    data['scheduledDate'] = scheduledDate;
    data['serviceNotes'] = serviceNotes;
    data['visitType'] = visitType;
    data['status'] = status;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;

    return data;
  }
}
