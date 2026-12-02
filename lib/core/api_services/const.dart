import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart';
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
import 'package:raiser_amc/ui/equipment/modal/create_equipment_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/delete_equipment_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_details_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_list_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_overview_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/update_equipment_modal.dart';
import 'package:raiser_amc/ui/home_screen/modal/home_modal.dart';
import 'package:raiser_amc/ui/settings/modal/setting_modal.dart';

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

/// Settings Module
SettingModal? settingModal;


