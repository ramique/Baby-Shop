import 'package:baby_shop/firebase_options.dart';
import 'package:baby_shop/screens/admin/admin_dashboard.dart';
import 'package:baby_shop/screens/home.dart';
import 'package:baby_shop/screens/login.dart';
import 'package:baby_shop/services/auth_services.dart';
import 'package:baby_shop/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main()async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Supabase.initialize(
    url: "https://ynqucyysoybcwsknrlsg.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlucXVjeXlzb3liY3dza25ybHNnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQzOTE5ODQsImV4cCI6MjA3OTk2Nzk4NH0.vG5XRmz5JcSfX31tlyUknAvnsVBYu152FK3HrN3eKfg",
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final AuthServices _authServices = AuthServices();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: appTheme,

      debugShowCheckedModeBanner: false,

      home: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),

        builder: (context, result) {
          if (result.hasData) {
            // User is logged in, check their role (User vs Admin)
            return FutureBuilder(
              future: _authServices.getCurrentuserdata(),
              builder: (context, userResult) {
                if (userResult.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                } else {
                  if (userResult.data != null &&
                      userResult.data!['userType'] == 0) {
                    return Home();
                  } else {
                    return AdminDashboard();
                  }
                }
              },
            );
          } else {
            // User is NOT logged in. Show Login Screen.
            return LoginScreen();
          }
        },
      ),
    );
  }
}
