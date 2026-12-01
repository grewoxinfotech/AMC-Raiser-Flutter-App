class ApiEndpoint {
  // Localhost
  static String BASEURL = "http://192.168.1.6:5000/api/v1/";

  // Live Server
  // static String BASEURL = "https://fabfood.fableadtech.in/api/";

  static String login = "${BASEURL}auth/login";
  static String logout = "${BASEURL}auth/logout";
  static String loginOtp = "${BASEURL}auth/send-otp";
  static String verifyOtp = "${BASEURL}auth/verify-otp";
  static String register = "${BASEURL}auth/signup-otp";

  // Home Module API
  static String home = "${BASEURL}companies/stats/me";
}
