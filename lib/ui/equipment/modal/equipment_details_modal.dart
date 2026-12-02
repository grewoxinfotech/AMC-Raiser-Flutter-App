class EquipmentDetailsModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  EquipmentDetailsModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  EquipmentDetailsModal.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    module = json['module'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['statusCode'] = statusCode;
    data['module'] = module;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? name;
  String? itemType;
  String? category;
  String? brand;
  String? modelNumber;
  String? serialNumber;
  String? capacity;
  String? location;
  String? mapUrl;
  String? description;
  String? installationDate;
  String? warrantyExpiry;
  String? price;
  String? hsnCode;
  String? taxRate;
  int? clientId;
  String? createdAt;
  String? updatedAt;
  int? companyId;
  Company? company;
  Client? client;
  List<dynamic>? amcs;

  Data(
      {this.id,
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
        this.company,
        this.client,
        this.amcs});

  Data.fromJson(Map<String, dynamic> json) {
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
    company =
        json['company'] != null ? Company.fromJson(json['company']) : null;
    client =
        json['client'] != null ? Client.fromJson(json['client']) : null;
    if (json['amcs'] != null) {
      amcs = <dynamic>[];
      json['amcs'].forEach((v) {
        amcs!.add(v);
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['itemType'] = itemType;
    data['category'] = category;
    data['brand'] = brand;
    data['modelNumber'] = modelNumber;
    data['serialNumber'] = serialNumber;
    data['capacity'] = capacity;
    data['location'] = location;
    data['mapUrl'] = mapUrl;
    data['description'] = description;
    data['installationDate'] = installationDate;
    data['warrantyExpiry'] = warrantyExpiry;
    data['price'] = price;
    data['hsnCode'] = hsnCode;
    data['taxRate'] = taxRate;
    data['clientId'] = clientId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['companyId'] = companyId;
    if (company != null) {
      data['company'] = company!.toJson();
    }
    if (client != null) {
      data['client'] = client!.toJson();
    }
    if (amcs != null) {
      data['amcs'] = amcs;
    }
    return data;
  }
}

class Company {
  int? id;
  String? name;

  Company({this.id, this.name});

  Company.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class Client {
  int? id;
  String? name;
  String? businessName;
  String? phone;
  String? alternatePhone;
  String? email;
  String? street;
  String? landmark;
  String? city;
  String? state;
  String? postalCode;
  String? country;
  String? mapUrl;

  Client(
      {this.id,
        this.name,
        this.businessName,
        this.phone,
        this.alternatePhone,
        this.email,
        this.street,
        this.landmark,
        this.city,
        this.state,
        this.postalCode,
        this.country,
        this.mapUrl});

  Client.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    businessName = json['businessName']?.toString();
    phone = json['phone']?.toString();
    alternatePhone = json['alternatePhone']?.toString();
    email = json['email'];
    street = json['street'];
    landmark = json['landmark']?.toString();
    city = json['city'];
    state = json['state'];
    postalCode = json['postalCode']?.toString();
    country = json['country'];
    mapUrl = json['mapUrl']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['businessName'] = businessName;
    data['phone'] = phone;
    data['alternatePhone'] = alternatePhone;
    data['email'] = email;
    data['street'] = street;
    data['landmark'] = landmark;
    data['city'] = city;
    data['state'] = state;
    data['postalCode'] = postalCode;
    data['country'] = country;
    data['mapUrl'] = mapUrl;
    return data;
  }
}
