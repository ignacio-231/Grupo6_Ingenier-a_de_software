// ignore: file_names
enum Generaciones {
  noGeneracion("Todas",0,0),
  generacion1("1ª Generacion",1,151),
  generacion2("2ª Generacion",152,251),
  generacion3("3ª Generacion",252,386),
  generacion4("4ª Generacion",387,493),
  generacion5("5ª Generacion",494,649),
  generacion6("6ª Generacion",650,721),
  generacion7("7ª Generacion",722,809),
  generacion8("8ª Generacion",810,905),
  generacion9("9ª Generacion",906,1025);

  final String name;
  final int min;
  final int max;

  const Generaciones(this.name,this.min,this.max);
}