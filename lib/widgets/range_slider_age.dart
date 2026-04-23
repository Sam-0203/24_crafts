import 'package:flutter/material.dart';

class RangeSliderAge extends StatefulWidget {
  const RangeSliderAge({super.key});

  @override
  State<RangeSliderAge> createState() => _RangeSliderAgeState();
}

class _RangeSliderAgeState extends State<RangeSliderAge> {
  RangeValues _rangeSliderValue = const RangeValues(0.0, 100.0);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            RangeSlider(
              min: 0.0,
              max: 100.0,
              values: _rangeSliderValue,
              onChanged: (RangeValues values) {
                setState(() {
                  _rangeSliderValue = values;
                });
              },
            ),
            Text(
                'Range Slider Value: ${_rangeSliderValue.start.toStringAsFixed(2)} - ${_rangeSliderValue.end.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }
}
