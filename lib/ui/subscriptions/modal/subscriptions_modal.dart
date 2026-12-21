import 'package:raiser_amc/core/utils/json_parser.dart';

class SubscriptionsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  SubscriptionsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  SubscriptionsModal.fromJson(Map<String, dynamic> json) {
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
  List<Subscriptions>? subscriptions;
  Pagination? pagination;

  Data({this.subscriptions, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['subscriptions'] != null) {
      subscriptions = <Subscriptions>[];
      json['subscriptions'].forEach((v) {
        subscriptions!.add(new Subscriptions.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.subscriptions != null) {
      data['subscriptions'] =
          this.subscriptions!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
  }
}

class Subscriptions {
  int? id;
  int? companyId;
  int? planId;
  String? status;
  String? startDate;
  String? endDate;
  String? renewalDate;
  String? billingCycle;
  String? amount;
  String? paymentStatus;
  String? lastPaymentDate;
  String? nextPaymentDate;
  bool? autoRenew;
  var trialEndsAt;
  var cancelledAt;
  var cancellationReason;
  String? createdAt;
  String? updatedAt;
  Plan? plan;
  Company? company;

  Subscriptions(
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
        this.updatedAt,
        this.plan,
        this.company});

  Subscriptions.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    companyId = JsonParser.asInt(json['companyId']);
    planId = JsonParser.asInt(json['planId']);
    status = JsonParser.asString(json['status']);
    startDate = JsonParser.asString(json['startDate']);
    endDate = JsonParser.asString(json['endDate']);
    renewalDate = JsonParser.asString(json['renewalDate']);
    billingCycle = JsonParser.asString(json['billingCycle']);
    amount = JsonParser.asString(json['amount']);
    paymentStatus = JsonParser.asString(json['paymentStatus']);
    lastPaymentDate = JsonParser.asString(json['lastPaymentDate']);
    nextPaymentDate = JsonParser.asString(json['nextPaymentDate']);
    autoRenew = JsonParser.asBool(json['autoRenew']);
    trialEndsAt = json['trialEndsAt'];
    cancelledAt = json['cancelledAt'];
    cancellationReason = json['cancellationReason'];
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    plan = json['plan'] != null ? new Plan.fromJson(json['plan']) : null;
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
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
    if (this.plan != null) {
      data['plan'] = this.plan!.toJson();
    }
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    return data;
  }
}

class Plan {
  List<String>? features;
  Limits? limits;
  int? id;
  String? name;
  String? displayName;
  String? description;
  String? price;
  String? billingCycle;
  bool? isActive;
  bool? isDefault;
  bool? isTrialPlan;
  bool? isPopular;
  int? trialDays;
  String? createdAt;
  String? updatedAt;

  Plan(
      {this.features,
        this.limits,
        this.id,
        this.name,
        this.displayName,
        this.description,
        this.price,
        this.billingCycle,
        this.isActive,
        this.isDefault,
        this.isTrialPlan,
        this.isPopular,
        this.trialDays,
        this.createdAt,
        this.updatedAt});

  Plan.fromJson(Map<String, dynamic> json) {
    features =
        (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [];
    limits =
    json['limits'] != null ? new Limits.fromJson(json['limits']) : null;
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    displayName = JsonParser.asString(json['displayName']);
    description = JsonParser.asString(json['description']);
    price = JsonParser.asString(json['price']);
    billingCycle = JsonParser.asString(json['billingCycle']);
    isActive = JsonParser.asBool(json['isActive']);
    isDefault = JsonParser.asBool(json['isDefault']);
    isTrialPlan = JsonParser.asBool(json['isTrialPlan']);
    isPopular = JsonParser.asBool(json['isPopular']);
    trialDays = JsonParser.asInt(json['trialDays']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['features'] = this.features;
    if (this.limits != null) {
      data['limits'] = this.limits!.toJson();
    }
    data['id'] = this.id;
    data['name'] = this.name;
    data['displayName'] = this.displayName;
    data['description'] = this.description;
    data['price'] = this.price;
    data['billingCycle'] = this.billingCycle;
    data['isActive'] = this.isActive;
    data['isDefault'] = this.isDefault;
    data['isTrialPlan'] = this.isTrialPlan;
    data['isPopular'] = this.isPopular;
    data['trialDays'] = this.trialDays;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}

class Limits {
  int? maxAMCs;
  int? maxUsers;
  int? maxEquipment;

  Limits({this.maxAMCs, this.maxUsers, this.maxEquipment});

  Limits.fromJson(Map<String, dynamic> json) {
    maxAMCs = JsonParser.asInt(json['maxAMCs']);
    maxUsers = JsonParser.asInt(json['maxUsers']);
    maxEquipment = JsonParser.asInt(json['maxEquipment']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['maxAMCs'] = this.maxAMCs;
    data['maxUsers'] = this.maxUsers;
    data['maxEquipment'] = this.maxEquipment;
    return data;
  }
}

class Company {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? street;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  String? currency;
  String? currencySymbol;
  String? gstin;
  String? website;
  var logoUrl;
  String? status;
  String? createdAt;
  String? updatedAt;

  Company(
      {this.id,
        this.name,
        this.email,
        this.phone,
        this.street,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.currency,
        this.currencySymbol,
        this.gstin,
        this.website,
        this.logoUrl,
        this.status,
        this.createdAt,
        this.updatedAt});

  Company.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    phone = JsonParser.asString(json['phone']);
    street = JsonParser.asString(json['street']);
    city = JsonParser.asString(json['city']);
    state = JsonParser.asString(json['state']);
    postalCode = JsonParser.asString(json['postalCode']);
    country = JsonParser.asString(json['country']);
    currency = JsonParser.asString(json['currency']);
    currencySymbol = JsonParser.asString(json['currencySymbol']);
    gstin = JsonParser.asString(json['gstin']);
    website = JsonParser.asString(json['website']);
    logoUrl = json['logoUrl'];
    status = JsonParser.asString(json['status']);
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['street'] = this.street;
    data['city'] = this.city;
    data['state'] = this.state;
    data['postalCode'] = this.postalCode;
    data['country'] = this.country;
    data['currency'] = this.currency;
    data['currencySymbol'] = this.currencySymbol;
    data['gstin'] = this.gstin;
    data['website'] = this.website;
    data['logoUrl'] = this.logoUrl;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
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
