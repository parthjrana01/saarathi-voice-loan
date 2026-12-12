/// Enums stored in the database as text use their [wire] value.
abstract interface class WireEnum {
  String get wire;
}

T byWire<T extends WireEnum>(List<T> values, String wire) =>
    values.firstWhere((v) => v.wire == wire);
