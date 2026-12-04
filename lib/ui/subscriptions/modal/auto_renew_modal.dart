class AutoRenewModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  AutoRenewModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  AutoRenewModal.fromJson(Map<String, dynamic> json) {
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
  int? companyId;
  int? planId;
  String? status;
  String? startDate;
  String? endDate;
  var renewalDate;
  String? billingCycle;
  String? amount;
  String? paymentStatus;
  var lastPaymentDate;
  var nextPaymentDate;
  bool? autoRenew;
  var trialEndsAt;
  var cancelledAt;
  var cancellationReason;
  String? createdAt;
  String? updatedAt;

  Data(
      {this.id,
        this.companyId,
        this.planId,
        this.status,
        this.startDate,
        this.endDate,
        this.renewalDate,
        this.billingCycle,
        this.amount,
        this.paymentStatus,
        this.lastPaymentDate,
        this.nextPaymentDate,
        this.autoRenew,
        this.trialEndsAt,
        this.cancelledAt,
        this.cancellationReason,
        this.createdAt,
        this.updatedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    companyId = json['companyId'];
    planId = json['planId'];
    status = json['status'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    renewalDate = json['renewalDate'];
    billingCycle = json['billingCycle'];
    amount = json['amount'];
    paymentStatus = json['paymentStatus'];
    lastPaymentDate = json['lastPaymentDate'];
    nextPaymentDate = json['nextPaymentDate'];
    autoRenew = json['autoRenew'];
    trialEndsAt = json['trialEndsAt'];
    cancelledAt = json['cancelledAt'];
    cancellationReason = json['cancellationReason'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['companyId'] = this.companyId;
    data['planId'] = this.planId;
    data['status'] = this.status;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['renewalDate'] = this.renewalDate;
    data['billingCycle'] = this.billingCycle;
    data['amount'] = this.amount;
    data['paymentStatus'] = this.paymentStatus;
    data['lastPaymentDate'] = this.lastPaymentDate;
    data['nextPaymentDate'] = this.nextPaymentDate;
    data['autoRenew'] = this.autoRenew;
    data['trialEndsAt'] = this.trialEndsAt;
    data['cancelledAt'] = this.cancelledAt;
    data['cancellationReason'] = this.cancellationReason;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
