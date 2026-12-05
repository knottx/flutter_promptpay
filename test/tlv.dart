/// Splits an EMVCo ID / length / value string into an ordered map.
///
/// A deliberately simple parser written for the tests, independent of the
/// encoder. Throws if a length runs past the end or an ID repeats.
Map<String, String> parseTlv(String data) {
  final fields = <String, String>{};
  var i = 0;
  while (i < data.length) {
    final id = data.substring(i, i + 2);
    final length = int.parse(data.substring(i + 2, i + 4));
    final end = i + 4 + length;
    if (end > data.length) {
      throw FormatException('Field $id runs past the end', data, i);
    }
    if (fields.containsKey(id)) {
      throw FormatException('Field $id appears twice', data, i);
    }
    fields[id] = data.substring(i + 4, end);
    i = end;
  }
  return fields;
}
