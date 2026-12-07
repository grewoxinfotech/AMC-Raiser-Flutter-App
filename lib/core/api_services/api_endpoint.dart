class ApiEndpoint {
  // Localhost
  // static String BASEURL = "http://192.168.1.6:5000/api/v1/";

  // Live Server
  static String BASEURL = "https://amcapi.raiser.in/api/v1/";


  // Authentication Module API
  static String login = "${BASEURL}auth/login";
  static String logout = "${BASEURL}auth/logout";
  static String loginOtp = "${BASEURL}auth/send-otp";
  static String verifyOtp = "${BASEURL}auth/verify-otp";

  static String otpRegister = "${BASEURL}auth/signup-otp";
  static String signupOtpVerified = "${BASEURL}auth/verify-signup-otp";
  static String register = "${BASEURL}auth/register";

  static String forgatPassword = "${BASEURL}auth/forgot-password-otp";
  static String virifyResetOtp = "${BASEURL}auth/verify-reset-otp";
  static String resetPassword = "${BASEURL}auth/reset-password-otp";
  static String refreshToken = "${BASEURL}auth/refresh-token";

  // Home Module API
  static String home = "${BASEURL}companies/stats/me";
  static String TechnicianHome = "${BASEURL}dashboard/stats";
  static String clientHome = "${BASEURL}dashboard/stats";
  // Client Module API
  static String clients = "${BASEURL}companies/users";
  static String addClients = "${BASEURL}companies/users/create";
  static String detailClients = "${BASEURL}companies/users";
  static String editClients = "${BASEURL}companies/users/";
  static String deleteClients = "${BASEURL}companies/users/";
  static String clientOverview = "${BASEURL}companies/users/clients";

  // Equipment Module API
  static String equipmentList = "${BASEURL}equipment";
  static String createEquipment = "${BASEURL}equipment";
  static String deleteEquipment = "${BASEURL}equipment";
  static String equipmentDetails = "${BASEURL}equipment";
  static String updateEquipment = "${BASEURL}equipment";
  static String overviewEquipment = "${BASEURL}equipment";

  // AMC Contracts Module API
  static String amcContractsList = "${BASEURL}amcs";
  static String createAmc = "${BASEURL}amcs";
  static String amcDetails = "${BASEURL}amcs";
  static String updateAmc = "${BASEURL}amcs";
  static String deleteAmc = "${BASEURL}amcs";
  static String amcOverview = "${BASEURL}amcs";

  // Technicians Module API
  static String techniciansList = "${BASEURL}companies/users/list";
  static String createTechnician = "${BASEURL}companies/users/create";
  static String technicianDetails = "${BASEURL}companies/users";
  static String updateTechnician = "${BASEURL}companies/users";
  static String deleteTechnician = "${BASEURL}companies/users";
  static String technicianOverview = "${BASEURL}companies/users/technicians";

  // Services Module API
  static String serviceVisitsList = "${BASEURL}service-visits";
  static String createServiceVisits = "${BASEURL}service-visits";
  static String detailsServiceVisits = "${BASEURL}service-visits";
  static String updateServiceVisits = "${BASEURL}service-visits";
  static String completeServiceVisits = "${BASEURL}service-visits";
  static String statusServiceVisits = "${BASEURL}service-visits";

  // Complaints Module API
  static String complaintsList = "${BASEURL}complaints";
  static String createComplaints = "${BASEURL}complaints";
  static String detailsComplaints = "${BASEURL}complaints";
  static String updateComplaints = "${BASEURL}complaints";
  static String deleteComplaints = "${BASEURL}complaints";
  static String statusComplaints = "${BASEURL}complaints";
  static String technicianAssigned = "${BASEURL}complaints";

  // Invoices Module API
  static String invoiceList = "${BASEURL}invoices";
  static String createInvoice = "${BASEURL}invoices";
  static String invoiceDetails = "${BASEURL}invoices";
  static String updateInvoice = "${BASEURL}invoices";
  static String recordPayment = "${BASEURL}payments";

  // Payment Module API
  static String paymentList = "${BASEURL}payments";
  static String createPayment = "${BASEURL}payments";
  static String updatePayment = "${BASEURL}payments";

  // Quotation Module API
  static String quotationsList = "${BASEURL}quotations";
  static String createQuotations = "${BASEURL}quotations";
  static String quotationsDetails = "${BASEURL}quotations";
  static String UpdateQuotations = "${BASEURL}quotations";
  static String convertedInvoice = "${BASEURL}quotations";
  static String unConvertedInvoice = "${BASEURL}quotations";
  static String deleteQuotations = "${BASEURL}quotations";

  // Subscriptions Module API
  static String subscriptions =  "${BASEURL}subscriptions";
  static String autoRenew =  "${BASEURL}subscriptions";
  static String planLists =  "${BASEURL}plans/active";
  static String createOrder = "${BASEURL}subscriptions/razorpay/create-order";
  static String verifyPayment = "${BASEURL}subscriptions/razorpay/verify-payment";

  // Settings Module API
  static String settings = "${BASEURL}settings";
  static String currencies = "${BASEURL}settings/currencies";
  static String updateSettings = "${BASEURL}settings";

  // Profiles Module API
  static String profile = "${BASEURL}companies/me";
  static String updateProfile = "${BASEURL}auth/profile";
  static String updateCompanyProfile = "${BASEURL}companies/me";
  static String passwordChange = "${BASEURL}auth/change-password";
  static String technicianProfile = "${BASEURL}auth/profile";


  //Notifications Module API
  static String notificationList = "${BASEURL}notifications";
  static String readNotification = "${BASEURL}notifications";
  static String readAllNotification = "${BASEURL}notifications/read-all";
  static String registerFcmToken = "${BASEURL}notifications/register-token";
  static String removeFcmToken = "${BASEURL}notifications/remove-token";

}
