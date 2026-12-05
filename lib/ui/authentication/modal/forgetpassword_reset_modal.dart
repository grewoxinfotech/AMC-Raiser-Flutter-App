class ForgetPasswordResetModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;

  ForgetPasswordResetModal(
      {this.status, this.statusCode, this.module, this.message});

  ForgetPasswordResetModal.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    module = json['module'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    data['module'] = this.module;
    data['message'] = this.message;
    return data;
  }
}
