class CreateAmcModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreateAmcModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CreateAmcModal.fromJson(Map<String, dynamic> json) {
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
    id = json['id'];
    contractNumber = json['contractNumber'];
    clientId = json['clientId'];
    equipmentId = json['equipmentId'];
    companyId = json['companyId'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    serviceFrequency = json['serviceFrequency'];
    totalAmount = json['totalAmount'];
    hsnCode = json['hsnCode'];
    taxRate = json['taxRate'];
    terms = json['terms'];
    status = json['status'];
    amcType = json['amcType'];
    numberOfServices = json['numberOfServices'];
    assignedTechnicianId = json['assignedTechnicianId'];
    paymentStatus = json['paymentStatus'];
    paidAmount = json['paidAmount'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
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
