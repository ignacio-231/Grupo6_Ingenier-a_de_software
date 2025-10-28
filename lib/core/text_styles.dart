import 'package:flutter/material.dart';

class TextStyles {
  // Usar color oscuro por defecto para legibilidad sobre fondos claros
  static const TextStyle bodyText = TextStyle(
    color: Colors.black87,
    fontSize: 18,
  );

  static const TextStyle titleText = TextStyle(
    fontFamily: 'Courier',
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  // Opcionales útiles
  static const TextStyle subtitle = TextStyle(
    fontFamily: 'Courier',
    fontSize: 14,
    color: Colors.black54,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: Colors.black45,
  );

  static const TextStyle menu = TextStyle(
    color: Color.fromARGB(183, 255, 255, 255),
    fontFamily: 'menuFont',
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

}
