import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:casting/pages/model/artistmodel/coremodel/delete_model.dart';
import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/utils/appclear.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/sealed_class.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/viewmodel/core_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return DrawerScreenBase(
      home: const HomeScreen(),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: MyDrawerArtist(),
        body: Stack(
          children: [
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: SvgPicture.asset(
                'assets/images/setting_bg.svg',
                fit: BoxFit.fitWidth,
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu),
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _item(context, 'Privacy & Policies',
                            SettingsPageType.privacy),
                        const SizedBox(height: 20),
                        _item(context, 'Terms & Conditions',
                            SettingsPageType.terms),
                        const SizedBox(height: 20),
                        // _item(context, 'Help & Feedback', SettingsPageType.help),
                        // const SizedBox(height: 20),
                        InkWell(
                          onTap: () async {
                            final confirmed = await AppDialog.confirm(
                                context: context,
                                title: 'Delete Account',
                                message:
                                    'Are you sure you want to delete your account permanently?\n\n'
                                    'This action will remove your account and all associated data.',
                                confirmText: 'Delete',
                                confirmTextColor: Colors.white,
                                confirmColor: Colors.red,
                                cancelText: 'Cancel');

                            if (confirmed == true) {
                              _deleteAccount(context); // ✅ now works
                            }
                          },
                          child: _buildTextWithLine(
                            'Delete Account',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, String text, SettingsPageType type) {
    return InkWell(
      onTap: () {
        final vm = Provider.of<CoreViewModel>(context, listen: false);
        vm.load(type);

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) {
            // Pass the existing provider to the bottom sheet using .value
            return ChangeNotifierProvider.value(
              value: vm,
              child: Consumer<CoreViewModel>(
                builder: (_, vm, __) {
                  final state = vm.state;

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.80,
                      child: switch (state) {
                        ApiLoading() =>
                          const Center(child: CircularProgressIndicator()),
                        ApiError(:final message) =>
                          Center(child: Text(message)),
                        ApiSuccess(:final data) => ListView.builder(
                            itemCount: data.data.length,
                            itemBuilder: (_, i) {
                              final item = data.data[i];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Center(
                                    //   child: GestureDetector(
                                    //     onTap: () => Navigator.pop(context),
                                    //     child: Container(
                                    //       alignment: Alignment.center,
                                    //       margin: const EdgeInsets.symmetric(
                                    //           vertical: 12),
                                    //       width: 40,
                                    //       height: 4,
                                    //       decoration: BoxDecoration(
                                    //         color: Colors.grey[400],
                                    //         borderRadius:
                                    //             BorderRadius.circular(2),
                                    //       ),
                                    //     ),
                                    //   ),
                                    // ),
                                    Center(
                                      child: Text(item.heading,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16)),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(item.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.description,
                                      textAlign: TextAlign.justify,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        _ => const SizedBox(),
                      },
                    ),
                  );
                },
              ),
            );
          },
        );
      },
      child: _buildTextWithLine(text),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final vm = Provider.of<CoreViewModel>(context, listen: false);

    try {
      // Call delete API
      await vm.deleteArtist(); // or deleteArtist()

      final state = vm.deleteState;

      if (state is ApiSuccess<DeleteModel>) {
        final response = state.data;
        debugPrint('Delete account response: $response');

        // Clear local storage
        await AppClear.clearAll();

        if (!context.mounted) return;

        // Navigate to login screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
          (_) => false,
        );

        // Show success message
        showCustomSnackBar(context, 'Account deleted successfully');

        // Reset delete state
        vm.clearDeleteState();
      } else if (state is ApiError<DeleteModel>) {
        if (!context.mounted) return;
        showCustomSnackBar(context, '${state.message}');
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
    }
  }

  /// Clear delete state (reset to initial)

  Widget _buildTextWithLine(String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: const TextStyle(fontSize: 14)),
        const Divider(height: 12),
      ],
    );
  }
}




// class Settings extends StatelessWidget {
//   const Settings({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

//     return Scaffold(
//       key: _scaffoldKey,
//       drawer: MyDrawerArtist(),
//       body: Stack(
//         children: [
//           Positioned(
//             bottom: 0,
//             right: 0,
//             left: 0,
//             child: SvgPicture.asset(
//               'assets/images/setting_bg.svg',
//               fit: BoxFit.fitWidth,
//             ),
//           ),

//           SafeArea(
//             child: Column(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(left: 12, top: 8),
//                   child: Row(
//                     children: [
//                       IconButton(
//                         icon: const Icon(Icons.menu),
//                         onPressed: () =>
//                             _scaffoldKey.currentState?.openDrawer(),
//                       ),
//                       const SizedBox(width: 4),
//                       const Text(
//                         'Settings',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(24, 24, 20, 0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _item(context, 'Privacy & Policies',
//                           SettingsPageType.privacy),
//                       const SizedBox(height: 20),
//                       _item(context, 'Terms & Conditions',
//                           SettingsPageType.terms),
//                       const SizedBox(height: 20),
//                       _item(context, 'Help & Feedback',
//                           SettingsPageType.help),
//                       const SizedBox(height: 20),
//                       _buildTextWithLine('Delete Account'),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// Widget _item(
//   BuildContext context,
//   String text,
//   SettingsPageType type,
// ) {
//   return InkWell(
//     onTap: () {
//       // Show bottom sheet first, inside it we can access the provider
//       showModalBottomSheet(
//         context: context,
//         isScrollControlled: true,
//         builder: (bottomSheetContext) {
//           // Read the provider from the correct context
//           final vm = Provider.of<CoreViewModel>(bottomSheetContext, listen: false);
//           vm.load(type);

//           return Consumer<CoreViewModel>(
//             builder: (_, vm, __) {
//               final state = vm.state;

//               return Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: SizedBox(
//                   height: MediaQuery.of(bottomSheetContext).size.height * 0.7,
//                   child: switch (state) {
//                     ApiLoading() => const Center(child: CircularProgressIndicator()),

//                     ApiError(:final message) =>
//                       Center(child: Text(message)),

//                     ApiSuccess(:final data) => ListView.builder(
//                       itemCount: data.data.length,
//                       itemBuilder: (_, i) {
//                         final item = data.data[i];
//                         return Padding(
//                           padding: const EdgeInsets.only(bottom: 16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(item.title,
//                                   style: const TextStyle(
//                                       fontWeight: FontWeight.bold, fontSize: 14)),
//                               const SizedBox(height: 6),
//                               Text(item.description),
//                             ],
//                           ),
//                         );
//                       },
//                     ),

//                     _ => const SizedBox(),
//                   },
//                 ),
//               );
//             },
//           );
//         },
//       );
//     },
//     child: _buildTextWithLine(text),
//   );
// }


//   Widget _buildTextWithLine(String text) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(text, style: const TextStyle(fontSize: 14)),
//         const Divider(height: 12),
//       ],
//     );
//   }
// }

// class Settings extends StatelessWidget {
//   const Settings({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//     return Scaffold(
//       key: _scaffoldKey,
//       drawer: MyDrawerArtist(), // Your custom drawer widget
//       body: Stack(
//         children: [
//           // Background image at the bottom
//           Positioned(
//             bottom: 0,
//             right: 0,
//             left: 0,
//             child: SvgPicture.asset(
//               'assets/images/setting_bg.svg',
//               fit: BoxFit.fitWidth,
//             ),
//           ),

//           // Main content
//           SafeArea(
//             child: Column(
//               children: [
//                 // Custom title header
//                 Padding(
//                   padding: const EdgeInsets.only(left: 12.0, top: 8.0),
//                   child: Row(
//                     children: [
//                       // Hamburger menu button to open drawer
//                       IconButton(
//                         icon: const Icon(Icons.menu),
//                         onPressed: () {
//                           _scaffoldKey.currentState
//                               ?.openDrawer(); // Open drawer when the menu icon is pressed
//                         },
//                       ),
//                       const SizedBox(width: 4),
//                       const Text(
//                         'Settings',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Settings options
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(24, 24, 20, 0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildTextWithLine('Privacy & Policies'),
//                       const SizedBox(height: 20),
//                       _buildTextWithLine('Terms & Conditions'),
//                       const SizedBox(height: 20),
//                       _buildTextWithLine('Help & Feedback'),
//                       const SizedBox(height: 20),
//                       _buildTextWithLine('Delete Acount'),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Helper method to create Text with line below
//   Widget _buildTextWithLine(String text) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             text,
//             style: const TextStyle(fontSize: 14, color: Colors.black),
//           ),
//           Container(
//             height: 1.0,
//             color: Colors.black12,
//           ),
//         ],
//       ),
//     );
//   }
// }
