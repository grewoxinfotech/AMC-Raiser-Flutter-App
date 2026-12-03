import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_details_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_overview_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/create_amc_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/delete_amc_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/update_amc_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/login_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/login_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/logout_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/verify_otp_modal.dart';
import 'package:raiser_amc/ui/clients/modal/add_client_modal.dart';
import 'package:raiser_amc/ui/clients/modal/client_details_modal.dart';
import 'package:raiser_amc/ui/clients/modal/client_overview_modal.dart';
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart';
import 'package:raiser_amc/ui/clients/modal/delete_client_modal.dart';
import 'package:raiser_amc/ui/clients/modal/update_client_modal.dart';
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
import 'package:raiser_amc/ui/home_screen/modal/home_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/invoice_list_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/create_service_visits_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/details_service_visits_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/service_visits_list_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/update_service_visits_modal.dart';
import 'package:raiser_amc/ui/settings/modal/setting_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/create_technician_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/delete_technicians_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians__list_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians_details_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians_overview_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/update_technician_modal.dart';

LoginModal? loginModal;
LogoutModal? logoutModal;
LoginOtpModal? loginOtpModal;
VerifyOtpModal? verifyOtpModal;


/// Home Module
HomeModal? homeModal;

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

/// Settings Module
SettingModal? settingModal;


