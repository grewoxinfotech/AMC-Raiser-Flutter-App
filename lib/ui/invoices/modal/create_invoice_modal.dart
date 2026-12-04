class CreateInvoiceModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreateInvoiceModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CreateInvoiceModal.fromJson(Map<String, dynamic> json) {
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
  List<Items>? items;
  List<PaymentSchedule>? paymentSchedule;
  Currency? currency;
  int? id;
  String? invoiceNumber;
  String? invoiceType;
  int? companyId;
  String? clientId;
  int? amcId;
  num? amount;
  num? paidAmount;
  num? dueAmount;
  num? subtotal;
  num? taxRate;
  num? taxAmount;
  num? discount;
  String? issueDate;
  String? dueDate;
  String? notes;
  String? terms;
  String? status;
  String? paymentMethod;
  String? paymentDate;
  String? updatedAt;
  String? createdAt;
  String? viewUrl;
  String? downloadUrl;
  String? printUrl;
  String? pdfUrl;

  Data(
      {this.items,
        this.paymentSchedule,
        this.currency,
        this.id,
        this.invoiceNumber,
        this.invoiceType,
        this.companyId,
        this.clientId,
        this.amcId,
        this.amount,
        this.paidAmount,
        this.dueAmount,
        this.subtotal,
        this.taxRate,
        this.taxAmount,
        this.discount,
        this.issueDate,
        this.dueDate,
        this.notes,
        this.terms,
        this.status,
        this.paymentMethod,
        this.paymentDate,
        this.updatedAt,
        this.createdAt,
        this.viewUrl,
        this.downloadUrl,
        this.printUrl,
        this.pdfUrl});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(new Items.fromJson(v));
      });
    }
    if (json['paymentSchedule'] != null) {
      paymentSchedule = <PaymentSchedule>[];
      json['paymentSchedule'].forEach((v) {
        paymentSchedule!.add(new PaymentSchedule.fromJson(v));
      });
    }
    currency = json['currency'] != null
        ? new Currency.fromJson(json['currency'])
        : null;
    id = json['id'];
    invoiceNumber = json['invoiceNumber'];
    invoiceType = json['invoiceType'];
    companyId = json['companyId'];
    clientId = json['clientId']?.toString();
    amcId = json['amcId'];
    amount = json['amount'];
    paidAmount = json['paidAmount'];
    dueAmount = json['dueAmount'];
    subtotal = json['subtotal'];
    taxRate = json['taxRate'];
    taxAmount = json['taxAmount'];
    discount = json['discount'];
    issueDate = json['issueDate'];
    dueDate = json['dueDate'];
    notes = json['notes'];
    terms = json['terms'];
    status = json['status'];
    paymentMethod = json['paymentMethod'];
    paymentDate = json['paymentDate'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
    viewUrl = json['viewUrl'];
    downloadUrl = json['downloadUrl'];
    printUrl = json['printUrl'];
    pdfUrl = json['pdfUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.items != null) {
      data['items'] = this.items!.map((v) => v.toJson()).toList();
    }
    if (this.paymentSchedule != null) {
      data['paymentSchedule'] =
          this.paymentSchedule!.map((v) => v.toJson()).toList();
    }
    if (this.currency != null) {
      data['currency'] = this.currency!.toJson();
    }
    data['id'] = this.id;
    data['invoiceNumber'] = this.invoiceNumber;
    data['invoiceType'] = this.invoiceType;
    data['companyId'] = this.companyId;
    data['clientId'] = this.clientId;
    data['amcId'] = this.amcId;
    data['amount'] = this.amount;
    data['paidAmount'] = this.paidAmount;
    data['dueAmount'] = this.dueAmount;
    data['subtotal'] = this.subtotal;
    data['taxRate'] = this.taxRate;
    data['taxAmount'] = this.taxAmount;
    data['discount'] = this.discount;
    data['issueDate'] = this.issueDate;
    data['dueDate'] = this.dueDate;
    data['notes'] = this.notes;
    data['terms'] = this.terms;
    data['status'] = this.status;
    data['paymentMethod'] = this.paymentMethod;
    data['paymentDate'] = this.paymentDate;
    data['updatedAt'] = this.updatedAt;
    data['createdAt'] = this.createdAt;
    data['viewUrl'] = this.viewUrl;
    data['downloadUrl'] = this.downloadUrl;
    data['printUrl'] = this.printUrl;
    data['pdfUrl'] = this.pdfUrl;
    return data;
  }
}

class Items {
  String? equipmentId;
  String? description;
  String? hsnCode;
  num? taxRate;
  num? quantity;
  num? unitPrice;

  Items(
      {this.equipmentId,
        this.description,
        this.hsnCode,
        this.taxRate,
        this.quantity,
        this.unitPrice});

  Items.fromJson(Map<String, dynamic> json) {
    equipmentId = json['equipmentId']?.toString();
    description = json['description'];
    hsnCode = json['hsnCode'];
    taxRate = json['taxRate'];
    quantity = json['quantity'];
    unitPrice = json['unitPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['equipmentId'] = this.equipmentId;
    data['description'] = this.description;
    data['hsnCode'] = this.hsnCode;
    data['taxRate'] = this.taxRate;
    data['quantity'] = this.quantity;
    data['unitPrice'] = this.unitPrice;
    return data;
  }
}

class PaymentSchedule {
  int? partNo;
  String? label;
  String? dueDate;
  num? amount;
  num? paidAmount;
  String? status;

  PaymentSchedule(
      {this.partNo,
        this.label,
        this.dueDate,
        this.amount,
        this.paidAmount,
        this.status});

  PaymentSchedule.fromJson(Map<String, dynamic> json) {
    partNo = json['partNo'];
    label = json['label'];
    dueDate = json['dueDate'];
    amount = json['amount'];
    paidAmount = json['paidAmount'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['partNo'] = this.partNo;
    data['label'] = this.label;
    data['dueDate'] = this.dueDate;
    data['amount'] = this.amount;
    data['paidAmount'] = this.paidAmount;
    data['status'] = this.status;
    return data;
  }
}

class Currency {
  String? code;
  String? name;
  String? symbolNative;

  Currency({this.code, this.name, this.symbolNative});

  Currency.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    name = json['name'];
    symbolNative = json['symbolNative'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['name'] = this.name;
    data['symbolNative'] = this.symbolNative;
    return data;
  }
}
