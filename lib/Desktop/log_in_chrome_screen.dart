// import 'package:eva_icons_flutter/eva_icons_flutter.dart';
// import 'package:flutter/material.dart';
// import 'package:my_project/Desktop/Sign_up_chrome_screen.dart';
// import 'package:my_project/Desktop/home_page_desktop.dart';

// class LogInChromeScreen extends StatefulWidget {
//   const LogInChromeScreen({super.key});

//   @override
//   State<LogInChromeScreen> createState() => LogInChromeScreenState();
// }

// class LogInChromeScreenState extends State<LogInChromeScreen> {
//   String _currentScreen = 'login';
//   bool _obscurePassword = true;

  
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();

//   @override
//   void dispose() {
   
//     emailController.dispose();
//     passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final ButtonStyle outlineButtonStyle = OutlinedButton.styleFrom(
//       foregroundColor: const Color(0xff191919),
//       side: const BorderSide(color: Color(0xffcfcfcf), width: 2),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(50),
//       ),
//     );

//     final double buttonWidth = MediaQuery.of(context).size.width * 0.3;
//     const double buttonHeight = 50;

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
//                     child: _currentScreen == 'login'
//                         ? _buildLoginScreen(
//                             buttonWidth, buttonHeight, outlineButtonStyle)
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

//   Widget _buildLoginScreen(
//       double buttonWidth, double buttonHeight, ButtonStyle outlineButtonStyle) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           'Sign in to continue',
//           style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 20),
//         SizedBox(
//           width: buttonWidth,
//           height: buttonHeight,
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
//         SizedBox(
//           width: buttonWidth,
//           height: buttonHeight,
//           child: ElevatedButton(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => const HomePageDesktop(),
//                 ),
//               );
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
//                   'Home Page',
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
//         _buildSizedOutlinedButton(
//           EvaIcons.facebook,
//           'Continue with Facebook',
//           outlineButtonStyle,
//           buttonWidth,
//           buttonHeight,
//           iconColor: const Color(0xFF1c49ff),
//         ),
//         _buildSizedOutlinedButton(
//           EvaIcons.google,
//           'Continue with Google',
//           outlineButtonStyle,
//           buttonWidth,
//           buttonHeight,
//           iconColor: Colors.red,
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               "Don't have an account?",
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             GestureDetector(
//               onTap: () {
//                 Navigator.of(context).push(MaterialPageRoute(
//                     builder: (context) => const SignUpChromeScreen()));
//               },
//               child: const Text(
//                 ' Sign up',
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

//   Widget _buildEmailScreen() {
//     final double textFieldWidth = MediaQuery.of(context).size.width * 0.3;

//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           'Sign in to continue',
//           style: TextStyle(fontSize: 40, fontWeight: FontWeight.w500),
//         ),
//         const SizedBox(height: 30),
//         SizedBox(
//           width: textFieldWidth,
//           child: TextField(
//             controller: emailController,
//             decoration: InputDecoration(
//               labelText: 'Email',
//               labelStyle: const TextStyle(color: Colors.grey, fontSize: 16),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                   width: 1.5,
//                 ),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                   width: 1.5,
//                 ),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade500,
//                   width: 1.5,
//                 ),
//               ),
//               contentPadding:
//                   const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         SizedBox(
//           width: textFieldWidth,
//           child: TextField(
//             controller: passwordController,
//             obscureText: _obscurePassword,
//             decoration: InputDecoration(
//               labelText: 'Password',
//               labelStyle: const TextStyle(color: Colors.grey, fontSize: 16),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                   width: 1.5,
//                 ),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                   width: 1.5,
//                 ),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade500,
//                   width: 1.5,
//                 ),
//               ),
//               contentPadding:
//                   const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
//               suffixIcon: IconButton(
//                 icon: Icon(
//                   _obscurePassword
//                       ? Icons.visibility_outlined
//                       : Icons.visibility_off_outlined,
//                   color: Colors.grey,
//                 ),
//                 onPressed: () {
//                   setState(() {
//                     _obscurePassword = !_obscurePassword;
//                   });
//                 },
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         SizedBox(
//           width: textFieldWidth,
//           height: 50,
//           child: ElevatedButton(
//             onPressed: () {
//               // Handle sign-in using emailController.text and passwordController.text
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
//                 Text(
//                   'Sign in',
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
//         const SizedBox(height: 10),
//         Align(
//           alignment: Alignment.center,
//           child: GestureDetector(
//             onTap: () {},
//             child: const Text(
//               'Forgot Password?',
//               style: TextStyle(
//                 color: Color(0xFF1c49ff),
//                 fontSize: 14,
//                 decoration: TextDecoration.underline,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               "Don't have an account?",
//               style: TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//             GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _currentScreen = 'signup';
//                 });
//                 Navigator.of(context).push(MaterialPageRoute(
//                   builder: (context) => const SignUpChromeScreen(),
//                 ));
//               },
//               child: const Text(
//                 ' Sign up',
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

//   Widget _buildSizedOutlinedButton(IconData icon, String label,
//       ButtonStyle style, double width, double height,
//       {Color iconColor = Colors.blue}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: SizedBox(
//         width: width,
//         height: height,
//         child: OutlinedButton.icon(
//           onPressed: () {},
//           icon: Icon(icon, size: 25, color: iconColor),
//           label: Text(
//             label,
//             style: const TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: Color(0xff191919),
//             ),
//           ),
//           style: style,
//         ),
//       ),
//     );
//   }
// }