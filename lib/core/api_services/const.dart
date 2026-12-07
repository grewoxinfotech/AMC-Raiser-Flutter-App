import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_details_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_overview_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/create_amc_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/delete_amc_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/update_amc_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/forget_password_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/forgetpassword_reset_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/login_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/login_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/logout_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/register_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/signup_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/signup_otp_varified_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/verify_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/verify_reset_otp_modal.dart';
import 'package:raiser_amc/ui/clients/modal/add_client_modal.dart';
import 'package:raiser_amc/ui/clients/modal/client_details_modal.dart';
import 'package:raiser_amc/ui/clients/modal/client_overview_modal.dart';
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart';
import 'package:raiser_amc/ui/clients/modal/delete_client_modal.dart';
import 'package:raiser_amc/ui/clients/modal/update_client_modal.dart';
import 'package:raiser_amc/ui/company_profile/modal/password_change_modal.dart';
import 'package:raiser_amc/ui/company_profile/modal/profile_modal.dart';
import 'package:raiser_amc/ui/company_profile/modal/technician_profile_modal.dart';
import 'package:raiser_amc/ui/company_profile/modal/update_company_profiles_modal.dart';
import 'package:raiser_amc/ui/company_profile/modal/update_profiles_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/complaints_list_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/create_complaints_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/delete_complaints_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/details_complaints_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/technician_assigned_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/update_complaints_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/create_equipment_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/delete_equipment_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_details_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_list_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_overview_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/update_equipment_modal.dart';
import 'package:raiser_amc/ui/home_screen/modal/client_home_modal.dart';
import 'package:raiser_amc/ui/home_screen/modal/home_modal.dart';
import 'package:raiser_amc/ui/home_screen/modal/technician_home_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/create_invoice_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/invoice_details_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/invoice_list_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/payment_record_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/update_invoice_modal.dart';
import 'package:raiser_amc/ui/notification/modal/notifications_modal.dart';
import 'package:raiser_amc/ui/notification/modal/notifications_read_modal.dart';
import 'package:raiser_amc/ui/notification/modal/read_allnotification_modal.dart';
import 'package:raiser_amc/ui/payment/modal/create_payment_modal.dart';
import 'package:raiser_amc/ui/payment/modal/payment_list_modal.dart';
import 'package:raiser_amc/ui/payment/modal/update_payment_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/converted_invoice_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/create_quotation_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/delete_quotations_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/quotation_details_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/quotation_list_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/unconverted_invoice_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/update_quotation_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/create_service_visits_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/details_service_visits_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/service_visits_list_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/update_service_visits_modal.dart';
import 'package:raiser_amc/ui/settings/modal/currencies_modal.dart';
import 'package:raiser_amc/ui/settings/modal/setting_modal.dart';
import 'package:raiser_amc/ui/settings/modal/update_settings_modal.dart';
import 'package:raiser_amc/ui/subscriptions/modal/auto_renew_modal.dart';
import 'package:raiser_amc/ui/subscriptions/modal/create_order_modal.dart';
import 'package:raiser_amc/ui/subscriptions/modal/payment_verify_modal.dart';
import 'package:raiser_amc/ui/subscriptions/modal/plans_list_modal.dart';
import 'package:raiser_amc/ui/subscriptions/modal/subscriptions_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/create_technician_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/delete_technicians_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians__list_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians_details_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians_overview_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/update_technician_modal.dart';

/// Authentication Module
LoginModal? loginModal;
LogoutModal? logoutModal;
LoginOtpModal? loginOtpModal;
VerifyOtpModal? verifyOtpModal;

SignupOtpModal? signupOtpModal;
SignupOtpVarifiedModal? signupOtpVarifiedModal;
RegisterModal? registerModal;

ForgetPasswordModal?forgetPasswordModal;
VerifyResetOtpModal? verifyResetOtpModal;
ForgetPasswordResetModal? forgetPasswordResetModal;

/// Home Module
HomeModal? homeModal;
TechnicianHomeModal? technicianHomeModal;
ClientHomeModal? clientHomeModal;

/// Client Module
ClientsListModal? clientsListModal;
AddClientsModal? addClientsModal;
ClientDetailsModal? clientDetailsModal;
UpdateClientModal? updateClientModal;
DeleteClientModal? deleteClientModal;
ClientOverviewModal? clientOverviewModal;

/// Equipment Module
EquipmentListModal? equipmentListModal;
CreateEquipmentModal? createEquipmentModal;
DeleteEquipmentModal? deleteEquipmentModal;
EquipmentDetailsModal? equipmentDetailsModal;
UpdateEquipmentModal? updateEquipmentModal;
EquipmentOverviewModal? equipmentOverviewModal;

/// AMC Contracts Module
AmcContractsModal? amcContractsModal;
CreateAmcModal? createAmcModal;
AmcDetailsModal? amcDetailsModal;
UpdateAmcModal? updateAmcModal;
DeleteAmcModal? deleteAmcModal;
AmcOverviewModal? amcOverviewModal;

/// Technicians Module
TechniciansListModal? techniciansListModal;
CreateTechniciansModal? createTechniciansModal;
TechniciansDetailsModal? techniciansDetailsModal;
UpdateTechniciansModal? updateTechniciansModal;
DeleteTechniciansModal? deleteTechniciansModal;
TechniciansOverviewModal? techniciansOverviewModal;

/// Services Module
ServiceVisitsListModal? serviceVisitsListModal;
CreateServiceVisitsModal? createServiceVisitsModal;
DetailsServiceVisitsModal? detailsServiceVisitsModal;
UpdateServiceVisitsModal?updateServiceVisitsModal;

/// Complaints Module
ComplaintsListModal? complaintsListModal;
CreateComplaintsModal? createComplaintsModal;
DetailsComplaintsModal? detailsComplaintsModal;
UpdateComplaintsModal? updateComplaintsModal;
DeleteComplaintsModal? deleteComplaintsModal;
TechnicianAssignedModal? technicianAssignedModal;

/// Invoices Module
InvoiceListModal?invoiceListModal;
CreateInvoiceModal? createInvoiceModal;
InvoiceDetailsModal? invoiceDetailsModal;
UpdateInvoiceModal? updateInvoiceModal;
PaymentRecordModal? paymentRecordModal;

/// Payment Module
PaymentListModal? paymentListModal;
CreatePaymentModal? createPaymentModal;
UpdatePaymentModal? updatePaymentModal;

/// Quotation Module
QuotationListModal? quotationListModal;
CreateQuotationModal? createQuotationModal;
QuotationDetailsModal? quotationDetailsModal;
UpdateQuotationModal? updateQuotationModal;
ConvertedInvoiceModal? convertedInvoiceModal;
UnConvertedInvoiceModal? unConvertedInvoiceModal;
DeleteQuotationsModal? deleteQuotationsModal;

/// Subscriptions Module
SubscriptionsModal? subscriptionsModal;
AutoRenewModal? autoRenewModal;
PlansListModal? plansListModal;
CreateOrderModal? createOrderModal;
PaymentVerifyModal? paymentVerifyModal;

/// Settings Module
SettingModal? settingModal;
CurrenciesModal? currenciesModal;
UpdateSettingsModal? updateSettingsModal;

/// Profile Module
ProfilesModal? profilesModal;
UpdateProfilesModal? updateProfilesModal;
UpdateCompanyProfilesModal? updateCompanyProfilesModal;
PasswordChangeModal? passwordChangeModal;
TechnicianProfileModal? technicianProfileModal;

/// Notification Module
NotificationsModal? notificationsModal;
NotificationsReadModal? notificationsReadModal;
ReadAllNotificationModal? readAllNotificationModal;