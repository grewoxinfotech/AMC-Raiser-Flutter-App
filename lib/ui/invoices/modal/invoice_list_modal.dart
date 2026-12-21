import 'package:raiser_amc/core/utils/json_parser.dart';

class InvoiceListModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  InvoiceListModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  InvoiceListModal.fromJson(Map<String, dynamic> json) {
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
  List<Invoices>? invoices;
  Pagination? pagination;

  Data({this.invoices, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['invoices'] != null) {
      invoices = <Invoices>[];
      json['invoices'].forEach((v) {
        invoices!.add(new Invoices.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.invoices != null) {
      data['invoices'] = this.invoices!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
  }
}

class Invoices {
  List<Items>? items;
  List<PaymentSchedule>? paymentSchedule;
  Currency? currency;
  int? id;
  String? invoiceNumber;
  String? invoiceType;
  int? companyId;
  int? clientId;
  int? amcId;
  String? amount;
  String? paidAmount;
  String? dueAmount;
  String? status;
  String? issueDate;
  String? dueDate;
  String? paymentDate;
  String? paymentMethod;
  String? notes;
  String? terms;
  String? subtotal;
  String? taxRate;
  String? taxAmount;
  String? discount;
  String? createdAt;
  String? updatedAt;
  Client? client;
  Amc? amc;
  Company? company;
  List<Payments>? payments;
  String? viewUrl;
  String? downloadUrl;
  String? printUrl;
  String? pdfUrl;

  Invoices(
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
        this.status,
        this.issueDate,
        this.dueDate,
        this.paymentDate,
        this.paymentMethod,
        this.notes,
        this.terms,
        this.subtotal,
        this.taxRate,
        this.taxAmount,
        this.discount,
        this.createdAt,
        this.updatedAt,
        this.client,
        this.amc,
        this.company,
        this.payments,
        this.viewUrl,
        this.downloadUrl,
        this.printUrl,
        this.pdfUrl});

  Invoices.fromJson(Map<String, dynamic> json) {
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
    id = JsonParser.asInt(json['id']);
    invoiceNumber = JsonParser.asString(json['invoiceNumber']);
    invoiceType = JsonParser.asString(json['invoiceType']);
    companyId = JsonParser.asInt(json['companyId']);
    clientId = JsonParser.asInt(json['clientId']);
    amcId = JsonParser.asInt(json['amcId']);
    amount = JsonParser.asString(json['amount']);
    paidAmount = JsonParser.asString(json['paidAmount']);
    dueAmount = JsonParser.asString(json['dueAmount']);
    status = JsonParser.asString(json['status']);
    issueDate = JsonParser.asString(json['issueDate']);
    dueDate = JsonParser.asString(json['dueDate']);
    paymentDate = JsonParser.asString(json['paymentDate']);
    paymentMethod = JsonParser.asString(json['paymentMethod']);
    notes = JsonParser.asString(json['notes']);
    terms = JsonParser.asString(json['terms']);
    subtotal = JsonParser.asString(json['subtotal']);
    taxRate = JsonParser.asString(json['taxRate']);
    taxAmount = JsonParser.asString(json['taxAmount']);
    discount = JsonParser.asString(json['discount']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    client =
    json['client'] != null ? new Client.fromJson(json['client']) : null;
    amc = json['amc'] != null ? new Amc.fromJson(json['amc']) : null;
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    if (json['payments'] != null) {
      payments = <Payments>[];
      json['payments'].forEach((v) {
        payments!.add(new Payments.fromJson(v));
      });
    }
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
    data['status'] = this.status;
    data['issueDate'] = this.issueDate;
    data['dueDate'] = this.dueDate;
    data['paymentDate'] = this.paymentDate;
    data['paymentMethod'] = this.paymentMethod;
    data['notes'] = this.notes;
    data['terms'] = this.terms;
    data['subtotal'] = this.subtotal;
    data['taxRate'] = this.taxRate;
    data['taxAmount'] = this.taxAmount;
    data['discount'] = this.discount;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    if (this.client != null) {
      data['client'] = this.client!.toJson();
    }
    if (this.amc != null) {
      data['amc'] = this.amc!.toJson();
    }
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    if (this.payments != null) {
      data['payments'] = this.payments!.map((v) => v.toJson()).toList();
    }
    data['viewUrl'] = this.viewUrl;
    data['downloadUrl'] = this.downloadUrl;
    data['printUrl'] = this.printUrl;
    data['pdfUrl'] = this.pdfUrl;
    return data;
  }
}

class Items {
  String? hsnCode;
  int? taxRate;
  int? quantity;
  int? unitPrice;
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
    hsnCode = JsonParser.asString(json['hsnCode']);
    taxRate = JsonParser.asInt(json['taxRate']);
    quantity = JsonParser.asInt(json['quantity']);
    unitPrice = JsonParser.asInt(json['unitPrice']);
    description = JsonParser.asString(json['description']);
    equipmentId = JsonParser.asString(json['equipmentId']);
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

class PaymentSchedule {
  String? label;
  int? amount;
  int? partNo;
  String? status;
  String? dueDate;
  int? paidAmount;

  PaymentSchedule(
      {this.label,
        this.amount,
        this.partNo,
        this.status,
        this.dueDate,
        this.paidAmount});

  PaymentSchedule.fromJson(Map<String, dynamic> json) {
    label = JsonParser.asString(json['label']);
    amount = JsonParser.asInt(json['amount']);
    partNo = JsonParser.asInt(json['partNo']);
    status = JsonParser.asString(json['status']);
    dueDate = JsonParser.asString(json['dueDate']);
    paidAmount = JsonParser.asInt(json['paidAmount']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this.label;
    data['amount'] = this.amount;
    data['partNo'] = this.partNo;
    data['status'] = this.status;
    data['dueDate'] = this.dueDate;
    data['paidAmount'] = this.paidAmount;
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

class Client {
  int? id;
  String? name;
  var businessName;
  String? email;
  String? phone;
  var alternatePhone;
  String? street;
  var landmark;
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
        this.alternatePhone,
        this.street,
        this.landmark,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.gstNumber});

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    businessName = json['businessName'];
    email = JsonParser.asString(json['email']);
    phone = JsonParser.asString(json['phone']);
    alternatePhone = json['alternatePhone'];
    street = JsonParser.asString(json['street']);
    landmark = json['landmark'];
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    gstNumber = json['gstNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['businessName'] = this.businessName;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['alternatePhone'] = this.alternatePhone;
    data['street'] = this.street;
    data['landmark'] = this.landmark;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['country'] = this.country;
    data['gstNumber'] = this.gstNumber;
    return data;
  }
}

class Amc {
  int? id;
  String? contractNumber;
  String? status;

  Amc({this.id, this.contractNumber, this.status});

  Amc.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = JsonParser.asString(json['contractNumber']);
    status = JsonParser.asString(json['status']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contractNumber'] = this.contractNumber;
    data['status'] = this.status;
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

class Payments {
  int? id;
  String? receiptNumber;
  String? amount;
  String? paymentDate;
  String? paymentMethod;
  String? transactionReference;
  String? status;
  String? createdAt;

  Payments(
      {this.id,
        this.receiptNumber,
        this.amount,
        this.paymentDate,
        this.paymentMethod,
        this.transactionReference,
        this.status,
        this.createdAt});

  Payments.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    receiptNumber = JsonParser.asString(json['receiptNumber']);
    amount = JsonParser.asString(json['amount']);
    paymentDate = JsonParser.asString(json['paymentDate']);
    paymentMethod = JsonParser.asString(json['paymentMethod']);
    transactionReference = JsonParser.asString(json['transactionReference']);
    status = JsonParser.asString(json['status']);
    createdAt = JsonParser.asString(json['createdAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['receiptNumber'] = this.receiptNumber;
    data['amount'] = this.amount;
    data['paymentDate'] = this.paymentDate;
    data['paymentMethod'] = this.paymentMethod;
    data['transactionReference'] = this.transactionReference;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    return data;
  }
}

class Pagination {
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  Pagination({this.total, this.page, this.limit, this.totalPages});

  Pagination.fromJson(Map<String, dynamic> json) {
    total = JsonParser.asInt(json['total']);
    page = JsonParser.asInt(json['page']);
    limit = JsonParser.asInt(json['limit']);
    totalPages = JsonParser.asInt(json['totalPages']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = this.total;
    data['page'] = this.page;
    data['limit'] = this.limit;
    data['totalPages'] = this.totalPages;
    return data;
  }
}
