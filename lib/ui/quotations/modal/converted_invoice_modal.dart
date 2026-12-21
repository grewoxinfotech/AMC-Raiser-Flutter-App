import 'package:raiser_amc/core/utils/json_parser.dart';


class ConvertedInvoiceModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ConvertedInvoiceModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  ConvertedInvoiceModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null
        ? Data.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    json['status'] = status;
    json['statusCode'] = statusCode;
    json['module'] = module;
    json['message'] = message;

    if (data != null) {
      json['data'] = data!.toJson();
    }

    return json;
  }
}

class Data {
  Quotation? quotation;
  Invoice? invoice;

  Data({this.quotation, this.invoice});

  Data.fromJson(Map<String, dynamic> json) {
    quotation = json['quotation'] != null
        ? Quotation.fromJson(json['quotation'])
        : null;

    invoice = json['invoice'] != null
        ? Invoice.fromJson(json['invoice'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    if (quotation != null) {
      json['quotation'] = quotation!.toJson();
    }

    if (invoice != null) {
      json['invoice'] = invoice!.toJson();
    }

    return json;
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
  dynamic customerState;
  dynamic customerGstNumber;
  dynamic amcId;
  int? convertedInvoiceId;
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
  dynamic amc;
  Company? company;
  dynamic convertedInvoice;

  Quotation({
    this.items,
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
  });

  Quotation.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }

    currency = json['currency'] != null
        ? Currency.fromJson(json['currency'])
        : null;

    id = JsonParser.asInt(json['id']);
    quotationNumber = JsonParser.asString(json['quotationNumber']);
    quotationType = JsonParser.asString(json['quotationType']);
    companyId = JsonParser.asInt(json['companyId']);
    clientId = JsonParser.asInt(json['clientId']);
    customerName = JsonParser.asString(json['customerName']);
    customerPhone = JsonParser.asString(json['customerPhone']);
    customerEmail = JsonParser.asString(json['customerEmail']);
    customerAddress = JsonParser.asString(json['customerAddress']);
    customerState = json['customerState'];
    customerGstNumber = json['customerGstNumber'];
    amcId = json['amcId'];
    convertedInvoiceId = JsonParser.asInt(json['convertedInvoiceId']);
    amount = json['amount']?.toString();
    subtotal = json['subtotal']?.toString();
    taxRate = json['taxRate']?.toString();
    taxAmount = json['taxAmount']?.toString();
    discount = json['discount']?.toString();
    issueDate = JsonParser.asString(json['issueDate']);
    validUntil = JsonParser.asString(json['validUntil']);
    status = JsonParser.asString(json['status']);
    notes = JsonParser.asString(json['notes']);
    terms = JsonParser.asString(json['terms']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);

    client = json['client'] != null
        ? Client.fromJson(json['client'])
        : null;

    amc = json['amc'];

    company = json['company'] != null
        ? Company.fromJson(json['company'])
        : null;

    convertedInvoice = json['convertedInvoice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    if (items != null) {
      json['items'] = items!.map((v) => v.toJson()).toList();
    }

    if (currency != null) {
      json['currency'] = currency!.toJson();
    }

    json['id'] = id;
    json['quotationNumber'] = quotationNumber;
    json['quotationType'] = quotationType;
    json['companyId'] = companyId;
    json['clientId'] = clientId;
    json['customerName'] = customerName;
    json['customerPhone'] = customerPhone;
    json['customerEmail'] = customerEmail;
    json['customerAddress'] = customerAddress;
    json['customerState'] = customerState;
    json['customerGstNumber'] = customerGstNumber;
    json['amcId'] = amcId;
    json['convertedInvoiceId'] = convertedInvoiceId;
    json['amount'] = amount;
    json['subtotal'] = subtotal;
    json['taxRate'] = taxRate;
    json['taxAmount'] = taxAmount;
    json['discount'] = discount;
    json['issueDate'] = issueDate;
    json['validUntil'] = validUntil;
    json['status'] = status;
    json['notes'] = notes;
    json['terms'] = terms;
    json['createdAt'] = createdAt;
    json['updatedAt'] = updatedAt;

    if (client != null) {
      json['client'] = client!.toJson();
    }

    json['amc'] = amc;

    if (company != null) {
      json['company'] = company!.toJson();
    }

    json['convertedInvoice'] = convertedInvoice;

    return json;
  }
}

class Items {
  String? hsnCode;
  num? taxRate;
  num? quantity;
  num? unitPrice;
  String? description;
  String? equipmentId;

  Items({
    this.hsnCode,
    this.taxRate,
    this.quantity,
    this.unitPrice,
    this.description,
    this.equipmentId,
  });

  Items.fromJson(Map<String, dynamic> json) {
    hsnCode = json['hsnCode']?.toString();
    taxRate = num.tryParse(json['taxRate']?.toString() ?? '');
    quantity = num.tryParse(json['quantity']?.toString() ?? '');
    unitPrice = num.tryParse(json['unitPrice']?.toString() ?? '');
    description = JsonParser.asString(json['description']);
    equipmentId = json['equipmentId']?.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'hsnCode': hsnCode,
      'taxRate': taxRate,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'description': description,
      'equipmentId': equipmentId,
    };
  }
}

class Currency {
  String? code;
  String? name;
  String? symbol;
  String? symbolNative;

  Currency({
    this.code,
    this.name,
    this.symbol,
    this.symbolNative,
  });

  Currency.fromJson(Map<String, dynamic> json) {
    code = JsonParser.asString(json['code']);
    name = JsonParser.asString(json['name']);
    symbol = JsonParser.asString(json['symbol']);
    symbolNative = JsonParser.asString(json['symbolNative']);
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'symbol': symbol,
      'symbolNative': symbolNative,
    };
  }
}

class Client {
  int? id;
  String? name;
  dynamic businessName;
  String? email;
  String? phone;
  String? street;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  dynamic gstNumber;

  Client({
    this.id,
    this.name,
    this.businessName,
    this.email,
    this.phone,
    this.street,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.gstNumber,
  });

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    businessName = json['businessName'];
    email = JsonParser.asString(json['email']);
    phone = JsonParser.asString(json['phone']);
    street = JsonParser.asString(json['street']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    gstNumber = json['gstNumber'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'businessName': businessName,
      'email': email,
      'phone': phone,
      'street': street,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      'gstNumber': gstNumber,
    };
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
  dynamic logoUrl;
  String? website;

  Company({
    this.id,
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
    this.website,
  });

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
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'street': street,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      'gstin': gstin,
      'logoUrl': logoUrl,
      'website': website,
    };
  }
}

class Invoice {
  List<Items>? items;

  // FIX: Null model ni jagyae dynamic list
  List<dynamic>? paymentSchedule;

  Currency? currency;
  int? id;
  String? invoiceNumber;
  String? invoiceType;
  int? companyId;
  int? clientId;
  dynamic amcId;
  String? amount;
  num? paidAmount;
  num? dueAmount;
  String? subtotal;
  String? taxRate;
  String? taxAmount;
  String? discount;
  String? issueDate;
  String? dueDate;
  String? notes;
  String? terms;
  String? status;
  dynamic paymentMethod;
  dynamic paymentDate;
  String? updatedAt;
  String? createdAt;

  Invoice({
    this.items,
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
  });

  Invoice.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }

    // FIX: No Null.fromJson()
    if (json['paymentSchedule'] != null) {
      paymentSchedule = List<dynamic>.from(
        json['paymentSchedule'],
      );
    }

    currency = json['currency'] != null
        ? Currency.fromJson(json['currency'])
        : null;

    id = JsonParser.asInt(json['id']);
    invoiceNumber = JsonParser.asString(json['invoiceNumber']);
    invoiceType = JsonParser.asString(json['invoiceType']);
    companyId = JsonParser.asInt(json['companyId']);
    clientId = JsonParser.asInt(json['clientId']);
    amcId = json['amcId'];
    amount = json['amount']?.toString();
    paidAmount = JsonParser.asNum(json['paidAmount']);
    dueAmount = JsonParser.asNum(json['dueAmount']);
    subtotal = json['subtotal']?.toString();
    taxRate = json['taxRate']?.toString();
    taxAmount = json['taxAmount']?.toString();
    discount = json['discount']?.toString();
    issueDate = JsonParser.asString(json['issueDate']);
    dueDate = JsonParser.asString(json['dueDate']);
    notes = JsonParser.asString(json['notes']);
    terms = JsonParser.asString(json['terms']);
    status = JsonParser.asString(json['status']);
    paymentMethod = json['paymentMethod'];
    paymentDate = json['paymentDate'];
    updatedAt = JsonParser.asString(json['updatedAt']);
    createdAt = JsonParser.asString(json['createdAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    if (items != null) {
      json['items'] = items!.map((v) => v.toJson()).toList();
    }

    // FIX: Direct list serialization
    if (paymentSchedule != null) {
      json['paymentSchedule'] = paymentSchedule;
    }

    if (currency != null) {
      json['currency'] = currency!.toJson();
    }

    json['id'] = id;
    json['invoiceNumber'] = invoiceNumber;
    json['invoiceType'] = invoiceType;
    json['companyId'] = companyId;
    json['clientId'] = clientId;
    json['amcId'] = amcId;
    json['amount'] = amount;
    json['paidAmount'] = paidAmount;
    json['dueAmount'] = dueAmount;
    json['subtotal'] = subtotal;
    json['taxRate'] = taxRate;
    json['taxAmount'] = taxAmount;
    json['discount'] = discount;
    json['issueDate'] = issueDate;
    json['dueDate'] = dueDate;
    json['notes'] = notes;
    json['terms'] = terms;
    json['status'] = status;
    json['paymentMethod'] = paymentMethod;
    json['paymentDate'] = paymentDate;
    json['updatedAt'] = updatedAt;
    json['createdAt'] = createdAt;

    return json;
  }
}
