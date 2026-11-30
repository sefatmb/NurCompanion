import 'package:adhan_dart/adhan_dart.dart';
import 'prayer_settings.dart';

class PrayerTimeService {
  CalculationParameters _paramsFor(PrayerSettings s) {
    final CalculationParameters params;
    switch (s.method) {
      case 'muslimWorldLeague':
        params = CalculationMethodParameters.muslimWorldLeague();
        break;
      case 'egyptian':
        params = CalculationMethodParameters.egyptian();
        break;
      case 'ummAlQura':
        params = CalculationMethodParameters.ummAlQura();
        break;
      case 'northAmerica':
        params = CalculationMethodParameters.northAmerica();
        break;
      case 'moonsightingCommittee':
        params = CalculationMethodParameters.moonsightingCommittee();
        break;
      case 'dubai':
        params = CalculationMethodParameters.dubai();
        break;
      case 'kuwait':
        params = CalculationMethodParameters.kuwait();
        break;
      case 'qatar':
        params = CalculationMethodParameters.qatar();
        break;
      case 'singapore':
        params = CalculationMethodParameters.singapore();
        break;
      case 'turkiye':
        params = CalculationMethodParameters.turkiye();
        break;
      case 'karachi':
      default:
        params = CalculationMethodParameters.karachi();
    }
    params.madhab = s.hanafi ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

    Map<String, DateTime> getTodayTimes(
    double latitude,
    double longitude,
    PrayerSettings settings,
  ) =>
      getTimesForDate(latitude, longitude, settings, DateTime.now());

  Map<String, DateTime> getTimesForDate(
    double latitude,
    double longitude,
    PrayerSettings settings,
    DateTime date,
  ) {
    // Noon keeps the calendar day the same whether the library reads the
    // date as local time or UTC.
    final noon = DateTime(date.year, date.month, date.day, 12);
    final times = PrayerTimes(
      coordinates: Coordinates(latitude, longitude),
      date: noon,
      calculationParameters: _paramsFor(settings),
      precision: true,
    );

    return {
      'Fajr': times.fajr.toLocal(),
      'Dhuhr': times.dhuhr.toLocal(),
      'Asr': times.asr.toLocal(),
      'Maghrib': times.maghrib.toLocal(),
      'Isha': times.isha.toLocal(),
      'Sunrise': times.sunrise.toLocal(),
      'Sunset': times.sunset.toLocal(),
    };
  }
}