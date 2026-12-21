import 'package:raiser_amc/core/utils/json_parser.dart';

class QuotationDetailsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  QuotationDetailsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  QuotationDetailsModal.fromJson(Map<String, dynamic> json) {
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
  List<Items>? items;
  Currency? currency;
  int? id;
  String? quotationNumber;
  String? quotationType;
  int? companyId;
  var clientId;
  String? customerName;
  String? customerPhone;
  String? customerEmail;
  String? customerAddress;
  String? customerState;
  String? customerGstNumber;
  var amcId;
  var convertedInvoiceId;
  String? amount;
  String? subtotal;
  String? taxRate;
  String? taxAmount;
  String? discount;
  String? issueDate;
  String? validUntil;
  String? status;
  String? notes;
  String? terms;
  String? createdAt;
  String? updatedAt;
  var client;
  var amc;
  Company? company;
  var convertedInvoice;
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
        this.convertedInvoiceId,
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
        this.createdAt,
        this.updatedAt,
        this.client,
        this.amc,
        this.company,
        this.convertedInvoice,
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
    id = JsonParser.asInt(json['id']);
    quotationNumber = JsonParser.asString(json['quotationNumber']);
    quotationType = JsonParser.asString(json['quotationType']);
    companyId = JsonParser.asInt(json['companyId']);
    clientId = json['clientId'];
    customerName = JsonParser.asString(json['customerName']);
    customerPhone = JsonParser.asString(json['customerPhone']);
    customerEmail = JsonParser.asString(json['customerEmail']);
    customerAddress = JsonParser.asString(json['customerAddress']);
    customerState = JsonParser.asString(json['customerState']);
    customerGstNumber = JsonParser.asString(json['customerGstNumber']);
    amcId = json['amcId'];
    convertedInvoiceId = json['convertedInvoiceId'];
    amount = JsonParser.asString(json['amount']);
    subtotal = JsonParser.asString(json['subtotal']);
    taxRate = JsonParser.asString(json['taxRate']);
    taxAmount = JsonParser.asString(json['taxAmount']);
    discount = JsonParser.asString(json['discount']);
    issueDate = JsonParser.asString(json['issueDate']);
    validUntil = JsonParser.asString(json['validUntil']);
    status = JsonParser.asString(json['status']);
    notes = JsonParser.asString(json['notes']);
    terms = JsonParser.asString(json['terms']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    client = json['client'];
    amc = json['amc'];
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    convertedInvoice = json['convertedInvoice'];
    viewUrl = JsonParser.asString(json['viewUrl']);
    downloadUrl = JsonParser.asString(json['downloadUrl']);
    printUrl = JsonParser.asString(json['printUrl']);
    pdfUrl = JsonParser.asString(json['pdfUrl']);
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
    data['convertedInvoiceId'] = this.convertedInvoiceId;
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
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['client'] = this.client;
    data['amc'] = this.amc;
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    data['convertedInvoice'] = this.convertedInvoice;
    data['viewUrl'] = this.viewUrl;
    data['downloadUrl'] = this.downloadUrl;
    data['printUrl'] = this.printUrl;
    data['pdfUrl'] = this.pdfUrl;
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
    taxRate = num.tryParse(json['taxRate']?.toString() ?? '');
    quantity = num.tryParse(json['quantity']?.toString() ?? '');
    unitPrice = num.tryParse(json['unitPrice']?.toString() ?? '');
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

class Company {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? street;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  String? gstin;
  var logoUrl;
  String? website;

  Company(
      {this.id,
        this.name,
        this.phone,
        this.email,
        this.street,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.gstin,
        this.logoUrl,
        this.website});

  Company.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    phone = JsonParser.asString(json['phone']);
    email = JsonParser.asString(json['email']);
    street = JsonParser.asString(json['street']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    gstin = JsonParser.asString(json['gstin']);
    logoUrl = json['logoUrl'];
    website = JsonParser.asString(json['website']);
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
    data['country'] = this.country;
    data['gstin'] = this.gstin;
    data['logoUrl'] = this.logoUrl;
    data['website'] = this.website;
    return data;
  }
}
