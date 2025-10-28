import 'package:flutter/material.dart';
import "package:pokedex/Generaciones.dart";
import 'package:pokedex/core/text_styles.dart';



class filtroGeneracion extends StatelessWidget {
  final Generaciones filtroSeleccionado;
  final List<Generaciones> opciones = const [
    Generaciones.noGeneracion,
    Generaciones.generacion1,
    Generaciones.generacion2,
    Generaciones.generacion3,
    Generaciones.generacion4,
    Generaciones.generacion5,
    Generaciones.generacion6,
    Generaciones.generacion7,
    Generaciones.generacion8,
    Generaciones.generacion9,];
  final void Function(Generaciones) funcionSeleccion;

  const filtroGeneracion({
    super.key,
    required this.filtroSeleccionado,
    required this.funcionSeleccion
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton(
      style: TextStyles.menu,
      dropdownColor: Color.fromARGB(248, 73, 143, 32),
      focusColor: Color.fromARGB(248, 73, 143, 32),
      value: filtroSeleccionado,
      items: opciones.map((Generaciones valor){
        return DropdownMenuItem<Generaciones>(
          value: valor,
          child: Text(valor.name),
        );
      }).toList(), 
      onChanged: (Generaciones? newValue) {
        if(newValue != null){
          funcionSeleccion(newValue);
        }
      });
  }
}