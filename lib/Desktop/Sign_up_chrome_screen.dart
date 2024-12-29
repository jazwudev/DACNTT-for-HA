// import 'package:eva_icons_flutter/eva_icons_flutter.dart';
// import 'package:flutter/material.dart';
// import 'package:my_project/Desktop/log_in_chrome_screen.dart';
// import 'package:my_project/Services/authService.dart';

// class SignUpChromeScreen extends StatefulWidget {
//   const SignUpChromeScreen({super.key});

//   @override
//   State<SignUpChromeScreen> createState() => SignUpChromeScreenState();
// }

// class SignUpChromeScreenState extends State<SignUpChromeScreen> {
//   String _currentScreen = 'signup';
//   bool _obscurePassword = true;
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController =
//       TextEditingController();

//   // Biến để lưu thông báo lỗi
//   String? nameError;
//   String? emailError;
//   String? passwordError;
//   String? confirmPasswordError;

//   @override
//   Widget build(BuildContext context) {
//     final double textFieldWidth = MediaQuery.of(context).size.width * 0.3;

//     return Scaffold(
//       backgroundColor: const Color(0xffffffff),
//       body: Padding(
//         padding: const EdgeInsets.all(32.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'LOGO',
//               style: TextStyle(fontSize: 40),
//             ),
//             const SizedBox(height: 20),
//             Expanded(
//               child: Row(
//                 children: [
//                   Expanded(
//                     flex: 1,
//                     child: Container(
//                       height: MediaQuery.of(context).size.height * 0.8,
//                       decoration: BoxDecoration(
//                         color: const Color(0xffcce7eb),
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 20),
//                   Expanded(
//                     flex: 1,
//                     child: _currentScreen == 'signup'
//                         ? _buildLoginScreen(textFieldWidth)
//                         : _buildEmailScreen(),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLoginScreen(double buttonWidth) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           'Create an account to get started',
//           style: TextStyle(
//             fontSize: 40,
//             fontWeight: FontWeight.bold,
//           ),
//           textAlign: TextAlign.center,
//         ),
//         const SizedBox(height: 20),
//         SizedBox(
//           width: buttonWidth,
//           height: 50,
//           child: ElevatedButton(
//             onPressed: () {
//               setState(() {
//                 _currentScreen = 'email';
//               });
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF1c49ff),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(50),
//               ),
//             ),
//             child: const Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(EvaIcons.emailOutline, color: Colors.white, size: 25),
//                 SizedBox(width: 10),
//                 Text(
//                   'Continue with email',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         const Row(
//           children: [
//             Expanded(
//               child: Divider(
//                 color: Color(0xffcfcfcf),
//                 thickness: 2,
//                 indent: 50,
//               ),
//             ),
//             Text(
//               ' Or ',
//               style: TextStyle(color: Color(0xff595959)),
//             ),
//             Expanded(
//               child: Divider(
//                 color: Color(0xffcfcfcf),
//                 thickness: 2,
//                 endIndent: 50,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 20),
//         // Đăng nhập bằng các phương thức khác
//         _buildSizedOutlinedButton(
//           EvaIcons.facebook,
//           'Continue with Facebook',
//           buttonWidth,
//           Colors.blue,
//         ),
//         _buildSizedOutlinedButton(
//           EvaIcons.google,
//           'Continue with Google',
//           buttonWidth,
//           Colors.red,
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               "Already have an account? ",
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             GestureDetector(
//               onTap: () {
//                 Navigator.of(context).push(MaterialPageRoute(
//                     builder: (context) => const LogInChromeScreen()));
//               },
//               child: const Text(
//                 ' Sign in',
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Color(0xFF1c49ff),
//                   fontWeight: FontWeight.bold,
//                   decoration: TextDecoration.underline,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildSizedOutlinedButton(
//       IconData icon, String label, double width, Color iconColor) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: SizedBox(
//         width: width,
//         height: 50,
//         child: OutlinedButton.icon(
//           onPressed: () {
//             // Xử lý sự kiện đăng nhập qua mạng xã hội
//           },
//           icon: Icon(icon, size: 25, color: iconColor),
//           label: Text(
//             label,
//             style: const TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: Color(0xff191919),
//             ),
//           ),
//           style: OutlinedButton.styleFrom(
//             side: const BorderSide(color: Color(0xffcfcfcf), width: 2),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(50),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmailScreen() {
//     final double textFieldWidth = MediaQuery.of(context).size.width * 0.3;

//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           'Create an account to get started',
//           style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
//           textAlign: TextAlign.center,
//         ),
//         const SizedBox(height: 30),
//         _buildTextField('Name', false, nameController, (value) {
//           setState(() {
//             nameError = value;
//           });
//         }, nameError),
//         const SizedBox(height: 10),
//         _buildTextField('Email', false, emailController, (value) {
//           setState(() {
//             emailError = value;
//           });
//         }, emailError),
//         const SizedBox(height: 10),
//         _buildTextField('Password', true, passwordController, (value) {
//           setState(() {
//             passwordError = value;
//           });
//         }, passwordError),
//         const SizedBox(height: 10),
//         _buildTextField('Confirm Password', true, confirmPasswordController,
//             (value) {
//           setState(() {
//             confirmPasswordError = value;
//           });
//         }, confirmPasswordError),
//         const SizedBox(height: 30),
//         SizedBox(
//           width: textFieldWidth,
//           height: 50,
//           child: ElevatedButton(
//             onPressed: () {
//               // Kiểm tra các trường nhập liệu
//               String name = nameController.text.trim();
//               String email = emailController.text.trim();
//               String password = passwordController.text.trim();
//               String confirmPassword = confirmPasswordController.text.trim();

//               setState(() {
//                 nameError = name.isEmpty ? "Name is required" : null;
//                 emailError = email.isEmpty ? "Email is required" : null;
//                 passwordError =
//                     password.isEmpty ? "Password is required" : null;
//                 confirmPasswordError = confirmPassword.isEmpty
//                     ? "Confirm Password is required"
//                     : (password != confirmPassword
//                         ? "Passwords do not match"
//                         : null);
//               });

//               if (nameError == null &&
//                   emailError == null &&
//                   passwordError == null &&
//                   confirmPasswordError == null) {
//                 // Gọi phương thức đăng ký
//                 AuthService.signUpWithEmail(
//                   context: context,
//                   name: name,
//                   email: email,
//                   password: password,
//                   confirmPassword: confirmPassword,
//                 ).then((_) {
//                   // Đăng ký thành công
//                   Navigator.pop(context);
//                   _showDialog(context,
//                       'Đăng ký thành công! Hãy xác thực email và đăng nhập ngay nhé!');
//                 }).catchError((error) {
//                   // Xử lý lỗi
//                   _showDialog(context, 'Đã xảy ra lỗi: ${error.toString()}');
//                 });
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF1c49ff),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(50),
//               ),
//             ),
//             child: const Text(
//               'Sign up',
//               style: TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               "Already have a account?",
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _currentScreen = 'signup';
//                 });
//                 Navigator.of(context).push(MaterialPageRoute(
//                   builder: (context) => const LogInChromeScreen(),
//                 ));
//               },
//               child: const Text(
//                 ' Sign in',
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Color(0xFF1c49ff),
//                   fontWeight: FontWeight.bold,
//                   decoration: TextDecoration.underline,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildTextField(
//     String label,
//     bool isPassword,
//     TextEditingController controller,
//     Function(String?)? onChanged,
//     String? errorText,
//   ) {
//     return SizedBox(
//       width: MediaQuery.of(context).size.width * 0.3,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           TextField(
//             controller: controller,
//             obscureText: isPassword && _obscurePassword,
//             onChanged: onChanged,
//             decoration: InputDecoration(
//               labelText: label,
//               labelStyle: const TextStyle(color: Colors.grey, fontSize: 16),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
//               ),
//               contentPadding:
//                   const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
//               suffixIcon: isPassword
//                   ? IconButton(
//                       icon: Icon(
//                         _obscurePassword
//                             ? Icons.visibility_outlined
//                             : Icons.visibility_off_outlined,
//                         color: Colors.grey,
//                       ),
//                       onPressed: () {
//                         setState(() {
//                           _obscurePassword = !_obscurePassword;
//                         });
//                       },
//                     )
//                   : null,
//               errorText: errorText,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showDialog(BuildContext context, String message) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   message,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(fontSize: 16),
//                 ),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                   },
//                   child: const Text('OK'),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
