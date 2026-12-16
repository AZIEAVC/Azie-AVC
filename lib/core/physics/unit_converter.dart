import 'dart:math' as math;

class PhysicsUnitConverter {
  PhysicsUnitConverter._();

  static const double _electronVoltInJoules = 1.602176634e-19;
  static const double _kelvinOffset = 273.15;

  static double metersPerSecondToKmPerHour(double mps) => mps * 3.6;
  static double kmPerHourToMetersPerSecond(double kph) => kph / 3.6;

  static double joulesToElectronVolts(double joules) =>
      joules / _electronVoltInJoules;
  static double electronVoltsToJoules(double ev) => ev * _electronVoltInJoules;

  static double degreesToRadians(double deg) => deg * (math.pi / 180.0);
  static double radiansToDegrees(double rad) => rad * (180.0 / math.pi);

  static double celsiusToKelvin(double celsius) => celsius + _kelvinOffset;
  static double kelvinToCelsius(double kelvin) => kelvin - _kelvinOffset;
}
