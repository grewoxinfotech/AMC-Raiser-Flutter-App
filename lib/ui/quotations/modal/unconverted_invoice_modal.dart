class UnConvertedInvoiceModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  UnConvertedInvoiceModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  UnConvertedInvoiceModal.fromJson(Map<String, dynamic> json) {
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
  Quotation? quotation;
  String? deletedInvoiceNumber;

  Data({this.quotation, this.deletedInvoiceNumber});

  Data.fromJson(Map<String, dynamic> json) {
    quotation = json['quotation'] != null
        ? new Quotation.fromJson(json['quotation'])
        : null;
    deletedInvoiceNumber = json['deletedInvoiceNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.quotation != null) {
      data['quotation'] = this.quotation!.toJson();
    }
    data['deletedInvoiceNumber'] = this.deletedInvoiceNumber;
    return data;
  }
}

class Quotation {
  List<Items>? items;
  Currency? currency;
  int? id;
  String? quotationNumber;
  String? quotationType;
  int? companyId;
  int? clientId;
  String? customerName;
  String? customerPhone;
  String? customerEmail;
  String? customerAddress;
  var customerState;
  var customerGstNumber;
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
  Client? client;
  var amc;
  Company? company;
  ConvertedInvoice? convertedInvoice;

  Quotation(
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
        this.convertedInvoice});

  Quotation.fromJson(Map<String, dynamic> json) {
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
    clientId = json['clientId'];
    customerName = json['customerName'];
    customerPhone = json['customerPhone'];
    customerEmail = json['customerEmail'];
    customerAddress = json['customerAddress'];
    customerState = json['customerState'];
    customerGstNumber = json['customerGstNumber'];
    amcId = json['amcId'];
    convertedInvoiceId = json['convertedInvoiceId'];
    amount = json['amount'];
    subtotal = json['subtotal'];
    taxRate = json['taxRate'];
    taxAmount = json['taxAmount'];
    discount = json['discount'];
    issueDate = json['issueDate'];
    validUntil = json['validUntil'];
    status = json['status'];
    notes = json['notes'];
    terms = json['terms'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    client =
    json['client'] != null ? new Client.fromJson(json['client']) : null;
    amc = json['amc'];
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    convertedInvoice = json['convertedInvoice'] != null
        ? new ConvertedInvoice.fromJson(json['convertedInvoice'])
        : null;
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
    if (this.client != null) {
      data['client'] = this.client!.toJson();
    }
    data['amc'] = this.amc;
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    if (this.convertedInvoice != null) {
      data['convertedInvoice'] = this.convertedInvoice!.toJson();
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
    taxRate = num.tryParse(json['taxRate']?.toString() ?? '');
    quantity = num.tryParse(json['quantity']?.toString() ?? '');
    unitPrice = num.tryParse(json['unitPrice']?.toString() ?? '');
    description = json['description'];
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
  String? symbol;
  String? symbolNative;

  Currency({this.code, this.name, this.symbol, this.symbolNative});

  Currency.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    name = json['name'];
    symbol = json['symbol'];
    symbolNative = json['symbolNative'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['name'] = this.name;
    data['symbol'] = this.symbol;
    data['symbolNative'] = this.symbolNative;
    return data;
  }
}

class Client {
  int? id;
  String? name;
  var businessName;
  String? email;
  String? phone;
  String? street;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  var gstNumber;

  Client(
      {this.id,
        this.name,
        this.businessName,
        this.email,
        this.phone,
        this.street,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.gstNumber});

  Client.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    businessName = json['businessName'];
    email = json['email'];
    phone = json['phone'];
    street = json['street'];
    city = json['city'];
    state = json['state'];
    postalCode = json['postalCode'];
    country = json['country'];
    gstNumber = json['gstNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['businessName'] = this.businessName;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['street'] = this.street;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['country'] = this.country;
    data['gstNumber'] = this.gstNumber;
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
    id = json['id'];
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
    street = json['street'];
    city = json['city'];
    state = json['state'];
    postalCode = json['postalCode'];
    country = json['country'];
    gstin = json['gstin'];
    logoUrl = json['logoUrl'];
    website = json['website'];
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

class ConvertedInvoice {
  int? id;
  String? invoiceNumber;
  String? status;

  ConvertedInvoice({this.id, this.invoiceNumber, this.status});

  ConvertedInvoice.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    invoiceNumber = json['invoiceNumber'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['invoiceNumber'] = this.invoiceNumber;
    data['status'] = this.status;
    return data;
  }
}
