import 'package:flutter/material.dart';

ThemeData appTheme = ThemeData(

  //textfields
  inputDecorationTheme: InputDecorationThemeData(
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.grey,width: 1)
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.green,width: 3)
    ),

    fillColor: Colors.green.shade300,
    filled: true
  ),

  //buttons
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      textStyle: TextStyle(fontSize: 17),
    )
  )
);
