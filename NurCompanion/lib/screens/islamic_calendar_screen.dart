import 'package:flutter/material.dart';
import 'package:islamic_hijri_calendar/islamic_hijri_calendar.dart';

class IslamicCalendarScreen extends StatelessWidget {
  const IslamicCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Islamic Calendar'),
        backgroundColor: Colors.green.shade100,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: IslamicHijriCalendar(
          isHijriView: true, // Shows Hijri calendar alongside Gregorian
          highlightBorder: Colors.green, 
          defaultBorder: Colors.grey.shade300, 
          highlightTextColor: Colors.green.shade800, 
          defaultTextColor: Colors.black87,
          defaultBackColor: Colors.white,
          adjustmentValue: 0, 
          isGoogleFont: false,
          isDisablePreviousNextMonthDates: true
          /*
          getSelectedEnglishDate: (selectedDate) {
            print("Selected Gregorian Date: $selectedDate");
          },
          getSelectedHijriDate: (selectedDate) {
            print("Selected Hijri Date: $selectedDate");
          },
          */
        ),
      ),
    );
  }
}