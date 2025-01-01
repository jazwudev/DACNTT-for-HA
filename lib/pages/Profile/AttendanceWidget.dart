// import 'package:flutter/material.dart';
// import 'package:my_project/Api/UserService.dart';

// class AttendanceWidget extends StatefulWidget {
//   final String courseId;
//   final String lessonId;
//   final String exerciseId;

//   const AttendanceWidget({
//     super.key,
//     required this.courseId,
//     required this.lessonId,
//     required this.exerciseId,
//   });

//   @override
//   // ignore: library_private_types_in_public_api
//   _AttendanceWidgetState createState() => _AttendanceWidgetState();
// }

// class _AttendanceWidgetState extends State<AttendanceWidget> {
//   final UserService _attendanceService = UserService();
//   bool _isAttendanceRecorded = false;
//   int _totalAttendance = 0;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAttendanceInfo();
//   }

//   Future<void> _fetchAttendanceInfo() async {
//     final attendanceData = await _attendanceService.getUserAttendance(
//       courseId: widget.courseId,
//     );

//     setState(() {
//       _totalAttendance = attendanceData['totalAttendance'] ?? 0;
//     });
//   }

//   Future<void> _recordAttendance() async {
//     final success = await _attendanceService.recordAttendance(
//       courseId: widget.courseId,
//       lessonId: widget.lessonId,
//       exerciseId: widget.exerciseId,
//     );

//     if (success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Điểm danh thành công')),
//       );
//       setState(() {
//         _isAttendanceRecorded = true;
//         _totalAttendance++;
//       });
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Điểm danh thất bại')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Text(
//               'Tổng số lần điểm danh: $_totalAttendance',
//               style: const TextStyle(fontSize: 18),
//             ),
//             const SizedBox(height: 10),
//             ElevatedButton(
//               onPressed: _isAttendanceRecorded ? null : _recordAttendance,
//               child: Text(
//                 _isAttendanceRecorded 
//                   ? 'Đã điểm danh' 
//                   : 'Điểm danh',
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
