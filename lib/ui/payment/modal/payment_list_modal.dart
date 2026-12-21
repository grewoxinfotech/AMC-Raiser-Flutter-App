import 'package:raiser_amc/core/utils/json_parser.dart';

class PaymentListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  PaymentListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  PaymentListModal.fromJson(Map<String, dynamic> json) {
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
  List<Payments>? payments;
  int? total;
  int? page;
  int? totalPages;

  Data({this.payments, this.total, this.page, this.totalPages});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['payments'] != null) {
      payments = <Payments>[];
      json['payments'].forEach((v) {
        payments!.add(new Payments.fromJson(v));
      });
    }
    total = JsonParser.asInt(json['total']);
    page = JsonParser.asInt(json['page']);
    totalPages = JsonParser.asInt(json['totalPages']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.payments != null) {
      data['payments'] = this.payments!.map((v) => v.toJson()).toList();
    }
    data['total'] = this.total;
    data['page'] = this.page;
    data['totalPages'] = this.totalPages;
    return data;
  }
}

class Payments {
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

  Payments(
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

  Payments.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    receiptNumber = JsonParser.asString(json['receiptNumber']);
    companyId = JsonParser.asInt(json['companyId']);
    clientId = JsonParser.asInt(json['clientId']);
    invoiceId = JsonParser.asInt(json['invoiceId']);
    amount = JsonParser.asString(json['amount']);
    paymentDate = JsonParser.asString(json['paymentDate']);
    paymentMethod = JsonParser.asString(json['paymentMethod']);
    transactionReference = JsonParser.asString(json['transactionReference']);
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
  Currency? currency;
  int? id;
  String? invoiceNumber;
  String? amount;
  String? paidAmount;
  String? dueAmount;
  String? status;
  String? issueDate;
  Amc? amc;

  Invoice(
      {this.currency,
        this.id,
        this.invoiceNumber,
        this.amount,
        this.paidAmount,
        this.dueAmount,
        this.status,
        this.issueDate,
        this.amc});

  Invoice.fromJson(Map<String, dynamic> json) {
    currency = json['currency'] != null
        ? new Currency.fromJson(json['currency'])
        : null;
    id = JsonParser.asInt(json['id']);
    invoiceNumber = JsonParser.asString(json['invoiceNumber']);
    amount = JsonParser.asString(json['amount']);
    paidAmount = JsonParser.asString(json['paidAmount']);
    dueAmount = JsonParser.asString(json['dueAmount']);
    status = JsonParser.asString(json['status']);
    issueDate = JsonParser.asString(json['issueDate']);
    amc = json['amc'] != null ? new Amc.fromJson(json['amc']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.currency != null) {
      data['currency'] = this.currency!.toJson();
    }
    data['id'] = this.id;
    data['invoiceNumber'] = this.invoiceNumber;
    data['amount'] = this.amount;
    data['paidAmount'] = this.paidAmount;
    data['dueAmount'] = this.dueAmount;
    data['status'] = this.status;
    data['issueDate'] = this.issueDate;
    if (this.amc != null) {
      data['amc'] = this.amc!.toJson();
    }
    return data;
  }
}

class Currency {
  String? code;
  String? name;
  String? symbolNative;
  String? symbol;

  Currency({this.code, this.name, this.symbolNative, this.symbol});

  Currency.fromJson(Map<String, dynamic> json) {
    code = JsonParser.asString(json['code']);
    name = JsonParser.asString(json['name']);
    symbolNative = JsonParser.asString(json['symbolNative']);
    symbol = JsonParser.asString(json['symbol']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['name'] = this.name;
    data['symbolNative'] = this.symbolNative;
    data['symbol'] = this.symbol;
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
  var logoUrl;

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
    logoUrl = json['logoUrl'];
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
