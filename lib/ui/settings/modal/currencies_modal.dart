import 'package:raiser_amc/core/utils/json_parser.dart';

class CurrenciesModal {
  String? status;
  int? statusCode;
  String? module;
  String? message;
  Data? data;

  CurrenciesModal(
      {this.status, this.statusCode, this.module, this.message, this.data});

  CurrenciesModal.fromJson(Map<String, dynamic> json) {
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
  Currencies? currencies;

  Data({this.currencies});

  Data.fromJson(Map<String, dynamic> json) {
    currencies = json['currencies'] != null
        ? new Currencies.fromJson(json['currencies'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.currencies != null) {
      data['currencies'] = this.currencies!.toJson();
    }
    return data;
  }
}

class Currencies {
  AED? aED;
  AED? aFN;
  AED? aLL;
  AED? aMD;
  AED? aNG;
  AED? aOA;
  AED? aRS;
  AED? aUD;
  AED? aWG;
  AED? aZN;
  AED? bAM;
  AED? bBD;
  AED? bDT;
  AED? bGN;
  AED? bHD;
  AED? bIF;
  AED? bMD;
  AED? bND;
  AED? bOB;
  AED? bRL;
  AED? bSD;
  AED? bTN;
  AED? bWP;
  AED? bYN;
  AED? bZD;
  AED? cAD;
  AED? cDF;
  AED? cHF;
  AED? cKD;
  AED? cLP;
  AED? cNY;
  AED? cOP;
  AED? cRC;
  AED? cUC;
  AED? cUP;
  AED? cVE;
  AED? cZK;
  AED? dJF;
  AED? dKK;
  AED? dOP;
  AED? dZD;
  AED? eGP;
  AED? eHP;
  AED? eRN;
  AED? eTB;
  AED? eUR;
  AED? fJD;
  AED? fKP;
  AED? fOK;
  AED? gBP;
  AED? gEL;
  AED? gGP;
  AED? gHS;
  AED? gIP;
  AED? gMD;
  AED? gNF;
  AED? gTQ;
  AED? gYD;
  AED? hKD;
  AED? hNL;
  AED? hRK;
  AED? hTG;
  AED? hUF;
  AED? iDR;
  AED? iLS;
  AED? iMP;
  AED? iNR;
  AED? iQD;
  AED? iRR;
  AED? iSK;
  AED? jEP;
  AED? jMD;
  AED? jOD;
  AED? jPY;
  AED? kES;
  AED? kGS;
  AED? kHR;
  AED? kID;
  AED? kMF;
  AED? kPW;
  AED? kRW;
  AED? kWD;
  AED? kYD;
  AED? kZT;
  AED? lAK;
  AED? lBP;
  AED? lKR;
  AED? lRD;
  AED? lSL;
  AED? lYD;
  AED? mAD;
  AED? mDL;
  AED? mGA;
  AED? mKD;
  AED? mMK;
  AED? mNT;
  AED? mOP;
  AED? mRU;
  AED? mUR;
  AED? mVR;
  AED? mWK;
  AED? mXN;
  AED? mYR;
  AED? mZN;
  AED? nAD;
  AED? nGN;
  AED? nIO;
  AED? nOK;
  AED? nPR;
  AED? nZD;
  AED? oMR;
  AED? pAB;
  AED? pEN;
  AED? pGK;
  AED? pHP;
  AED? pKR;
  AED? pLN;
  AED? pND;
  AED? pRB;
  AED? pYG;
  AED? qAR;
  AED? rON;
  AED? rSD;
  AED? rUB;
  AED? rWF;
  AED? sAR;
  AED? sBD;
  AED? sCR;
  AED? sDG;
  AED? sEK;
  AED? sGD;
  AED? sHP;
  AED? sLL;
  AED? sLS;
  AED? sOS;
  AED? sRD;
  AED? sSP;
  AED? sTN;
  AED? sVC;
  AED? sYP;
  AED? sZL;
  AED? tHB;
  AED? tJS;
  AED? tMT;
  AED? tND;
  AED? tOP;
  AED? tRY;
  AED? tTD;
  AED? tVD;
  AED? tWD;
  AED? tZS;
  AED? uAH;
  AED? uGX;
  AED? uSD;
  AED? uYU;
  AED? uZS;
  AED? vED;
  AED? vES;
  AED? vND;
  AED? vUV;
  AED? wST;
  AED? xAF;
  AED? xCD;
  AED? xOF;
  AED? xPF;
  AED? yER;
  AED? zAR;
  AED? zMW;
  AED? zWB;
  AED? zWL;
  AED? abkhazia;
  AED? artsakh;

  Currencies(
      {this.aED,
        this.aFN,
        this.aLL,
        this.aMD,
        this.aNG,
        this.aOA,
        this.aRS,
        this.aUD,
        this.aWG,
        this.aZN,
        this.bAM,
        this.bBD,
        this.bDT,
        this.bGN,
        this.bHD,
        this.bIF,
        this.bMD,
        this.bND,
        this.bOB,
        this.bRL,
        this.bSD,
        this.bTN,
        this.bWP,
        this.bYN,
        this.bZD,
        this.cAD,
        this.cDF,
        this.cHF,
        this.cKD,
        this.cLP,
        this.cNY,
        this.cOP,
        this.cRC,
        this.cUC,
        this.cUP,
        this.cVE,
        this.cZK,
        this.dJF,
        this.dKK,
        this.dOP,
        this.dZD,
        this.eGP,
        this.eHP,
        this.eRN,
        this.eTB,
        this.eUR,
        this.fJD,
        this.fKP,
        this.fOK,
        this.gBP,
        this.gEL,
        this.gGP,
        this.gHS,
        this.gIP,
        this.gMD,
        this.gNF,
        this.gTQ,
        this.gYD,
        this.hKD,
        this.hNL,
        this.hRK,
        this.hTG,
        this.hUF,
        this.iDR,
        this.iLS,
        this.iMP,
        this.iNR,
        this.iQD,
        this.iRR,
        this.iSK,
        this.jEP,
        this.jMD,
        this.jOD,
        this.jPY,
        this.kES,
        this.kGS,
        this.kHR,
        this.kID,
        this.kMF,
        this.kPW,
        this.kRW,
        this.kWD,
        this.kYD,
        this.kZT,
        this.lAK,
        this.lBP,
        this.lKR,
        this.lRD,
        this.lSL,
        this.lYD,
        this.mAD,
        this.mDL,
        this.mGA,
        this.mKD,
        this.mMK,
        this.mNT,
        this.mOP,
        this.mRU,
        this.mUR,
        this.mVR,
        this.mWK,
        this.mXN,
        this.mYR,
        this.mZN,
        this.nAD,
        this.nGN,
        this.nIO,
        this.nOK,
        this.nPR,
        this.nZD,
        this.oMR,
        this.pAB,
        this.pEN,
        this.pGK,
        this.pHP,
        this.pKR,
        this.pLN,
        this.pND,
        this.pRB,
        this.pYG,
        this.qAR,
        this.rON,
        this.rSD,
        this.rUB,
        this.rWF,
        this.sAR,
        this.sBD,
        this.sCR,
        this.sDG,
        this.sEK,
        this.sGD,
        this.sHP,
        this.sLL,
        this.sLS,
        this.sOS,
        this.sRD,
        this.sSP,
        this.sTN,
        this.sVC,
        this.sYP,
        this.sZL,
        this.tHB,
        this.tJS,
        this.tMT,
        this.tND,
        this.tOP,
        this.tRY,
        this.tTD,
        this.tVD,
        this.tWD,
        this.tZS,
        this.uAH,
        this.uGX,
        this.uSD,
        this.uYU,
        this.uZS,
        this.vED,
        this.vES,
        this.vND,
        this.vUV,
        this.wST,
        this.xAF,
        this.xCD,
        this.xOF,
        this.xPF,
        this.yER,
        this.zAR,
        this.zMW,
        this.zWB,
        this.zWL,
        this.abkhazia,
        this.artsakh});

  Currencies.fromJson(Map<String, dynamic> json) {
    aED = json['AED'] != null ? new AED.fromJson(json['AED']) : null;
    aFN = json['AFN'] != null ? new AED.fromJson(json['AFN']) : null;
    aLL = json['ALL'] != null ? new AED.fromJson(json['ALL']) : null;
    aMD = json['AMD'] != null ? new AED.fromJson(json['AMD']) : null;
    aNG = json['ANG'] != null ? new AED.fromJson(json['ANG']) : null;
    aOA = json['AOA'] != null ? new AED.fromJson(json['AOA']) : null;
    aRS = json['ARS'] != null ? new AED.fromJson(json['ARS']) : null;
    aUD = json['AUD'] != null ? new AED.fromJson(json['AUD']) : null;
    aWG = json['AWG'] != null ? new AED.fromJson(json['AWG']) : null;
    aZN = json['AZN'] != null ? new AED.fromJson(json['AZN']) : null;
    bAM = json['BAM'] != null ? new AED.fromJson(json['BAM']) : null;
    bBD = json['BBD'] != null ? new AED.fromJson(json['BBD']) : null;
    bDT = json['BDT'] != null ? new AED.fromJson(json['BDT']) : null;
    bGN = json['BGN'] != null ? new AED.fromJson(json['BGN']) : null;
    bHD = json['BHD'] != null ? new AED.fromJson(json['BHD']) : null;
    bIF = json['BIF'] != null ? new AED.fromJson(json['BIF']) : null;
    bMD = json['BMD'] != null ? new AED.fromJson(json['BMD']) : null;
    bND = json['BND'] != null ? new AED.fromJson(json['BND']) : null;
    bOB = json['BOB'] != null ? new AED.fromJson(json['BOB']) : null;
    bRL = json['BRL'] != null ? new AED.fromJson(json['BRL']) : null;
    bSD = json['BSD'] != null ? new AED.fromJson(json['BSD']) : null;
    bTN = json['BTN'] != null ? new AED.fromJson(json['BTN']) : null;
    bWP = json['BWP'] != null ? new AED.fromJson(json['BWP']) : null;
    bYN = json['BYN'] != null ? new AED.fromJson(json['BYN']) : null;
    bZD = json['BZD'] != null ? new AED.fromJson(json['BZD']) : null;
    cAD = json['CAD'] != null ? new AED.fromJson(json['CAD']) : null;
    cDF = json['CDF'] != null ? new AED.fromJson(json['CDF']) : null;
    cHF = json['CHF'] != null ? new AED.fromJson(json['CHF']) : null;
    cKD = json['CKD'] != null ? new AED.fromJson(json['CKD']) : null;
    cLP = json['CLP'] != null ? new AED.fromJson(json['CLP']) : null;
    cNY = json['CNY'] != null ? new AED.fromJson(json['CNY']) : null;
    cOP = json['COP'] != null ? new AED.fromJson(json['COP']) : null;
    cRC = json['CRC'] != null ? new AED.fromJson(json['CRC']) : null;
    cUC = json['CUC'] != null ? new AED.fromJson(json['CUC']) : null;
    cUP = json['CUP'] != null ? new AED.fromJson(json['CUP']) : null;
    cVE = json['CVE'] != null ? new AED.fromJson(json['CVE']) : null;
    cZK = json['CZK'] != null ? new AED.fromJson(json['CZK']) : null;
    dJF = json['DJF'] != null ? new AED.fromJson(json['DJF']) : null;
    dKK = json['DKK'] != null ? new AED.fromJson(json['DKK']) : null;
    dOP = json['DOP'] != null ? new AED.fromJson(json['DOP']) : null;
    dZD = json['DZD'] != null ? new AED.fromJson(json['DZD']) : null;
    eGP = json['EGP'] != null ? new AED.fromJson(json['EGP']) : null;
    eHP = json['EHP'] != null ? new AED.fromJson(json['EHP']) : null;
    eRN = json['ERN'] != null ? new AED.fromJson(json['ERN']) : null;
    eTB = json['ETB'] != null ? new AED.fromJson(json['ETB']) : null;
    eUR = json['EUR'] != null ? new AED.fromJson(json['EUR']) : null;
    fJD = json['FJD'] != null ? new AED.fromJson(json['FJD']) : null;
    fKP = json['FKP'] != null ? new AED.fromJson(json['FKP']) : null;
    fOK = json['FOK'] != null ? new AED.fromJson(json['FOK']) : null;
    gBP = json['GBP'] != null ? new AED.fromJson(json['GBP']) : null;
    gEL = json['GEL'] != null ? new AED.fromJson(json['GEL']) : null;
    gGP = json['GGP'] != null ? new AED.fromJson(json['GGP']) : null;
    gHS = json['GHS'] != null ? new AED.fromJson(json['GHS']) : null;
    gIP = json['GIP'] != null ? new AED.fromJson(json['GIP']) : null;
    gMD = json['GMD'] != null ? new AED.fromJson(json['GMD']) : null;
    gNF = json['GNF'] != null ? new AED.fromJson(json['GNF']) : null;
    gTQ = json['GTQ'] != null ? new AED.fromJson(json['GTQ']) : null;
    gYD = json['GYD'] != null ? new AED.fromJson(json['GYD']) : null;
    hKD = json['HKD'] != null ? new AED.fromJson(json['HKD']) : null;
    hNL = json['HNL'] != null ? new AED.fromJson(json['HNL']) : null;
    hRK = json['HRK'] != null ? new AED.fromJson(json['HRK']) : null;
    hTG = json['HTG'] != null ? new AED.fromJson(json['HTG']) : null;
    hUF = json['HUF'] != null ? new AED.fromJson(json['HUF']) : null;
    iDR = json['IDR'] != null ? new AED.fromJson(json['IDR']) : null;
    iLS = json['ILS'] != null ? new AED.fromJson(json['ILS']) : null;
    iMP = json['IMP'] != null ? new AED.fromJson(json['IMP']) : null;
    iNR = json['INR'] != null ? new AED.fromJson(json['INR']) : null;
    iQD = json['IQD'] != null ? new AED.fromJson(json['IQD']) : null;
    iRR = json['IRR'] != null ? new AED.fromJson(json['IRR']) : null;
    iSK = json['ISK'] != null ? new AED.fromJson(json['ISK']) : null;
    jEP = json['JEP'] != null ? new AED.fromJson(json['JEP']) : null;
    jMD = json['JMD'] != null ? new AED.fromJson(json['JMD']) : null;
    jOD = json['JOD'] != null ? new AED.fromJson(json['JOD']) : null;
    jPY = json['JPY'] != null ? new AED.fromJson(json['JPY']) : null;
    kES = json['KES'] != null ? new AED.fromJson(json['KES']) : null;
    kGS = json['KGS'] != null ? new AED.fromJson(json['KGS']) : null;
    kHR = json['KHR'] != null ? new AED.fromJson(json['KHR']) : null;
    kID = json['KID'] != null ? new AED.fromJson(json['KID']) : null;
    kMF = json['KMF'] != null ? new AED.fromJson(json['KMF']) : null;
    kPW = json['KPW'] != null ? new AED.fromJson(json['KPW']) : null;
    kRW = json['KRW'] != null ? new AED.fromJson(json['KRW']) : null;
    kWD = json['KWD'] != null ? new AED.fromJson(json['KWD']) : null;
    kYD = json['KYD'] != null ? new AED.fromJson(json['KYD']) : null;
    kZT = json['KZT'] != null ? new AED.fromJson(json['KZT']) : null;
    lAK = json['LAK'] != null ? new AED.fromJson(json['LAK']) : null;
    lBP = json['LBP'] != null ? new AED.fromJson(json['LBP']) : null;
    lKR = json['LKR'] != null ? new AED.fromJson(json['LKR']) : null;
    lRD = json['LRD'] != null ? new AED.fromJson(json['LRD']) : null;
    lSL = json['LSL'] != null ? new AED.fromJson(json['LSL']) : null;
    lYD = json['LYD'] != null ? new AED.fromJson(json['LYD']) : null;
    mAD = json['MAD'] != null ? new AED.fromJson(json['MAD']) : null;
    mDL = json['MDL'] != null ? new AED.fromJson(json['MDL']) : null;
    mGA = json['MGA'] != null ? new AED.fromJson(json['MGA']) : null;
    mKD = json['MKD'] != null ? new AED.fromJson(json['MKD']) : null;
    mMK = json['MMK'] != null ? new AED.fromJson(json['MMK']) : null;
    mNT = json['MNT'] != null ? new AED.fromJson(json['MNT']) : null;
    mOP = json['MOP'] != null ? new AED.fromJson(json['MOP']) : null;
    mRU = json['MRU'] != null ? new AED.fromJson(json['MRU']) : null;
    mUR = json['MUR'] != null ? new AED.fromJson(json['MUR']) : null;
    mVR = json['MVR'] != null ? new AED.fromJson(json['MVR']) : null;
    mWK = json['MWK'] != null ? new AED.fromJson(json['MWK']) : null;
    mXN = json['MXN'] != null ? new AED.fromJson(json['MXN']) : null;
    mYR = json['MYR'] != null ? new AED.fromJson(json['MYR']) : null;
    mZN = json['MZN'] != null ? new AED.fromJson(json['MZN']) : null;
    nAD = json['NAD'] != null ? new AED.fromJson(json['NAD']) : null;
    nGN = json['NGN'] != null ? new AED.fromJson(json['NGN']) : null;
    nIO = json['NIO'] != null ? new AED.fromJson(json['NIO']) : null;
    nOK = json['NOK'] != null ? new AED.fromJson(json['NOK']) : null;
    nPR = json['NPR'] != null ? new AED.fromJson(json['NPR']) : null;
    nZD = json['NZD'] != null ? new AED.fromJson(json['NZD']) : null;
    oMR = json['OMR'] != null ? new AED.fromJson(json['OMR']) : null;
    pAB = json['PAB'] != null ? new AED.fromJson(json['PAB']) : null;
    pEN = json['PEN'] != null ? new AED.fromJson(json['PEN']) : null;
    pGK = json['PGK'] != null ? new AED.fromJson(json['PGK']) : null;
    pHP = json['PHP'] != null ? new AED.fromJson(json['PHP']) : null;
    pKR = json['PKR'] != null ? new AED.fromJson(json['PKR']) : null;
    pLN = json['PLN'] != null ? new AED.fromJson(json['PLN']) : null;
    pND = json['PND'] != null ? new AED.fromJson(json['PND']) : null;
    pRB = json['PRB'] != null ? new AED.fromJson(json['PRB']) : null;
    pYG = json['PYG'] != null ? new AED.fromJson(json['PYG']) : null;
    qAR = json['QAR'] != null ? new AED.fromJson(json['QAR']) : null;
    rON = json['RON'] != null ? new AED.fromJson(json['RON']) : null;
    rSD = json['RSD'] != null ? new AED.fromJson(json['RSD']) : null;
    rUB = json['RUB'] != null ? new AED.fromJson(json['RUB']) : null;
    rWF = json['RWF'] != null ? new AED.fromJson(json['RWF']) : null;
    sAR = json['SAR'] != null ? new AED.fromJson(json['SAR']) : null;
    sBD = json['SBD'] != null ? new AED.fromJson(json['SBD']) : null;
    sCR = json['SCR'] != null ? new AED.fromJson(json['SCR']) : null;
    sDG = json['SDG'] != null ? new AED.fromJson(json['SDG']) : null;
    sEK = json['SEK'] != null ? new AED.fromJson(json['SEK']) : null;
    sGD = json['SGD'] != null ? new AED.fromJson(json['SGD']) : null;
    sHP = json['SHP'] != null ? new AED.fromJson(json['SHP']) : null;
    sLL = json['SLL'] != null ? new AED.fromJson(json['SLL']) : null;
    sLS = json['SLS'] != null ? new AED.fromJson(json['SLS']) : null;
    sOS = json['SOS'] != null ? new AED.fromJson(json['SOS']) : null;
    sRD = json['SRD'] != null ? new AED.fromJson(json['SRD']) : null;
    sSP = json['SSP'] != null ? new AED.fromJson(json['SSP']) : null;
    sTN = json['STN'] != null ? new AED.fromJson(json['STN']) : null;
    sVC = json['SVC'] != null ? new AED.fromJson(json['SVC']) : null;
    sYP = json['SYP'] != null ? new AED.fromJson(json['SYP']) : null;
    sZL = json['SZL'] != null ? new AED.fromJson(json['SZL']) : null;
    tHB = json['THB'] != null ? new AED.fromJson(json['THB']) : null;
    tJS = json['TJS'] != null ? new AED.fromJson(json['TJS']) : null;
    tMT = json['TMT'] != null ? new AED.fromJson(json['TMT']) : null;
    tND = json['TND'] != null ? new AED.fromJson(json['TND']) : null;
    tOP = json['TOP'] != null ? new AED.fromJson(json['TOP']) : null;
    tRY = json['TRY'] != null ? new AED.fromJson(json['TRY']) : null;
    tTD = json['TTD'] != null ? new AED.fromJson(json['TTD']) : null;
    tVD = json['TVD'] != null ? new AED.fromJson(json['TVD']) : null;
    tWD = json['TWD'] != null ? new AED.fromJson(json['TWD']) : null;
    tZS = json['TZS'] != null ? new AED.fromJson(json['TZS']) : null;
    uAH = json['UAH'] != null ? new AED.fromJson(json['UAH']) : null;
    uGX = json['UGX'] != null ? new AED.fromJson(json['UGX']) : null;
    uSD = json['USD'] != null ? new AED.fromJson(json['USD']) : null;
    uYU = json['UYU'] != null ? new AED.fromJson(json['UYU']) : null;
    uZS = json['UZS'] != null ? new AED.fromJson(json['UZS']) : null;
    vED = json['VED'] != null ? new AED.fromJson(json['VED']) : null;
    vES = json['VES'] != null ? new AED.fromJson(json['VES']) : null;
    vND = json['VND'] != null ? new AED.fromJson(json['VND']) : null;
    vUV = json['VUV'] != null ? new AED.fromJson(json['VUV']) : null;
    wST = json['WST'] != null ? new AED.fromJson(json['WST']) : null;
    xAF = json['XAF'] != null ? new AED.fromJson(json['XAF']) : null;
    xCD = json['XCD'] != null ? new AED.fromJson(json['XCD']) : null;
    xOF = json['XOF'] != null ? new AED.fromJson(json['XOF']) : null;
    xPF = json['XPF'] != null ? new AED.fromJson(json['XPF']) : null;
    yER = json['YER'] != null ? new AED.fromJson(json['YER']) : null;
    zAR = json['ZAR'] != null ? new AED.fromJson(json['ZAR']) : null;
    zMW = json['ZMW'] != null ? new AED.fromJson(json['ZMW']) : null;
    zWB = json['ZWB'] != null ? new AED.fromJson(json['ZWB']) : null;
    zWL = json['ZWL'] != null ? new AED.fromJson(json['ZWL']) : null;
    abkhazia =
    json['Abkhazia'] != null ? new AED.fromJson(json['Abkhazia']) : null;
    artsakh =
    json['Artsakh'] != null ? new AED.fromJson(json['Artsakh']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.aED != null) {
      data['AED'] = this.aED!.toJson();
    }
    if (this.aFN != null) {
      data['AFN'] = this.aFN!.toJson();
    }
    if (this.aLL != null) {
      data['ALL'] = this.aLL!.toJson();
    }
    if (this.aMD != null) {
      data['AMD'] = this.aMD!.toJson();
    }
    if (this.aNG != null) {
      data['ANG'] = this.aNG!.toJson();
    }
    if (this.aOA != null) {
      data['AOA'] = this.aOA!.toJson();
    }
    if (this.aRS != null) {
      data['ARS'] = this.aRS!.toJson();
    }
    if (this.aUD != null) {
      data['AUD'] = this.aUD!.toJson();
    }
    if (this.aWG != null) {
      data['AWG'] = this.aWG!.toJson();
    }
    if (this.aZN != null) {
      data['AZN'] = this.aZN!.toJson();
    }
    if (this.bAM != null) {
      data['BAM'] = this.bAM!.toJson();
    }
    if (this.bBD != null) {
      data['BBD'] = this.bBD!.toJson();
    }
    if (this.bDT != null) {
      data['BDT'] = this.bDT!.toJson();
    }
    if (this.bGN != null) {
      data['BGN'] = this.bGN!.toJson();
    }
    if (this.bHD != null) {
      data['BHD'] = this.bHD!.toJson();
    }
    if (this.bIF != null) {
      data['BIF'] = this.bIF!.toJson();
    }
    if (this.bMD != null) {
      data['BMD'] = this.bMD!.toJson();
    }
    if (this.bND != null) {
      data['BND'] = this.bND!.toJson();
    }
    if (this.bOB != null) {
      data['BOB'] = this.bOB!.toJson();
    }
    if (this.bRL != null) {
      data['BRL'] = this.bRL!.toJson();
    }
    if (this.bSD != null) {
      data['BSD'] = this.bSD!.toJson();
    }
    if (this.bTN != null) {
      data['BTN'] = this.bTN!.toJson();
    }
    if (this.bWP != null) {
      data['BWP'] = this.bWP!.toJson();
    }
    if (this.bYN != null) {
      data['BYN'] = this.bYN!.toJson();
    }
    if (this.bZD != null) {
      data['BZD'] = this.bZD!.toJson();
    }
    if (this.cAD != null) {
      data['CAD'] = this.cAD!.toJson();
    }
    if (this.cDF != null) {
      data['CDF'] = this.cDF!.toJson();
    }
    if (this.cHF != null) {
      data['CHF'] = this.cHF!.toJson();
    }
    if (this.cKD != null) {
      data['CKD'] = this.cKD!.toJson();
    }
    if (this.cLP != null) {
      data['CLP'] = this.cLP!.toJson();
    }
    if (this.cNY != null) {
      data['CNY'] = this.cNY!.toJson();
    }
    if (this.cOP != null) {
      data['COP'] = this.cOP!.toJson();
    }
    if (this.cRC != null) {
      data['CRC'] = this.cRC!.toJson();
    }
    if (this.cUC != null) {
      data['CUC'] = this.cUC!.toJson();
    }
    if (this.cUP != null) {
      data['CUP'] = this.cUP!.toJson();
    }
    if (this.cVE != null) {
      data['CVE'] = this.cVE!.toJson();
    }
    if (this.cZK != null) {
      data['CZK'] = this.cZK!.toJson();
    }
    if (this.dJF != null) {
      data['DJF'] = this.dJF!.toJson();
    }
    if (this.dKK != null) {
      data['DKK'] = this.dKK!.toJson();
    }
    if (this.dOP != null) {
      data['DOP'] = this.dOP!.toJson();
    }
    if (this.dZD != null) {
      data['DZD'] = this.dZD!.toJson();
    }
    if (this.eGP != null) {
      data['EGP'] = this.eGP!.toJson();
    }
    if (this.eHP != null) {
      data['EHP'] = this.eHP!.toJson();
    }
    if (this.eRN != null) {
      data['ERN'] = this.eRN!.toJson();
    }
    if (this.eTB != null) {
      data['ETB'] = this.eTB!.toJson();
    }
    if (this.eUR != null) {
      data['EUR'] = this.eUR!.toJson();
    }
    if (this.fJD != null) {
      data['FJD'] = this.fJD!.toJson();
    }
    if (this.fKP != null) {
      data['FKP'] = this.fKP!.toJson();
    }
    if (this.fOK != null) {
      data['FOK'] = this.fOK!.toJson();
    }
    if (this.gBP != null) {
      data['GBP'] = this.gBP!.toJson();
    }
    if (this.gEL != null) {
      data['GEL'] = this.gEL!.toJson();
    }
    if (this.gGP != null) {
      data['GGP'] = this.gGP!.toJson();
    }
    if (this.gHS != null) {
      data['GHS'] = this.gHS!.toJson();
    }
    if (this.gIP != null) {
      data['GIP'] = this.gIP!.toJson();
    }
    if (this.gMD != null) {
      data['GMD'] = this.gMD!.toJson();
    }
    if (this.gNF != null) {
      data['GNF'] = this.gNF!.toJson();
    }
    if (this.gTQ != null) {
      data['GTQ'] = this.gTQ!.toJson();
    }
    if (this.gYD != null) {
      data['GYD'] = this.gYD!.toJson();
    }
    if (this.hKD != null) {
      data['HKD'] = this.hKD!.toJson();
    }
    if (this.hNL != null) {
      data['HNL'] = this.hNL!.toJson();
    }
    if (this.hRK != null) {
      data['HRK'] = this.hRK!.toJson();
    }
    if (this.hTG != null) {
      data['HTG'] = this.hTG!.toJson();
    }
    if (this.hUF != null) {
      data['HUF'] = this.hUF!.toJson();
    }
    if (this.iDR != null) {
      data['IDR'] = this.iDR!.toJson();
    }
    if (this.iLS != null) {
      data['ILS'] = this.iLS!.toJson();
    }
    if (this.iMP != null) {
      data['IMP'] = this.iMP!.toJson();
    }
    if (this.iNR != null) {
      data['INR'] = this.iNR!.toJson();
    }
    if (this.iQD != null) {
      data['IQD'] = this.iQD!.toJson();
    }
    if (this.iRR != null) {
      data['IRR'] = this.iRR!.toJson();
    }
    if (this.iSK != null) {
      data['ISK'] = this.iSK!.toJson();
    }
    if (this.jEP != null) {
      data['JEP'] = this.jEP!.toJson();
    }
    if (this.jMD != null) {
      data['JMD'] = this.jMD!.toJson();
    }
    if (this.jOD != null) {
      data['JOD'] = this.jOD!.toJson();
    }
    if (this.jPY != null) {
      data['JPY'] = this.jPY!.toJson();
    }
    if (this.kES != null) {
      data['KES'] = this.kES!.toJson();
    }
    if (this.kGS != null) {
      data['KGS'] = this.kGS!.toJson();
    }
    if (this.kHR != null) {
      data['KHR'] = this.kHR!.toJson();
    }
    if (this.kID != null) {
      data['KID'] = this.kID!.toJson();
    }
    if (this.kMF != null) {
      data['KMF'] = this.kMF!.toJson();
    }
    if (this.kPW != null) {
      data['KPW'] = this.kPW!.toJson();
    }
    if (this.kRW != null) {
      data['KRW'] = this.kRW!.toJson();
    }
    if (this.kWD != null) {
      data['KWD'] = this.kWD!.toJson();
    }
    if (this.kYD != null) {
      data['KYD'] = this.kYD!.toJson();
    }
    if (this.kZT != null) {
      data['KZT'] = this.kZT!.toJson();
    }
    if (this.lAK != null) {
      data['LAK'] = this.lAK!.toJson();
    }
    if (this.lBP != null) {
      data['LBP'] = this.lBP!.toJson();
    }
    if (this.lKR != null) {
      data['LKR'] = this.lKR!.toJson();
    }
    if (this.lRD != null) {
      data['LRD'] = this.lRD!.toJson();
    }
    if (this.lSL != null) {
      data['LSL'] = this.lSL!.toJson();
    }
    if (this.lYD != null) {
      data['LYD'] = this.lYD!.toJson();
    }
    if (this.mAD != null) {
      data['MAD'] = this.mAD!.toJson();
    }
    if (this.mDL != null) {
      data['MDL'] = this.mDL!.toJson();
    }
    if (this.mGA != null) {
      data['MGA'] = this.mGA!.toJson();
    }
    if (this.mKD != null) {
      data['MKD'] = this.mKD!.toJson();
    }
    if (this.mMK != null) {
      data['MMK'] = this.mMK!.toJson();
    }
    if (this.mNT != null) {
      data['MNT'] = this.mNT!.toJson();
    }
    if (this.mOP != null) {
      data['MOP'] = this.mOP!.toJson();
    }
    if (this.mRU != null) {
      data['MRU'] = this.mRU!.toJson();
    }
    if (this.mUR != null) {
      data['MUR'] = this.mUR!.toJson();
    }
    if (this.mVR != null) {
      data['MVR'] = this.mVR!.toJson();
    }
    if (this.mWK != null) {
      data['MWK'] = this.mWK!.toJson();
    }
    if (this.mXN != null) {
      data['MXN'] = this.mXN!.toJson();
    }
    if (this.mYR != null) {
      data['MYR'] = this.mYR!.toJson();
    }
    if (this.mZN != null) {
      data['MZN'] = this.mZN!.toJson();
    }
    if (this.nAD != null) {
      data['NAD'] = this.nAD!.toJson();
    }
    if (this.nGN != null) {
      data['NGN'] = this.nGN!.toJson();
    }
    if (this.nIO != null) {
      data['NIO'] = this.nIO!.toJson();
    }
    if (this.nOK != null) {
      data['NOK'] = this.nOK!.toJson();
    }
    if (this.nPR != null) {
      data['NPR'] = this.nPR!.toJson();
    }
    if (this.nZD != null) {
      data['NZD'] = this.nZD!.toJson();
    }
    if (this.oMR != null) {
      data['OMR'] = this.oMR!.toJson();
    }
    if (this.pAB != null) {
      data['PAB'] = this.pAB!.toJson();
    }
    if (this.pEN != null) {
      data['PEN'] = this.pEN!.toJson();
    }
    if (this.pGK != null) {
      data['PGK'] = this.pGK!.toJson();
    }
    if (this.pHP != null) {
      data['PHP'] = this.pHP!.toJson();
    }
    if (this.pKR != null) {
      data['PKR'] = this.pKR!.toJson();
    }
    if (this.pLN != null) {
      data['PLN'] = this.pLN!.toJson();
    }
    if (this.pND != null) {
      data['PND'] = this.pND!.toJson();
    }
    if (this.pRB != null) {
      data['PRB'] = this.pRB!.toJson();
    }
    if (this.pYG != null) {
      data['PYG'] = this.pYG!.toJson();
    }
    if (this.qAR != null) {
      data['QAR'] = this.qAR!.toJson();
    }
    if (this.rON != null) {
      data['RON'] = this.rON!.toJson();
    }
    if (this.rSD != null) {
      data['RSD'] = this.rSD!.toJson();
    }
    if (this.rUB != null) {
      data['RUB'] = this.rUB!.toJson();
    }
    if (this.rWF != null) {
      data['RWF'] = this.rWF!.toJson();
    }
    if (this.sAR != null) {
      data['SAR'] = this.sAR!.toJson();
    }
    if (this.sBD != null) {
      data['SBD'] = this.sBD!.toJson();
    }
    if (this.sCR != null) {
      data['SCR'] = this.sCR!.toJson();
    }
    if (this.sDG != null) {
      data['SDG'] = this.sDG!.toJson();
    }
    if (this.sEK != null) {
      data['SEK'] = this.sEK!.toJson();
    }
    if (this.sGD != null) {
      data['SGD'] = this.sGD!.toJson();
    }
    if (this.sHP != null) {
      data['SHP'] = this.sHP!.toJson();
    }
    if (this.sLL != null) {
      data['SLL'] = this.sLL!.toJson();
    }
    if (this.sLS != null) {
      data['SLS'] = this.sLS!.toJson();
    }
    if (this.sOS != null) {
      data['SOS'] = this.sOS!.toJson();
    }
    if (this.sRD != null) {
      data['SRD'] = this.sRD!.toJson();
    }
    if (this.sSP != null) {
      data['SSP'] = this.sSP!.toJson();
    }
    if (this.sTN != null) {
      data['STN'] = this.sTN!.toJson();
    }
    if (this.sVC != null) {
      data['SVC'] = this.sVC!.toJson();
    }
    if (this.sYP != null) {
      data['SYP'] = this.sYP!.toJson();
    }
    if (this.sZL != null) {
      data['SZL'] = this.sZL!.toJson();
    }
    if (this.tHB != null) {
      data['THB'] = this.tHB!.toJson();
    }
    if (this.tJS != null) {
      data['TJS'] = this.tJS!.toJson();
    }
    if (this.tMT != null) {
      data['TMT'] = this.tMT!.toJson();
    }
    if (this.tND != null) {
      data['TND'] = this.tND!.toJson();
    }
    if (this.tOP != null) {
      data['TOP'] = this.tOP!.toJson();
    }
    if (this.tRY != null) {
      data['TRY'] = this.tRY!.toJson();
    }
    if (this.tTD != null) {
      data['TTD'] = this.tTD!.toJson();
    }
    if (this.tVD != null) {
      data['TVD'] = this.tVD!.toJson();
    }
    if (this.tWD != null) {
      data['TWD'] = this.tWD!.toJson();
    }
    if (this.tZS != null) {
      data['TZS'] = this.tZS!.toJson();
    }
    if (this.uAH != null) {
      data['UAH'] = this.uAH!.toJson();
    }
    if (this.uGX != null) {
      data['UGX'] = this.uGX!.toJson();
    }
    if (this.uSD != null) {
      data['USD'] = this.uSD!.toJson();
    }
    if (this.uYU != null) {
      data['UYU'] = this.uYU!.toJson();
    }
    if (this.uZS != null) {
      data['UZS'] = this.uZS!.toJson();
    }
    if (this.vED != null) {
      data['VED'] = this.vED!.toJson();
    }
    if (this.vES != null) {
      data['VES'] = this.vES!.toJson();
    }
    if (this.vND != null) {
      data['VND'] = this.vND!.toJson();
    }
    if (this.vUV != null) {
      data['VUV'] = this.vUV!.toJson();
    }
    if (this.wST != null) {
      data['WST'] = this.wST!.toJson();
    }
    if (this.xAF != null) {
      data['XAF'] = this.xAF!.toJson();
    }
    if (this.xCD != null) {
      data['XCD'] = this.xCD!.toJson();
    }
    if (this.xOF != null) {
      data['XOF'] = this.xOF!.toJson();
    }
    if (this.xPF != null) {
      data['XPF'] = this.xPF!.toJson();
    }
    if (this.yER != null) {
      data['YER'] = this.yER!.toJson();
    }
    if (this.zAR != null) {
      data['ZAR'] = this.zAR!.toJson();
    }
    if (this.zMW != null) {
      data['ZMW'] = this.zMW!.toJson();
    }
    if (this.zWB != null) {
      data['ZWB'] = this.zWB!.toJson();
    }
    if (this.zWL != null) {
      data['ZWL'] = this.zWL!.toJson();
    }
    if (this.abkhazia != null) {
      data['Abkhazia'] = this.abkhazia!.toJson();
    }
    if (this.artsakh != null) {
      data['Artsakh'] = this.artsakh!.toJson();
    }
    return data;
  }
}

class AED {
  String? code;
  String? name;
  String? symbol;
  String? symbolNative;
  bool? isDefault;

  AED({this.code, this.name, this.symbol, this.symbolNative, this.isDefault});

  AED.fromJson(Map<String, dynamic> json) {
    code = JsonParser.asString(json['code']);
    name = JsonParser.asString(json['name']);
    symbol = JsonParser.asString(json['symbol']);
    symbolNative = JsonParser.asString(json['symbolNative']);
    isDefault = JsonParser.asBool(json['isDefault']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['name'] = this.name;
    data['symbol'] = this.symbol;
    data['symbolNative'] = this.symbolNative;
    data['isDefault'] = this.isDefault;
    return data;
  }
}
