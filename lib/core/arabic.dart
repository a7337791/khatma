const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

String toArabicDigits(int n) {
  final sb = StringBuffer();
  for (final c in n.toString().split('')) {
    sb.write(_arabicDigits[int.parse(c)]);
  }
  return sb.toString();
}

/// Parses Latin or Arabic-Indic digits. Returns null on any other character.
int? parseDigits(String s) {
  final sb = StringBuffer();
  for (final r in s.trim().runes) {
    if (r >= 0x30 && r <= 0x39) {
      sb.writeCharCode(r);
    } else if (r >= 0x660 && r <= 0x669) {
      sb.writeCharCode(r - 0x660 + 0x30);
    } else if (r >= 0x6F0 && r <= 0x6F9) {
      sb.writeCharCode(r - 0x6F0 + 0x30);
    } else {
      return null;
    }
  }
  return int.tryParse(sb.toString());
}

/// Search-only normalisation. NEVER used for display.
/// Strips diacritics/tatweel/Quranic marks, unifies ya and ta marbuta, and
/// drops every alef variant (Uthmani spelling omits many alefs, so
/// "العالمين" and the Uthmani form must meet in the middle).
String normalizeArabic(String s) {
  final sb = StringBuffer();
  for (final r in s.runes) {
    if ((r >= 0x064B && r <= 0x065F) ||
        r == 0x0670 ||
        r == 0x0640 ||
        (r >= 0x06D6 && r <= 0x06ED) ||
        (r >= 0x08D3 && r <= 0x08FF)) {
      continue;
    }
    switch (r) {
      case 0x0671: // alef wasla
      case 0x0623: // alef hamza above
      case 0x0625: // alef hamza below
      case 0x0622: // alef madda
      case 0x0627: // alef
        break; // dropped
      case 0x0649: // alef maqsura -> ya
        sb.writeCharCode(0x064A);
        break;
      case 0x0629: // ta marbuta -> ha
        sb.writeCharCode(0x0647);
        break;
      default:
        sb.writeCharCode(r);
    }
  }
  return sb.toString();
}
