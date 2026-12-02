class ApiEndpoint {
  // Localhost
  // static String BASEURL = "http://192.168.1.6:5000/api/v1/";

  // Live Server
  static String BASEURL = "https://amcapi.raiser.in/api/v1/";

  static String login = "${BASEURL}auth/login";
  static String logout = "${BASEURL}auth/logout";
  static String loginOtp = "${BASEURL}auth/send-otp";
  static String verifyOtp = "${BASEURL}auth/verify-otp";
  static String register = "${BASEURL}auth/signup-otp";

  // Home Module API
  static String home = "${BASEURL}companies/stats/me";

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


  // Settings Module API
  static String settings = "${BASEURL}settings";


}
