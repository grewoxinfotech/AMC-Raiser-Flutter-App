class CreateQuotationModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreateQuotationModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CreateQuotationModal.fromJson(Map<String, dynamic> json) {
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
  Currency? currency;
  int? id;
  String? quotationNumber;
  String? quotationType;
  int? companyId;
  String? clientId;
  String? customerName;
  String? customerPhone;
  String? customerEmail;
  String? customerAddress;
  String? customerState;
  String? customerGstNumber;
  int? amcId;
  num? amount;
  num? subtotal;
  num? taxRate;
  num? taxAmount;
  num? discount;
  String? issueDate;
  String? validUntil;
  String? status;
  String? notes;
  String? terms;
  String? updatedAt;
  String? createdAt;
  String? viewUrl;
  String? downloadUrl;
  String? printUrl;
  String? pdfUrl;

  Data(
      {this.items,
        this.currency,
        this.id,
        this.quotationNumber,
        this.quotationType,
        this.companyId,
        this.clientId,
        this.customerName,
        this.customerPhone,
        this.customerEmail,
        this.customerAddress,
        this.customerState,
        this.customerGstNumber,
        this.amcId,
        this.amount,
        this.subtotal,
        this.taxRate,
        this.taxAmount,
        this.discount,
        this.issueDate,
        this.validUntil,
        this.status,
        this.notes,
        this.terms,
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
    currency = json['currency'] != null
        ? new Currency.fromJson(json['currency'])
        : null;
    id = json['id'];
    quotationNumber = json['quotationNumber'];
    quotationType = json['quotationType'];
    companyId = json['companyId'];
    clientId = json['clientId']?.toString();
    customerName = json['customerName'];
    customerPhone = json['customerPhone'];
    customerEmail = json['customerEmail'];
    customerAddress = json['customerAddress'];
    customerState = json['customerState'];
    customerGstNumber = json['customerGstNumber'];
    amcId = int.tryParse(json['amcId']?.toString() ?? '');
    amount = num.tryParse(json['amount']?.toString() ?? '');
    subtotal = num.tryParse(json['subtotal']?.toString() ?? '');
    taxRate = num.tryParse(json['taxRate']?.toString() ?? '');
    taxAmount = num.tryParse(json['taxAmount']?.toString() ?? '');
    discount = num.tryParse(json['discount']?.toString() ?? '');
    issueDate = json['issueDate'];
    validUntil = json['validUntil'];
    status = json['status'];
    notes = json['notes'];
    terms = json['terms'];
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
    if (this.currency != null) {
      data['currency'] = this.currency!.toJson();
    }
    data['id'] = this.id;
    data['quotationNumber'] = this.quotationNumber;
    data['quotationType'] = this.quotationType;
    data['companyId'] = this.companyId;
    data['clientId'] = this.clientId;
    data['customerName'] = this.customerName;
    data['customerPhone'] = this.customerPhone;
    data['customerEmail'] = this.customerEmail;
    data['customerAddress'] = this.customerAddress;
    data['customerState'] = this.customerState;
    data['customerGstNumber'] = this.customerGstNumber;
    data['amcId'] = this.amcId;
    data['amount'] = this.amount;
    data['subtotal'] = this.subtotal;
    data['taxRate'] = this.taxRate;
    data['taxAmount'] = this.taxAmount;
    data['discount'] = this.discount;
    data['issueDate'] = this.issueDate;
    data['validUntil'] = this.validUntil;
    data['status'] = this.status;
    data['notes'] = this.notes;
    data['terms'] = this.terms;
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
    hsnCode = json['hsnCode']?.toString();
    taxRate = num.tryParse(json['taxRate']?.toString() ?? '');
    quantity = num.tryParse(json['quantity']?.toString() ?? '');
    unitPrice = num.tryParse(json['unitPrice']?.toString() ?? '');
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
