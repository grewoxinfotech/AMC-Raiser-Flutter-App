class CreateComplaintsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreateComplaintsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CreateComplaintsModal.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    module = json['module'];
    message = json['message'];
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
  String? resolutionNotes;
  int? id;
  String? ticketNumber;
  int? amcId;
  int? clientId;
  String? issueDescription;
  String? priority;
  String? status;
  String? updatedAt;
  String? createdAt;

  Data(
      {this.resolutionNotes,
        this.id,
        this.ticketNumber,
        this.amcId,
        this.clientId,
        this.issueDescription,
        this.priority,
        this.status,
        this.updatedAt,
        this.createdAt});

  Data.fromJson(Map<String, dynamic> json) {
    resolutionNotes = json['resolutionNotes'];
    id = json['id'];
    ticketNumber = json['ticketNumber'];
    amcId = json['amcId'];
    clientId = json['clientId'];
    issueDescription = json['issueDescription'];
    priority = json['priority'];
    status = json['status'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['resolutionNotes'] = this.resolutionNotes;
    data['id'] = this.id;
    data['ticketNumber'] = this.ticketNumber;
    data['amcId'] = this.amcId;
    data['clientId'] = this.clientId;
    data['issueDescription'] = this.issueDescription;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['updatedAt'] = this.updatedAt;
    data['createdAt'] = this.createdAt;
    return data;
  }
}
