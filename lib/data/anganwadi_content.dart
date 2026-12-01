// Andhra Pradesh Anganwadi food for pregnant women and breastfeeding mothers,
// as written in ONE government order. DRAFT: not yet checked by a qualified
// person, and the order may have changed or been extended since 2019.
//
// Source: Government of Andhra Pradesh, Department for Women, Children,
// Differently Abled and Senior Citizens (Prog.I), G.O.Ms.No.16 dated
// 26-11-2019, "Y.S.R. Sampurna Poshana". Annexure I lists the mandals
// (district names as written in 2019, before districts were reorganised in
// 2022) and Annexure II the approved food model. Read on 13 Nov 2026 from
// https://static.vikaspedia.in/mediastorage/document/2019WCDW_MS16.PDF
// The facts below are restated; the order's text is not copied.
//
// Never add food, amounts or areas that this order does not state.

/// The states whose Anganwadi food we describe. Saved by NAME: never rename.
enum AnganwadiState { andhraPradesh, telangana }

class AnganwadiContent {
  /// Andhra Pradesh: the department's own current page, read on 14 Nov 2026
  /// (undated): monthly take-home ration for pregnant and lactating women.
  static const String andhraSourceTitle =
      'Saksham Anganwadi and Poshan 2.0 page, Women Development and Child '
      'Welfare Department, Government of Andhra Pradesh';
  static const String andhraSourceUrl =
      'https://wdcw.ap.gov.in/Schemes/Saksham';

  /// The older 2019 order (77 tribal mandals), kept folded away.
  static const String sourceTitle =
      'G.O.Ms.No.16, Government of Andhra Pradesh, 26 Nov 2019';
  static const String sourceUrl =
      'https://static.vikaspedia.in/mediastorage/document/2019WCDW_MS16.PDF';

  /// Official online search of Anganwadi centres in Andhra Pradesh
  /// (by district, project and sector).
  static const String centreSearchUrl =
      'https://services.india.gov.in/service/detail/'
      'search-sector-wise-anganwadi-centres-in-andhra-pradesh';

  // Telangana: ONE official page, read on 13 Nov 2026: Women Development and
  // Child Welfare Department, "ArogyaLaxmi programme" ("One Full Meal" for
  // pregnant and lactating women at the Anganwadi centre). The page is
  // undated. Facts restated in our own words, the page is not copied:
  // spot-fed hot meal at the centre for 25 days a month (rice 150 g, dal
  // 30 g, oil 16 g, vegetables 50 g, condiments), 1 egg and 200 ml milk a
  // day (30 eggs a month, 25 at the centre; milk 25 days, curd on 5 days),
  // meant to be eaten at the centre and not carried home, extended to all
  // 149 ICDS projects after 2015. Iron-folic-acid tablets are mentioned on
  // the page but are a medicine, so the app does not repeat them.
  static const String telanganaSourceTitle =
      'ArogyaLaxmi programme page, Women Development and Child Welfare '
      'Department, Government of Telangana';
  static const String telanganaSourceUrl =
      'https://wdcw.tg.nic.in/Arogya_Lakshmi';

  /// Pregnancy months she can tick (her own record).
  static const int months = 9;

  /// District (as written in the 2019 order) -> listed mandals.
  static const Map<String, List<String>> mandalsByDistrict = {
    'Srikakulam': [
      'Veeraghattam',
      'Burja',
      'Palakonda',
      'Seethampeta',
      'Bhamini',
      'Kothuru',
      'Hiramandalam',
      'Sarubujjili',
      'Jalumuru',
      'Saravakota',
      'Pathapatnam',
      'Meliaputti',
      'Tekkali',
      'Nandigam',
      'Palasa',
      'Mandasa',
      'Sompeta',
      'Kanchili',
      'Lakshminarsupeta',
    ],
    'Vizianagaram': [
      'Komarada',
      'Gummalakshmipuram',
      'Kurupam',
      'Jiyyammavalasa',
      'Parvathipuram',
      'Makkuva',
      'Saluru',
      'Pachipenta',
    ],
    'Visakhapatnam': [
      'Munchingput',
      'Pedabayulu',
      'Hukumpeta',
      'Dumbriguda',
      'Arakuvalley',
      'Ananthagiri',
      'Cheedikada',
      'Madugula',
      'Paderu',
      'G.Madugula',
      'Chinthapalli',
      'G.K.Veedhi',
      'Koyyuru',
      'Golugonda',
      'Nathavaram',
      'Rolugunta',
      'Ravikamatham',
    ],
    'East Godavari': [
      'Maredumilli',
      'Y Ramavaram',
      'Addateegala',
      'Rajavommangi',
      'Kotananduru',
      'Sankhavaram',
      'Prathipadu',
      'Yeleswaram',
      'Gangavaram',
      'Rampachodavaram',
      'Devipatnam',
      'Rowthalpudi',
      'Nellipaka',
      'Kunavaram',
      'Chintur',
      'Vararamachandrapuram',
    ],
    'West Godavari': [
      'Jeelugumilli',
      'Buttayagudem',
      'Polavaram',
      'Koyyalagudem',
      'Chintalapudi',
      'Narsapuram',
      'Kukunoor',
      'Vilerpadu',
    ],
    'Guntur': ['Macherla', 'Durgi', 'Veldurthi'],
    'Prakasam': ['Yerragondapalem', 'Pullalacheruvu', 'Dornala'],
    'Kurnool': ['Kothapalle', 'Atmakur', 'Srisailam'],
  };

  static int get mandalCount =>
      mandalsByDistrict.values.fold(0, (a, b) => a + b.length);
}
