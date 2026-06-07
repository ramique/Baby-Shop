import 'package:baby_shop/screens/aboutus.dart';
import 'package:baby_shop/screens/favourite.dart';
import 'package:baby_shop/screens/feedback.dart';
import 'package:baby_shop/screens/home.dart';
import 'package:baby_shop/screens/login.dart';
import 'package:baby_shop/screens/profile.dart';
import 'package:baby_shop/screens/user_orders_screen.dart';
import 'package:baby_shop/services/auth_services.dart';
import 'package:flutter/material.dart';

class MyDrawer extends StatelessWidget {
  MyDrawer({super.key});

  final AuthServices _authServices = AuthServices();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 240,
      child: Column(
        children: [
          //Header
          FutureBuilder(
            future: _authServices.getCurrentuserdata(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (!snapshot.hasData) {
                return Center(child: Text("Data not Found"));
              } else {
                return _customheader(
                  'images/profile1.jpg',
                  snapshot.data!['name'],
                  snapshot.data!['email'],
                );

                //   return UserAccountsDrawerHeader(
                //     currentAccountPicture: CircleAvatar(
                //     backgroundImage: AssetImage("images/profile1.jpg"),
                //   ),
                //   accountName: Text(snapshot.data!['name']),
                //   accountEmail: Text(snapshot.data!['email']),
                //   decoration: BoxDecoration(color: Colors.green),
                // );
              }
            },
          ),

          //body
          Expanded(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.home_outlined),
                  title: Text("Home"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Home()),
                    );
                  },
                ),

                ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text("Profile"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileScreen()),
                    );
                  },
                ),

                ListTile(
                  leading: Icon(Icons.favorite_outline),
                  title: Text("Favorites"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => FavoritesScreen()),
                    );
                  },
                ),

                ListTile(
                  leading: Icon(Icons.receipt_outlined),
                  title: Text("Orders"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => UserOrdersScreen()),
                    );
                  },
                ),

                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text("About us"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Aboutus()),
                    );
                  },
                ),

                ListTile(
                  leading: Icon(Icons.feedback_outlined),
                  title: Text("Feedback"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeedbackScreens(),
                      ),
                    );
                  },
                ),

                Spacer(),

                ListTile(
                  leading: Icon(Icons.logout),
                  title: Text("Sign out"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () => showSignoutDialoge(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //Custom Drawer header

  Widget _customheader(String imagePath, name, email) {
    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.green,
      child: Column(
        spacing: 3,
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          SizedBox(height: 20,),
          //picture
          CircleAvatar(
            radius: 45,
            backgroundColor: Colors.green.shade700,
            child: Text(
              name[0].toUpperCase(),
              style: TextStyle(fontSize: 32, color: Colors.white),
            ),
          ),
          SizedBox(height: 5,),

          //name
          Text(
            name,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w400,
            ),
          ),

          //email
          Text(
            email,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),

          SizedBox(height: 5,)
        ],
      ),
    );
  }

  //  logout
  showSignoutDialoge(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(25),
          ),
          title: Text("Signout"),
          content: Text("Are you sure you want to signout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                _authServices
                    .logoutUser()
                    .then((value) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (route) => false,
                      );
                    })
                    .catchError((error) {
                      print(error);
                    });
              },
              child: Text("Yes"),
            ),
          ],
        );
      },
    );
  }
}
