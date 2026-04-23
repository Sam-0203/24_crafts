import 'package:flutter/material.dart';

// class AppDialog {
//   AppDialog._();

//   static Future<bool?> confirm({
//     required BuildContext context,
//     required String title,
//     required String message,
//     String cancelText = 'Cancel',
//     String confirmText = 'Confirm',
//     Color confirmColor = Colors.red,
//     Color confirmTextColor = Colors.white,
//     bool barrierDismissible = false,
//   }) {
//     return showDialog<bool>(
//       context: context,
//       barrierDismissible: barrierDismissible,
//       builder: (_) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           title: Text(
//             title,
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 16,
//             ),
//           ),
//           content: Text(
//             message,
//             style: const TextStyle(fontSize: 14),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context, false),
//               child: Text(cancelText),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: confirmColor,
//                 foregroundColor: confirmTextColor, // ✅ FIX
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//               onPressed: () => Navigator.pop(context, true),
//               child: Text(
//                 confirmText,
//                 style: const TextStyle(fontWeight: FontWeight.w600),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// class AppDialog {
//   AppDialog._();

//   static Future<bool?> confirm({
//     required BuildContext context,
//     required String title,
//     required String message,
//     String? cancelText, // ✅ made optional
//     String confirmText = 'Confirm',
//     Color cancelColor = Colors.black,
//     Color confirmColor = Colors.red,
//     Color confirmTextColor = Colors.white,
//     bool barrierDismissible = false,
//   }) {
//     return showDialog<bool>(
//       context: context,
//       barrierDismissible: barrierDismissible,
//       builder: (_) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           title: Text(
//             title,
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 16,
//             ),
//           ),
//           content: Text(
//             message,
//             style: const TextStyle(fontSize: 14),
//           ),
//           actions: [
//             // ✅ Cancel only if provided
//             if (cancelText != null)
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: Text(cancelText, style: TextStyle(color: cancelColor)),
//               ),

//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: confirmColor,
//                 foregroundColor: confirmTextColor,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//               onPressed: () => Navigator.pop(context, true),
//               child: Text(
//                 confirmText,
//                 style: const TextStyle(fontWeight: FontWeight.w600),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

class AppDialog {
  AppDialog._();

  static Future<bool?> confirm({
    BuildContext? context,
    String title = 'Confirm',
    String message = '',
    String? cancelText, // optional
    String confirmText = 'Confirm',
    Color cancelColor = Colors.black,
    Color confirmColor = Colors.red,
    Color confirmTextColor = Colors.white,
    bool barrierDismissible = false,
  }) {
    if (context == null) return Future.value(false);

    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            if (cancelText != null)
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: cancelColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  cancelText,
                  style: TextStyle(color: cancelColor),
                ),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: confirmColor,
                foregroundColor: confirmTextColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                confirmText,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}

