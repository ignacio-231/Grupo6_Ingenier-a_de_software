import 'package:flutter/material.dart';
import 'package:pokedex/core/text_styles.dart';

class filtroTipo extends StatelessWidget {
  final String filtroSeleccionado;
  final List<String> opciones;
  final void Function(String) funcionSeleccion;

  const filtroTipo({
    super.key,
    required this.filtroSeleccionado,
    required this.opciones,
    required this.funcionSeleccion
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton(
      style: TextStyles.menu,
      dropdownColor: Color.fromARGB(248, 73, 143, 32),
      focusColor: Color.fromARGB(248, 73, 143, 32),
      value: filtroSeleccionado,
      items: opciones.map((String valor){
        return DropdownMenuItem<String>(
          value: valor,
          child: Text(valor),
        );
      }).toList(), 
      onChanged: (String? newValue) {
        if(newValue != null){
          funcionSeleccion(newValue);
        }
      });
  }
}