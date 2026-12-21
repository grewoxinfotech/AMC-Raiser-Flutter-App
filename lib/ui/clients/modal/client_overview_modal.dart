import 'package:raiser_amc/core/utils/json_parser.dart';

class ClientOverviewModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  ClientOverviewData? data;

  ClientOverviewModal({
    this.status,
    this.statusCode,
    this.module,
    this.message,
    this.data,
  });

  ClientOverviewModal.fromJson(Map<String, dynamic> json) {
    status = JsonParser.asString(json['status']);
    statusCode = JsonParser.asInt(json['statusCode']);
    module = JsonParser.asString(json['module']);
    message = JsonParser.asString(json['message']);
    data = json['data'] != null
        ? ClientOverviewData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'statusCode': statusCode,
    'module': module,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class ClientOverviewData {
  Client? client;
  Stats? stats;
  List<Amcs>? amcs;
  List<Equipments>? equipments;
  List<Complaints>? complaints;
  List<Invoices>? invoices;
  List<ClientPayment>? payments;
  List<ServiceVisits>? serviceVisits;

  ClientOverviewData({
    this.client,
    this.stats,
    this.amcs,
    this.equipments,
    this.complaints,
    this.invoices,
    this.payments,
    this.serviceVisits,
  });

  ClientOverviewData.fromJson(Map<String, dynamic> json) {
    client = json['client'] != null ? Client.fromJson(json['client']) : null;
    stats = json['stats'] != null ? Stats.fromJson(json['stats']) : null;
    amcs = (json['amcs'] as List?)?.map((e) => Amcs.fromJson(e)).toList();
    equipments = (json['equipments'] as List?)
        ?.map((e) => Equipments.fromJson(e))
        .toList();
    complaints = (json['complaints'] as List?)
        ?.map((e) => Complaints.fromJson(e))
        .toList();
    invoices = (json['invoices'] as List?)
        ?.map((e) => Invoices.fromJson(e))
        .toList();
    payments = (json['payments'] as List?)
        ?.map((e) => ClientPayment.fromJson(e))
        .toList();
    serviceVisits = (json['serviceVisits'] as List?)
        ?.map((e) => ServiceVisits.fromJson(e))
        .toList();
  }

  Map<String, dynamic> toJson() => {
    if (client != null) 'client': client!.toJson(),
    if (stats != null) 'stats': stats!.toJson(),
    if (amcs != null) 'amcs': amcs!.map((e) => e.toJson()).toList(),
    if (equipments != null)
      'equipments': equipments!.map((e) => e.toJson()).toList(),
    if (complaints != null)
      'complaints': complaints!.map((e) => e.toJson()).toList(),
    if (invoices != null) 'invoices': invoices!.map((e) => e.toJson()).toList(),
    if (payments != null) 'payments': payments!.map((e) => e.toJson()).toList(),
    if (serviceVisits != null)
      'serviceVisits': serviceVisits!.map((e) => e.toJson()).toList(),
  };
}

class Client {
  int? id;
  String? uuid, name, email, role, phone;
  dynamic alternatePhone, businessName, gstNumber;
  String? street;
  dynamic landmark;
  String? city, state, postalCode, country;
  dynamic mapUrl, notes;
  String? documentStatus, status;
  bool? otpLoginEnabled;
  String? createdAt, updatedAt;
  int? companyId;

  Client({
    this.id,
    this.uuid,
    this.name,
    this.email,
    this.role,
    this.phone,
    this.alternatePhone,
    this.businessName,
    this.gstNumber,
    this.street,
    this.landmark,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.mapUrl,
    this.notes,
    this.documentStatus,
    this.status,
    this.otpLoginEnabled,
    this.createdAt,
    this.updatedAt,
    this.companyId,
  });

  Client.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    uuid = json['uuid'];
    name = json['name'];
    email = json['email'];
    role = json['role'];
    phone = json['phone'];
    alternatePhone = json['alternatePhone'];
    businessName = json['businessName'];
    gstNumber = json['gstNumber'];
    street = JsonParser.asString(json['street']);
    landmark = json['landmark'];
    city = json['city'];
    state = json['state'];
    postalCode = json['postalCode'];
    country = json['country'];
    mapUrl = json['mapUrl'];
    notes = json['notes'];
    documentStatus = json['documentStatus'];
    status = json['status'];
    otpLoginEnabled = JsonParser.asBool(json['otpLoginEnabled']);
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    companyId = JsonParser.asInt(json['companyId']);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'name': name,
    'email': email,
    'role': role,
    'phone': phone,
    'alternatePhone': alternatePhone,
    'businessName': businessName,
    'gstNumber': gstNumber,
    'street': street,
    'landmark': landmark,
    'city': city,
    'state': state,
    'postalCode': postalCode,
    'country': country,
    'mapUrl': mapUrl,
    'notes': notes,
    'documentStatus': documentStatus,
    'status': status,
    'otpLoginEnabled': otpLoginEnabled,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'companyId': companyId,
  };
}

class Stats {
  int? totalAMCs, activeAMCs, expiredAMCs, cancelledAMCs;
  int? totalEquipments, totalComplaints, openComplaints, resolvedComplaints;
  double? totalInvoiced, totalPaid, outstandingBalance, totalPayments;
  int? totalVisits, completedVisits, pendingVisits;

  Stats({
    this.totalAMCs,
    this.activeAMCs,
    this.expiredAMCs,
    this.cancelledAMCs,
    this.totalEquipments,
    this.totalComplaints,
    this.openComplaints,
    this.resolvedComplaints,
    this.totalInvoiced,
    this.totalPaid,
    this.outstandingBalance,
    this.totalPayments,
    this.totalVisits,
    this.completedVisits,
    this.pendingVisits,
  });

  Stats.fromJson(Map<String, dynamic> json) {
    totalAMCs = json['totalAMCs'];
    activeAMCs = json['activeAMCs'];
    expiredAMCs = json['expiredAMCs'];
    cancelledAMCs = json['cancelledAMCs'];
    totalEquipments = json['totalEquipments'];
    totalComplaints = json['totalComplaints'];
    openComplaints = json['openComplaints'];
    resolvedComplaints = json['resolvedComplaints'];
    totalInvoiced = double.tryParse(json['totalInvoiced']?.toString() ?? '');
    totalPaid = double.tryParse(json['totalPaid']?.toString() ?? '');
    outstandingBalance =
        double.tryParse(json['outstandingBalance']?.toString() ?? '');
    totalPayments = double.tryParse(json['totalPayments']?.toString() ?? '');
    totalVisits = json['totalVisits'];
    completedVisits = json['completedVisits'];
    pendingVisits = json['pendingVisits'];
  }

  Map<String, dynamic> toJson() => {
    'totalAMCs': totalAMCs,
    'activeAMCs': activeAMCs,
    'expiredAMCs': expiredAMCs,
    'cancelledAMCs': cancelledAMCs,
    'totalEquipments': totalEquipments,
    'totalComplaints': totalComplaints,
    'openComplaints': openComplaints,
    'resolvedComplaints': resolvedComplaints,
    'totalInvoiced': totalInvoiced,
    'totalPaid': totalPaid,
    'outstandingBalance': outstandingBalance,
    'totalPayments': totalPayments,
    'totalVisits': totalVisits,
    'completedVisits': completedVisits,
    'pendingVisits': pendingVisits,
  };
}

class Amcs {
  int? id, clientId, equipmentId, numberOfServices;
  int? assignedTechnicianId, companyId;
  String? contractNumber, amcType, startDate, endDate;
  String? serviceFrequency, totalAmount, hsnCode, taxRate;
  String? paidAmount, paymentStatus, status, terms, createdAt, updatedAt;
  Equipment? equipment;
  Technician? technician;

  Amcs({
    this.id,
    this.contractNumber,
    this.clientId,
    this.equipmentId,
    this.amcType,
    this.numberOfServices,
    this.assignedTechnicianId,
    this.startDate,
    this.endDate,
    this.serviceFrequency,
    this.totalAmount,
    this.hsnCode,
    this.taxRate,
    this.paidAmount,
    this.paymentStatus,
    this.status,
    this.terms,
    this.createdAt,
    this.updatedAt,
    this.companyId,
    this.equipment,
    this.technician,
  });

  Amcs.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    contractNumber = json['contractNumber'];
    clientId = json['clientId'];
    equipmentId = json['equipmentId'];
    amcType = json['amcType'];
    numberOfServices = json['numberOfServices'];
    assignedTechnicianId = json['assignedTechnicianId'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    serviceFrequency = json['serviceFrequency'];
    totalAmount = json['totalAmount'];
    hsnCode = json['hsnCode'];
    taxRate = json['taxRate'];
    paidAmount = json['paidAmount'];
    paymentStatus = json['paymentStatus'];
    status = json['status'];
    terms = json['terms'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    companyId = json['companyId'];
    equipment = json['equipment'] != null
        ? Equipment.fromJson(json['equipment'])
        : null;
    technician = json['technician'] != null
        ? Technician.fromJson(json['technician'])
        : null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'contractNumber': contractNumber,
    'clientId': clientId,
    'equipmentId': equipmentId,
    'amcType': amcType,
    'numberOfServices': numberOfServices,
    'assignedTechnicianId': assignedTechnicianId,
    'startDate': startDate,
    'endDate': endDate,
    'serviceFrequency': serviceFrequency,
    'totalAmount': totalAmount,
    'hsnCode': hsnCode,
    'taxRate': taxRate,
    'paidAmount': paidAmount,
    'paymentStatus': paymentStatus,
    'status': status,
    'terms': terms,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'companyId': companyId,
    if (equipment != null) 'equipment': equipment!.toJson(),
    if (technician != null) 'technician': technician!.toJson(),
  };
}

class Equipment {
  int? id;
  String? name, modelNumber, serialNumber, category, brand, location;

  Equipment({
    this.id,
    this.name,
    this.modelNumber,
    this.serialNumber,
    this.category,
    this.brand,
    this.location,
  });

  Equipment.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = json['name'];
    modelNumber = json['modelNumber'];
    serialNumber = json['serialNumber'];
    category = json['category'];
    brand = json['brand'];
    location = json['location'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'modelNumber': modelNumber,
    'serialNumber': serialNumber,
    'category': category,
    'brand': brand,
    'location': location,
  };
}

class Technician {
  int? id;
  String? name, phone;

  Technician({this.id, this.name, this.phone});

  Technician.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = json['name'];
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
}

class Equipments {
  int? id, clientId, companyId;
  String? name, itemType, category, brand, modelNumber, serialNumber;
  String? capacity, location, mapUrl, description;
  String? installationDate, warrantyExpiry, price, hsnCode, taxRate;
  String? createdAt, updatedAt;

  Equipments({
    this.id,
    this.name,
    this.itemType,
    this.category,
    this.brand,
    this.modelNumber,
    this.serialNumber,
    this.capacity,
    this.location,
    this.mapUrl,
    this.description,
    this.installationDate,
    this.warrantyExpiry,
    this.price,
    this.hsnCode,
    this.taxRate,
    this.clientId,
    this.createdAt,
    this.updatedAt,
    this.companyId,
  });

  Equipments.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    itemType = json['itemType'];
    category = json['category'];
    brand = json['brand'];
    modelNumber = json['modelNumber'];
    serialNumber = json['serialNumber'];
    capacity = json['capacity'];
    location = json['location'];
    mapUrl = json['mapUrl'];
    description = json['description'];
    installationDate = json['installationDate'];
    warrantyExpiry = json['warrantyExpiry'];
    price = json['price'];
    hsnCode = json['hsnCode'];
    taxRate = json['taxRate'];
    clientId = json['clientId'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    companyId = json['companyId'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'itemType': itemType,
    'category': category,
    'brand': brand,
    'modelNumber': modelNumber,
    'serialNumber': serialNumber,
    'capacity': capacity,
    'location': location,
    'mapUrl': mapUrl,
    'description': description,
    'installationDate': installationDate,
    'warrantyExpiry': warrantyExpiry,
    'price': price,
    'hsnCode': hsnCode,
    'taxRate': taxRate,
    'clientId': clientId,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'companyId': companyId,
  };
}

class Complaints {
  int? id, amcId, clientId, assignedTechnicianId;
  String? ticketNumber, issueDescription, priority, status;
  String? resolutionNotes, createdAt, updatedAt;
  dynamic resolvedAt, updatedBy;
  ClientAmcInfo? amc;
  Technician? assignedTechnician;

  Complaints({
    this.id,
    this.ticketNumber,
    this.amcId,
    this.clientId,
    this.assignedTechnicianId,
    this.issueDescription,
    this.priority,
    this.status,
    this.resolutionNotes,
    this.resolvedAt,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.amc,
    this.assignedTechnician,
  });

  Complaints.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketNumber = json['ticketNumber'];
    amcId = json['amcId'];
    clientId = json['clientId'];
    assignedTechnicianId = json['assignedTechnicianId'];
    issueDescription = json['issueDescription'];
    priority = json['priority'];
    status = json['status'];
    resolutionNotes = json['resolutionNotes'];
    resolvedAt = json['resolvedAt'];
    updatedBy = json['updatedBy'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    amc = json['amc'] != null ? ClientAmcInfo.fromJson(json['amc']) : null;
    assignedTechnician = json['assignedTechnician'] != null
        ? Technician.fromJson(json['assignedTechnician'])
        : null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticketNumber': ticketNumber,
    'amcId': amcId,
    'clientId': clientId,
    'assignedTechnicianId': assignedTechnicianId,
    'issueDescription': issueDescription,
    'priority': priority,
    'status': status,
    'resolutionNotes': resolutionNotes,
    'resolvedAt': resolvedAt,
    'updatedBy': updatedBy,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    if (amc != null) 'amc': amc!.toJson(),
    if (assignedTechnician != null)
      'assignedTechnician': assignedTechnician!.toJson(),
  };
}

class ClientAmcInfo {
  int? id;
  String? contractNumber, status;

  ClientAmcInfo({this.id, this.contractNumber, this.status});

  ClientAmcInfo.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    contractNumber = json['contractNumber'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'contractNumber': contractNumber,
    'status': status,
  };
}

class Invoices {
  List<Items>? items;
  List<PaymentSchedule>? paymentSchedule;
  Currency? currency;
  int? id, companyId, clientId, amcId;
  String? invoiceNumber, invoiceType, amount, paidAmount, dueAmount;
  String? status, issueDate, dueDate, paymentDate, paymentMethod;
  String? notes, terms, subtotal, taxRate, taxAmount, discount;
  String? createdAt, updatedAt;
  ClientAmcInfo? amc;
  List<InvoicePayment>? payments;

  Invoices({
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
    this.amc,
    this.payments,
  });

  Invoices.fromJson(Map<String, dynamic> json) {
    items = (json['items'] as List?)?.map((e) => Items.fromJson(e)).toList();
    paymentSchedule = (json['paymentSchedule'] as List?)
        ?.map((e) => PaymentSchedule.fromJson(e))
        .toList();
    currency = json['currency'] != null
        ? Currency.fromJson(json['currency'])
        : null;
    id = json['id'];
    invoiceNumber = json['invoiceNumber'];
    invoiceType = json['invoiceType'];
    companyId = json['companyId'];
    clientId = json['clientId'];
    amcId = json['amcId'];
    amount = json['amount'];
    paidAmount = json['paidAmount'];
    dueAmount = json['dueAmount'];
    status = json['status'];
    issueDate = json['issueDate'];
    dueDate = json['dueDate'];
    paymentDate = json['paymentDate'];
    paymentMethod = json['paymentMethod'];
    notes = json['notes'];
    terms = json['terms'];
    subtotal = json['subtotal'];
    taxRate = json['taxRate'];
    taxAmount = json['taxAmount'];
    discount = json['discount'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    amc = json['amc'] != null ? ClientAmcInfo.fromJson(json['amc']) : null;
    payments = (json['payments'] as List?)
        ?.map((e) => InvoicePayment.fromJson(e))
        .toList();
  }

  Map<String, dynamic> toJson() => {
    if (items != null) 'items': items!.map((e) => e.toJson()).toList(),
    if (paymentSchedule != null)
      'paymentSchedule': paymentSchedule!.map((e) => e.toJson()).toList(),
    if (currency != null) 'currency': currency!.toJson(),
    'id': id,
    'invoiceNumber': invoiceNumber,
    'invoiceType': invoiceType,
    'companyId': companyId,
    'clientId': clientId,
    'amcId': amcId,
    'amount': amount,
    'paidAmount': paidAmount,
    'dueAmount': dueAmount,
    'status': status,
    'issueDate': issueDate,
    'dueDate': dueDate,
    'paymentDate': paymentDate,
    'paymentMethod': paymentMethod,
    'notes': notes,
    'terms': terms,
    'subtotal': subtotal,
    'taxRate': taxRate,
    'taxAmount': taxAmount,
    'discount': discount,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    if (amc != null) 'amc': amc!.toJson(),
    if (payments != null) 'payments': payments!.map((e) => e.toJson()).toList(),
  };
}

class Items {
  String? hsnCode, description, equipmentId;
  int? taxRate, quantity, unitPrice;

  Items({
    this.hsnCode,
    this.taxRate,
    this.quantity,
    this.unitPrice,
    this.description,
    this.equipmentId,
  });

  Items.fromJson(Map<String, dynamic> json) {
    hsnCode = json['hsnCode'];
    taxRate = json['taxRate'];
    quantity = json['quantity'];
    unitPrice = json['unitPrice'];
    description = json['description'];
    equipmentId = json['equipmentId']?.toString();
  }

  Map<String, dynamic> toJson() => {
    'hsnCode': hsnCode,
    'taxRate': taxRate,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'description': description,
    'equipmentId': equipmentId,
  };
}

class PaymentSchedule {
  String? label, status, dueDate;
  int? amount, partNo, paidAmount;

  PaymentSchedule({
    this.label,
    this.amount,
    this.partNo,
    this.status,
    this.dueDate,
    this.paidAmount,
  });

  PaymentSchedule.fromJson(Map<String, dynamic> json) {
    label = json['label'];
    amount = json['amount'];
    partNo = json['partNo'];
    status = json['status'];
    dueDate = json['dueDate'];
    paidAmount = json['paidAmount'];
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'amount': amount,
    'partNo': partNo,
    'status': status,
    'dueDate': dueDate,
    'paidAmount': paidAmount,
  };
}

class Currency {
  String? code, name, symbol, symbolNative;

  Currency({this.code, this.name, this.symbol, this.symbolNative});

  Currency.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    name = json['name'];
    symbol = json['symbol'];
    symbolNative = json['symbolNative'];
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'symbol': symbol,
    'symbolNative': symbolNative,
  };
}

class InvoicePayment {
  int? id;
  String? receiptNumber, amount, paymentMethod, paymentDate, status;

  InvoicePayment({
    this.id,
    this.receiptNumber,
    this.amount,
    this.paymentMethod,
    this.paymentDate,
    this.status,
  });

  InvoicePayment.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    receiptNumber = json['receiptNumber'];
    amount = json['amount'];
    paymentMethod = json['paymentMethod'];
    paymentDate = json['paymentDate'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'receiptNumber': receiptNumber,
    'amount': amount,
    'paymentMethod': paymentMethod,
    'paymentDate': paymentDate,
    'status': status,
  };
}

class ClientPayment {
  int? id, companyId, clientId, invoiceId;
  String? receiptNumber, amount, paymentDate, paymentMethod;
  String? transactionReference, notes, status, createdAt, updatedAt;
  Invoice? invoice;

  ClientPayment({
    this.id,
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
    this.invoice,
  });

  ClientPayment.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    receiptNumber = json['receiptNumber'];
    companyId = json['companyId'];
    clientId = json['clientId'];
    invoiceId = json['invoiceId'];
    amount = json['amount'];
    paymentDate = json['paymentDate'];
    paymentMethod = json['paymentMethod'];
    transactionReference = json['transactionReference'];
    notes = json['notes'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    invoice = json['invoice'] != null
        ? Invoice.fromJson(json['invoice'])
        : null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'receiptNumber': receiptNumber,
    'companyId': companyId,
    'clientId': clientId,
    'invoiceId': invoiceId,
    'amount': amount,
    'paymentDate': paymentDate,
    'paymentMethod': paymentMethod,
    'transactionReference': transactionReference,
    'notes': notes,
    'status': status,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    if (invoice != null) 'invoice': invoice!.toJson(),
  };
}

class Invoice {
  int? id;
  String? invoiceNumber, amount, status;

  Invoice({this.id, this.invoiceNumber, this.amount, this.status});

  Invoice.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    invoiceNumber = json['invoiceNumber'];
    amount = json['amount'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'invoiceNumber': invoiceNumber,
    'amount': amount,
    'status': status,
  };
}

class ServiceVisits {
  List<String>? photoUrls;
  int? id, amcId, technicianId;
  String? scheduledDate, completedDate, visitType, status;
  String? serviceNotes, clientSignature, createdAt, updatedAt;
  ClientAmcInfo? amc;
  Technician? technician;

  ServiceVisits({
    this.photoUrls,
    this.id,
    this.amcId,
    this.technicianId,
    this.scheduledDate,
    this.completedDate,
    this.visitType,
    this.status,
    this.serviceNotes,
    this.clientSignature,
    this.createdAt,
    this.updatedAt,
    this.amc,
    this.technician,
  });

  ServiceVisits.fromJson(Map<String, dynamic> json) {
    photoUrls = (json['photoUrls'] as List?)?.map((e) => e.toString()).toList();
    id = json['id'];
    amcId = json['amcId'];
    technicianId = json['technicianId'];
    scheduledDate = json['scheduledDate'];
    completedDate = json['completedDate'];
    visitType = json['visitType'];
    status = json['status'];
    serviceNotes = json['serviceNotes'];
    clientSignature = json['clientSignature'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    amc = json['amc'] != null ? ClientAmcInfo.fromJson(json['amc']) : null;
    technician = json['technician'] != null
        ? Technician.fromJson(json['technician'])
        : null;
  }

  Map<String, dynamic> toJson() => {
    'photoUrls': photoUrls,
    'id': id,
    'amcId': amcId,
    'technicianId': technicianId,
    'scheduledDate': scheduledDate,
    'completedDate': completedDate,
    'visitType': visitType,
    'status': status,
    'serviceNotes': serviceNotes,
    'clientSignature': clientSignature,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    if (amc != null) 'amc': amc!.toJson(),
    if (technician != null) 'technician': technician!.toJson(),
  };
}
