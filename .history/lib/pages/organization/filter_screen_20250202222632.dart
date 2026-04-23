import 'package:flutter/material.dart';

class FilterScreen extends StatefulWidget {
  final Map<String, List<String>> selectedFilters;

  const FilterScreen({Key? key, required this.selectedFilters}) : super(key: key);

  @override
  _FilterScreenState createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  List<String> categories = ['Interest', 'Gender', 'Language'];

  Map<String, List<String>> categoryItems = {
    'Interest': ['Acting', 'Dance', 'Director', 'Writing', 'Music', 'Other'],
    'Gender': ['Male', 'Female', 'Other'],
    'Language': ['Telugu', 'Tamil', 'Hindi', 'Kannada', 'Malayalam', 'Marathi'],
  };

  String? selectedCategory;
  late Map<String, List<String>> selectedItems;

  @override
  void initState() {
    super.initState();
    selectedCategory = categories.first;
    selectedItems = Map.from(widget.selectedFilters); // Maintain state
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: const Text('Filter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              Navigator.pop(context, selectedItems); // Return selected filters
            },
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 4,
            child: Container(
              color: Colors.black,
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = categories[index];
                      });
                    },
                    child: Container(
                      color: selectedCategory == categories[index]
                          ? const Color.fromRGBO(208, 170, 43, 1)// Change to the desired selected color
                          : Colors.black, // Default color
                      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                      child: Text(
                        categories[index],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: ListView.builder(
              itemCount: selectedCategory != null
                  ? categoryItems[selectedCategory!]!.length
                  : 0,
              itemBuilder: (context, index) {
                String item = categoryItems[selectedCategory!]![index];
                return CheckboxListTile(
                  title: Text(item),
                  value: selectedItems[selectedCategory!]!.contains(item),
                  onChanged: (value) {
                    setState(() {
                      if (value!) {
                        selectedItems[selectedCategory!]!.add(item);
                      } else {
                        selectedItems[selectedCategory!]!.remove(item);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// class FilterScreen extends StatefulWidget {
//   final Map<String, List<String>> selectedFilters;

//   const FilterScreen({required this.selectedFilters});

//   @override
//   _FilterScreenState createState() => _FilterScreenState();
// }

// class _FilterScreenState extends State<FilterScreen> {
//   List<String> categories = ['Interest', 'Gender', 'Language'];

//   Map<String, List<String>> categoryItems = {
//     'Interest': ['Acting', 'Dance', 'Director', 'Writing', 'Music', 'Other'],
//     'Gender': ['Male', 'Female', 'Other'],
//     'Language': ['Telugu', 'Tamil', 'Hindi', 'Kannada', 'Malayalam', 'Marathi'],
//   };

//   String? selectedCategory;
//   late Map<String, List<String>> selectedItems;

//   @override
//   void initState() {
//     super.initState();
//     selectedCategory = categories.first;
//     selectedItems = Map.from(widget.selectedFilters); // Maintain state
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Filter'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.check),
//             onPressed: () {
//               Navigator.pop(context, selectedItems); // Return selected filters
//             },
//           ),
//         ],
//       ),
//       body: Row(
//         children: [
//           Expanded(
//             flex: 4,
//             child: Container(
//               color: Colors.black,
//               child: ListView.builder(
//                 itemCount: categories.length,
//                 itemBuilder: (context, index) {
//                   return ListTile(
//                     title: Text(
//                       categories[index],
//                       style: const TextStyle(color: Colors.white),
//                     ),
//                     onTap: () {
//                       setState(() {
//                         selectedCategory = categories[index];
//                       });
//                     },
//                     selected: selectedCategory == categories[index],
//                   );
//                 },
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 5,
//             child: ListView.builder(
//               itemCount: selectedCategory != null
//                   ? categoryItems[selectedCategory!]!.length
//                   : 0,
//               itemBuilder: (context, index) {
//                 String item = categoryItems[selectedCategory!]![index];
//                 return CheckboxListTile(
//                   title: Text(item),
//                   value: selectedItems[selectedCategory!]!.contains(item),
//                   onChanged: (value) {
//                     setState(() {
//                       if (value!) {
//                         selectedItems[selectedCategory!]!.add(item);
//                       } else {
//                         selectedItems[selectedCategory!]!.remove(item);
//                       }
//                     });
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


// class FilterScreen extends StatefulWidget {
//   @override
//   _FilterScreenState createState() => _FilterScreenState();
// }


// class _FilterScreenState extends State<FilterScreen> {
//   List<String> categories = [
//     'Interest',
//     'Gender',
//     'Language',
//   ];

//   Map<String, List<String>> categoryItems = {
//     'Interest': ['Acting', 'Dance', 'Director', 'Writing', 'Music', 'Other'],
//     'Gender': ['Male', 'Female', 'Other'],
//     'Language': ['Telugu', 'Tamil', 'Hindi', 'Kannada', 'Malayalam', 'Marathi'],
//   };

//   String? selectedCategory;
//   Map<String, List<String>> selectedItems = {
//     'Interest': [],
//     'Gender': [],
//     'Language': [],
//   };

//   @override
//   void initState() {
//     super.initState();
//     selectedCategory = categories.isNotEmpty ? categories.first : null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Filter'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.check),
//             onPressed: () {
//               // Return selected filters back to HomeScreen
//               Navigator.pop(context, selectedItems);
//             },
//           ),
//         ],
//       ),
//       body: Row(
//         children: [
//           Expanded(
//             flex: 4,
//             child: Container(
//               color: Colors.black,
//               child: ListView.builder(
//                 itemCount: categories.length,
//                 itemBuilder: (context, index) {
//                   return ListTile(
//                     title: Text(
//                       categories[index],
//                       style: const TextStyle(color: Colors.white),
//                     ),
//                     onTap: () {
//                       setState(() {
//                         selectedCategory = categories[index];
//                       });
//                     },
//                     selected: selectedCategory == categories[index],
//                   );
//                 },
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 5,
//             child: ListView.builder(
//               itemCount: selectedCategory != null
//                   ? categoryItems[selectedCategory!]!.length
//                   : 0,
//               itemBuilder: (context, index) {
//                 String item = categoryItems[selectedCategory!]![index];
//                 return CheckboxListTile(
//                   title: Text(item),
//                   value: selectedItems[selectedCategory!]!.contains(item),
//                   onChanged: (value) {
//                     setState(() {
//                       if (value!) {
//                         selectedItems[selectedCategory!]!.add(item);
//                       } else {
//                         selectedItems[selectedCategory!]!.remove(item);
//                       }
//                     });
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }