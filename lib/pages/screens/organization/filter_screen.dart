import 'package:flutter/material.dart';
import 'package:casting/service/apiservice/apiservices_categories.dart';

class FilterScreen extends StatefulWidget {
  final Map<String, List<String>> selectedFilters;

  const FilterScreen({Key? key, required this.selectedFilters})
      : super(key: key);

  @override
  _FilterScreenState createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  List<String> categories = ['Interest', 'Gender', 'Language'];

  Map<String, List<String>> categoryItems = {
    // 'Interest': ['Acting', 'Dance', 'Director', 'Writing', 'Music', 'Other'],
    'Gender': ['Male', 'Female', 'Other'],
    // 'Language': ['Telugu', 'Tamil', 'Hindi', 'Kannada', 'Malayalam', 'Marathi'],
  };

  final ApiServicesCategories apiService =
      ApiServicesCategories(); // API service instance
  bool isLoading = true; // Loading state for API calls

  String? selectedCategory;
  late Map<String, List<String>> selectedItems;

  @override
  void initState() {
    super.initState();
    selectedCategory = categories.first;
    selectedItems = Map.from(widget.selectedFilters); // Maintain state

    loadApiData();
  }

  Future<void> loadApiData() async {
    try {
      final interests = await apiService.fetchIntrests();
      final languages = await apiService.fetchLanguage();

      setState(() {
        categoryItems['Interest'] =
            interests.map((e) => e.name.toString()).toList();

        categoryItems['Language'] =
            languages.map((e) => e.name.toString()).toList();

        isLoading = false;
      });
    } catch (e) {
      print("Error loading API data: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildApplyButton() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: Colors.transparent,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
              elevation: 0, // 👈 remove shadow
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // 👈 less round
              ),
            ),
            onPressed: () {
              Navigator.pop(context, selectedItems);
            },
            child: const Text(
              "Apply",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
          ),
          onPressed: () {
            Navigator.pop(context, selectedItems);
          },
        ),
        title: const Text(
          'Filter',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                selectedItems = {
                  'Interest': [],
                  'Gender': [],
                  'Language': [],
                };
              });
            },
            child: const Text(
              "Clear All",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                // LEFT PANEL (same as your code)
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      Container(height: 8, color: Colors.black),
                      Expanded(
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
                                      ? const Color.fromRGBO(208, 170, 43, 1)
                                      : Colors.black,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16.0, horizontal: 16.0),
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
                    ],
                  ),
                ),

                // RIGHT PANEL
                Expanded(
                  flex: 5,
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          itemCount: selectedCategory != null
                              ? categoryItems[selectedCategory!]!.length
                              : 0,
                          itemBuilder: (context, index) {
                            String item =
                                categoryItems[selectedCategory!]![index];

                            return CheckboxListTile(
                              title: Text(item),

                              // ✅ SAFE CHECK (no crash)
                              value: (selectedItems[selectedCategory!] ?? [])
                                  .contains(item),

                              onChanged: (value) {
                                setState(() {
                                  selectedItems.putIfAbsent(
                                      selectedCategory!, () => []);

                                  if (value!) {
                                    selectedItems[selectedCategory!]!.add(item);
                                  } else {
                                    selectedItems[selectedCategory!]!
                                        .remove(item);
                                  }
                                });
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // 👇 APPLY BUTTON ONLY
          buildApplyButton(),
        ],
      ),
    );
  }
}
