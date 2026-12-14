/// Small labels that were hard-coded in English on worker screens.
/// Pure functions of the language code so they are easy to test.
class LocalizedLabels {
  LocalizedLabels._();

  static String newRating(String lang) =>
      lang == 'hi' ? 'अभी नहीं' : (lang == 'mr' ? 'अजून नाही' : 'None yet');

  /// "5 yrs" / "5 वर्ष" / "5 वर्षे".
  static String years(String value, String lang) =>
      '$value ${lang == 'hi' ? 'वर्ष' : (lang == 'mr' ? 'वर्षे' : 'yrs')}';

  /// Weekday abbreviation for DateTime.weekday (1 = Monday ... 7 = Sunday).
  static String weekdayShort(int weekday, String lang) {
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const hi = ['सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि', 'रवि'];
    const mr = ['सोम', 'मंगळ', 'बुध', 'गुरु', 'शुक्र', 'शनि', 'रवि'];
    final list = lang == 'hi' ? hi : (lang == 'mr' ? mr : en);
    return list[(weekday - 1) % 7];
  }
}
