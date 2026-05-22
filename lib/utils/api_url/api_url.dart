class ApiUrl {


  static const String appBaseUrl = "https://lifeboostbd.com";
  static const String apiBase = "$appBaseUrl/api";

  static const String adminLogin = "$apiBase/admin/login";

  static const String getAllAdmins = "$apiBase/admin/all";
  static const String addAdmin = "$apiBase/admin/add";
  static const String deleteAdmin = "$apiBase/admin/delete";

  static const String adminUserBase = "$apiBase/admin/users";

  static const String customizeSecureOrder = "$apiBase/customize-secure-orders";
  static const String uddoktaOrder = "$apiBase/uddokta-orders";

  static const String getAllUsers = "$adminUserBase/all";

  static const String updateUserBalance = "$adminUserBase/update-balance";

  static const String changeUserStatus =
      "$apiBase/admin/users/change-status";
  static const String deleteUser = "$adminUserBase/delete";

  static const String adminBase = "$apiBase/admin";

  static const String allWithdraws = "$adminBase/withdraws/all";
  static const String updateWithdrawStatus = "$adminBase/withdraw/update-status";

  static const String allDeposits = "$adminBase/deposits/all";
  static const String updateDepositStatus = "$adminBase/deposit/update-status";



  static const String uddoktaApplications =
      "$apiBase/admin/uddokta/applications";

  static String uddoktaUpdateStatus(int id) =>
      "$apiBase/admin/uddokta/applications/$id/status";


  static const String allSecureOrders =
      "$apiBase/admin/secure-orders";

  static const String updateOrderStatus =
      "$apiBase/admin/secure-orders";

}