import 'package:raiser_amc/core/utils/json_parser.dart';

class ProfilesModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  ProfilesModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  ProfilesModal.fromJson(Map<String, dynamic> json) {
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
  Company? company;

  Data({this.company});

  Data.fromJson(Map<String, dynamic> json) {
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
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
  List<Users>? users;
  ActiveSubscription? activeSubscription;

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
        this.updatedAt,
        this.users,
        this.activeSubscription});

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
    if (json['users'] != null) {
      users = <Users>[];
      json['users'].forEach((v) {
        users!.add(new Users.fromJson(v));
      });
    }
    activeSubscription = json['activeSubscription'] != null
        ? new ActiveSubscription.fromJson(json['activeSubscription'])
        : null;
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
    if (this.users != null) {
      data['users'] = this.users!.map((v) => v.toJson()).toList();
    }
    if (this.activeSubscription != null) {
      data['activeSubscription'] = this.activeSubscription!.toJson();
    }
    return data;
  }
}

class Users {
  int? id;
  String? name;
  String? email;
  String? role;
  String? status;

  Users({this.id, this.name, this.email, this.role, this.status});

  Users.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    name = JsonParser.asString(json['name']);
    email = JsonParser.asString(json['email']);
    role = JsonParser.asString(json['role']);
    status = JsonParser.asString(json['status']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['role'] = this.role;
    data['status'] = this.status;
    return data;
  }
}

class ActiveSubscription {
  int? id;
  int? companyId;
  int? planId;
  String? status;
  String? startDate;
  String? endDate;
  var renewalDate;
  String? billingCycle;
  String? amount;
  String? paymentStatus;
  var lastPaymentDate;
  var nextPaymentDate;
  bool? autoRenew;
  var trialEndsAt;
  var cancelledAt;
  var cancellationReason;
  String? createdAt;
  String? updatedAt;
  Plan? plan;

  ActiveSubscription(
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
        this.plan});

  ActiveSubscription.fromJson(Map<String, dynamic> json) {
    id = JsonParser.asInt(json['id']);
    companyId = JsonParser.asInt(json['companyId']);
    planId = JsonParser.asInt(json['planId']);
    status = JsonParser.asString(json['status']);
    startDate = JsonParser.asString(json['startDate']);
    endDate = JsonParser.asString(json['endDate']);
    renewalDate = json['renewalDate'];
    billingCycle = JsonParser.asString(json['billingCycle']);
    amount = JsonParser.asString(json['amount']);
    paymentStatus = JsonParser.asString(json['paymentStatus']);
    lastPaymentDate = json['lastPaymentDate'];
    nextPaymentDate = json['nextPaymentDate'];
    autoRenew = JsonParser.asBool(json['autoRenew']);
    trialEndsAt = json['trialEndsAt'];
    cancelledAt = json['cancelledAt'];
    cancellationReason = json['cancellationReason'];
    createdAt = JsonParser.asString(json['createdAt']);
    updatedAt = JsonParser.asString(json['updatedAt']);
    plan = json['plan'] != null ? new Plan.fromJson(json['plan']) : null;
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
    features = json['features'].cast<String>();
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
