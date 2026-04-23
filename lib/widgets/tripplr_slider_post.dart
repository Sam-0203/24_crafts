import 'package:flutter/material.dart';

class TripleSliderPost extends StatefulWidget {
  final Function(double age, double height, double weight) onValuesChanged;

  const TripleSliderPost({Key? key, required this.onValuesChanged})
      : super(key: key);

  @override
  _TripleSliderPostState createState() => _TripleSliderPostState();
}

class _TripleSliderPostState extends State<TripleSliderPost> {
  double _age = 0;
  double _height = 0;
  double _weight = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSlider("Age *", _age, 0, 100, (value) {
          setState(() {
            _age = value.ceilToDouble();
            widget.onValuesChanged(_age, _height, _weight);
          });
        }),
        _buildSlider("Height (cm) *", _height, 0, 240, (value) {
          setState(() {
            _height = value.ceilToDouble();
            widget.onValuesChanged(_age, _height, _weight);
          });
        }),
        _buildSlider("Weight (kg) *", _weight, 0, 200, (value) {
          setState(() {
            _weight = value.ceilToDouble();
            widget.onValuesChanged(_age, _height, _weight);
          });
        }),
      ],
    );
  }

  Widget _buildSlider(String label, double value, double min, double max,
      ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            Text(
              value.toStringAsFixed(1), // Display height with one decimal place
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        Slider(
          thumbColor: const Color.fromARGB(255, 167, 138, 49),
          activeColor: Colors.black,
          value: value,
          min: min,
          max: max,
          onChanged: (newValue) {
            print("$label Slider Value: $newValue");
            onChanged(newValue);
          },
        ),
      ],
    );
  }
}
