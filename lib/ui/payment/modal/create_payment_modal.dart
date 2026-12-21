import 'package:raiser_amc/core/utils/json_parser.dart';

class CreatePaymentModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CreatePaymentModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CreatePaymentModal.fromJson(Map<String, dynamic> json) {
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
  int? id;
  String? receiptNumber;
  int? companyId;
  int? clientId;
  int? invoiceId;
  String? amount;
  String? paymentDate;
  String? paymentMethod;
  String? transactionReference;
  String? notes;
  String? status;
  String? createdAt;
  String? updatedAt;
  Client? client;
  Invoice? invoice;
  Company? company;
  String? viewUrl;
  String? downloadUrl;
  String? printUrl;
  String? pdfUrl;

  Data(
      {this.id,
        this.receiptNumber,
        this.companyId,
        this.clientId,
        this.invoiceId,
        this.amount,
        this.paymentDate,
        this.paymentMethod,
        this.transactionReference,
        this.notes,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.client,
        this.invoice,
        this.company,
        this.viewUrl,
        this.downloadUrl,
        this.printUrl,
        this.pdfUrl});

  Data.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    receiptNumber = JsonParser.asString(json['receiptNumber']);
    companyId = JsonParser.asInt(json['companyId']);
    clientId = JsonParser.asInt(json['clientId']);
    invoiceId = JsonParser.asInt(json['invoiceId']);
    amount = JsonParser.asString(json['amount']);
    paymentDate = JsonParser.asString(json['paymentDate']);
    paymentMethod = JsonParser.asString(json['paymentMethod']);
    transactionReference = json['transactionReference']?.toString();
    notes = JsonParser.asString(json['notes']);
    status = JsonParser.asString(json['status']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    client =
    json['client'] != null ? new Client.fromJson(json['client']) : null;
    invoice =
    json['invoice'] != null ? new Invoice.fromJson(json['invoice']) : null;
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    viewUrl = JsonParser.asString(json['viewUrl']);
    downloadUrl = JsonParser.asString(json['downloadUrl']);
    printUrl = JsonParser.asString(json['printUrl']);
    pdfUrl = JsonParser.asString(json['pdfUrl']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['receiptNumber'] = this.receiptNumber;
    data['companyId'] = this.companyId;
    data['clientId'] = this.clientId;
    data['invoiceId'] = this.invoiceId;
    data['amount'] = this.amount;
    data['paymentDate'] = this.paymentDate;
    data['paymentMethod'] = this.paymentMethod;
    data['transactionReference'] = this.transactionReference;
    data['notes'] = this.notes;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    if (this.client != null) {
      data['client'] = this.client!.toJson();
    }
    if (this.invoice != null) {
      data['invoice'] = this.invoice!.toJson();
    }
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    data['viewUrl'] = this.viewUrl;
    data['downloadUrl'] = this.downloadUrl;
    data['printUrl'] = this.printUrl;
    data['pdfUrl'] = this.pdfUrl;
    return data;
  }
}

class Client {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? street;
  String? city;
  String? state;
  String? postalCode;

  Client(
      {this.id,
        this.name,
        this.phone,
        this.email,
        this.street,
        this.city,
        this.state,
        this.postalCode});

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    phone = JsonParser.asString(json['phone']);
    email = JsonParser.asString(json['email']);
    street = JsonParser.asString(json['street']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['street'] = this.street;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    return data;
  }
}

class Invoice {
  List<Items>? items;
  Currency? currency;
  int? id;
  String? invoiceNumber;
  String? amount;
  String? paidAmount;
  String? dueAmount;
  String? subtotal;
  String? taxRate;
  String? taxAmount;
  String? discount;
  String? status;
  String? issueDate;
  String? dueDate;
  Amc? amc;

  Invoice(
      {this.items,
        this.currency,
        this.id,
        this.invoiceNumber,
        this.amount,
        this.paidAmount,
        this.dueAmount,
        this.subtotal,
        this.taxRate,
        this.taxAmount,
        this.discount,
        this.status,
        this.issueDate,
        this.dueDate,
        this.amc});

  Invoice.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(new Items.fromJson(v));
      });
    }
    currency = json['currency'] != null
        ? new Currency.fromJson(json['currency'])
        : null;
    id = JsonParser.asInt(json['id']);
    invoiceNumber = JsonParser.asString(json['invoiceNumber']);
    amount = JsonParser.asString(json['amount']);
    paidAmount = JsonParser.asString(json['paidAmount']);
    dueAmount = JsonParser.asString(json['dueAmount']);
    subtotal = JsonParser.asString(json['subtotal']);
    taxRate = JsonParser.asString(json['taxRate']);
    taxAmount = JsonParser.asString(json['taxAmount']);
    discount = JsonParser.asString(json['discount']);
    status = JsonParser.asString(json['status']);
    issueDate = JsonParser.asString(json['issueDate']);
    dueDate = JsonParser.asString(json['dueDate']);
    amc = json['amc'] != null ? new Amc.fromJson(json['amc']) : null;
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
    data['invoiceNumber'] = this.invoiceNumber;
    data['amount'] = this.amount;
    data['paidAmount'] = this.paidAmount;
    data['dueAmount'] = this.dueAmount;
    data['subtotal'] = this.subtotal;
    data['taxRate'] = this.taxRate;
    data['taxAmount'] = this.taxAmount;
    data['discount'] = this.discount;
    data['status'] = this.status;
    data['issueDate'] = this.issueDate;
    data['dueDate'] = this.dueDate;
    if (this.amc != null) {
      data['amc'] = this.amc!.toJson();
    }
    return data;
  }
}

class Items {
  String? hsnCode;
  num? taxRate;
  num? quantity;
  num? unitPrice;
  String? description;
  String? equipmentId;

  Items(
      {this.hsnCode,
        this.taxRate,
        this.quantity,
        this.unitPrice,
        this.description,
        this.equipmentId});

  Items.fromJson(Map<String, dynamic> json) {
    hsnCode = json['hsnCode']?.toString();
    taxRate = JsonParser.asNum(json['taxRate']);
    quantity = JsonParser.asNum(json['quantity']);
    unitPrice = JsonParser.asNum(json['unitPrice']);
    description = JsonParser.asString(json['description']);
    equipmentId = json['equipmentId']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['hsnCode'] = this.hsnCode;
    data['taxRate'] = this.taxRate;
    data['quantity'] = this.quantity;
    data['unitPrice'] = this.unitPrice;
    data['description'] = this.description;
    data['equipmentId'] = this.equipmentId;
    return data;
  }
}

class Currency {
  String? code;
  String? name;
  String? symbolNative;

  Currency({this.code, this.name, this.symbolNative});

  Currency.fromJson(Map<String, dynamic> json) {
    code = JsonParser.asString(json['code']);
    name = JsonParser.asString(json['name']);
    symbolNative = JsonParser.asString(json['symbolNative']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['name'] = this.name;
    data['symbolNative'] = this.symbolNative;
    return data;
  }
}

class Amc {
  int? id;
  String? contractNumber;
  String? amcType;

  Amc({this.id, this.contractNumber, this.amcType});

  Amc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
    amcType = JsonParser.asString(json['amcType']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contractNumber'] = this.contractNumber;
    data['amcType'] = this.amcType;
    return data;
  }
}

class Company {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? street;
  String? city;
  String? state;
  String? postalCode;
  String? gstin;
  String? logoUrl;

  Company(
      {this.id,
        this.name,
        this.phone,
        this.email,
        this.street,
        this.city,
        this.state,
        this.postalCode,
        this.gstin,
        this.logoUrl});

  Company.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    phone = JsonParser.asString(json['phone']);
    email = JsonParser.asString(json['email']);
    street = JsonParser.asString(json['street']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    gstin = JsonParser.asString(json['gstin']);
    logoUrl = JsonParser.asString(json['logoUrl']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['street'] = this.street;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['gstin'] = this.gstin;
    data['logoUrl'] = this.logoUrl;
    return data;
  }
}
