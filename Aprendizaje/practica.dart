import 'dart:io';

class Colaborador {
  String _nombreCompleto;
  double _aporte;
  int _tipoColaborador;

  Colaborador(this._nombreCompleto, this._aporte, this._tipoColaborador);

  String getnombreCompleto() => _nombreCompleto;
  double getaporte() => _aporte;
  int gettipoColaborador() => _tipoColaborador;

  @override
  String toString() {
    return '{"Nombre": "$_nombreCompleto", "Aporte": $_aporte, "Tipo": $_tipoColaborador}';
  }
}

class Recolecta {
  List<Colaborador> _colaboradores = [];
  double _montorecaudar;
  double _balance = 0;

  Recolecta(this._montorecaudar);

  void addColaborador(Colaborador colaborador) {
    _colaboradores.add(colaborador);
    _balance += colaborador.getaporte();
  }

  bool finalizada() => _balance >= _montorecaudar;

  List<Colaborador> generosos() {
    return _colaboradores.where((c) => c.getaporte() > 10000).toList();
  }

  double recaudosGenerosos() {
    double total = 0;
    for (var c in generosos()) {
      total += c.getaporte();
    }
    return total;
  }

  double promedioGenerosos() {
    if (generosos().isEmpty) return 0;
    return recaudosGenerosos() / generosos().length;
  }

  double recaudoPorTipo(int tipo) {
    double total = 0;
    for (var c in _colaboradores) {
      if (c.gettipoColaborador() == tipo) {
        total += c.getaporte();
      }
    }
    return total;
  }

  double totalGeneral() => _balance;
}

void main() {
  Recolecta r = Recolecta(50000);

  while (!r.finalizada()) {
    print('Ingrese su nombre:');
    String nombre = stdin.readLineSync()!;

    print('Monto a aportar:');
    double aporte = double.parse(stdin.readLineSync()!);

    print('Tipo (1=Aprendiz, 2=Instructor):');
    int tipo = int.parse(stdin.readLineSync()!);

    r.addColaborador(Colaborador(nombre, aporte, tipo));
    print('Balance actual: ${r.totalGeneral()}');
  }

  print('\n--- RESULTADOS ---');
  print('Total generosos: ${r.recaudosGenerosos()}');
  print('Promedio generosos: ${r.promedioGenerosos()}');
  print('Total aprendices: ${r.recaudoPorTipo(1)}');
  print('Total instructores: ${r.recaudoPorTipo(2)}');
  print('Total general: ${r.totalGeneral()}');
}