import 'dart:math';
import 'dart:io';



void main(List<String> arguments) {

  // Constantes del tablero
  const int filas = 6;
  const int columnas = 10;
  
  // Generar el tablero
  // Generar la lista principal(Matriz) que sera el tablero
  // .   = Casilla sin descubrir
  // " " = Casilla descubierta sin minas alrededor
  // 1~8 = Numero de minas adyacentes
  // #   = bandera
  // *   = mina
  List<List<String>> tablero = List.generate(

    // Generar las listas que seran las filas dentro de la lista principal
    filas,
    (_) => List.generate(

      // Generar los strings que seran las columnas dentro de las filas
      columnas, 
      (_) => '·'
    ),
  ); 


  // Generar la lista principal(Matriz) de minas
  // true = Hay mina en esa posicion
  // false = No hay mina en esa posicion
  List<List<bool>> minas = List.generate(

    // Generar las listas que seran las filas dentro de la lista principal
    filas,
    (_) => List.generate(

      // Llenar la lista de flase, mas adelante se 
      // colocaran las minas al azar por cuadrantes
      columnas, (_) => false
      ),
  );

  // Colocar las minas por cuadrantes en la matriz
  // Superior
  // Izquierdo 
  colocarMinas(minas, 0, 3, 0, 5);
  // Derecho
  colocarMinas(minas, 0, 3, 5, 10);
  // Inferior
  // Izquierdo
  colocarMinas(minas, 3, 6, 0, 5);
  // Derecho
  colocarMinas(minas, 3, 6, 5, 10);

  // Variables de la partida
  bool esPrimeraJugada = true;
  bool mostrarMinas = false;
  bool haPerdut = false;
  bool haGuanyat = false;
  int movimientos = 0;

  // Bucle principal de la partida, que se ejecuta mientras no haya perdido 
  while (!haPerdut && !haGuanyat) {

    // Mostrar el tablero por pantalla
    mostrarTablero(tablero, minas, mostrarMinas);
  
    // Pedir el comando al usuario
    ResultadoComando resultado = leerComando(
      tablero,
      minas,
      esPrimeraJugada,
      mostrarMinas,
    );
  
    // Asignarle el valor de si ha perdido y de mostrar 
    // las minas del resultato que da el comando del usuario
    haPerdut = resultado.haPerdut;
    mostrarMinas = resultado.mostrarMinas;
  
    // Si el resultado del comando es que ha realizado movumiento, 
    // se suma 1 a el numero de movimientos y 
    // se actualiza primera jugada a false
    if (resultado.haRealizadoMovimiento) {
      movimientos++;
      esPrimeraJugada = false;
    }
  
    // Comprobar si se ha ganado y actualizar la variable
    if (!haPerdut) {
      haGuanyat = comprobarVictoria(tablero, minas);
    }
  }

  // Mostrar el tablero con todas las minas al acabar
  mostrarTableroFinal(tablero, minas);

  // Texto si se pierde la partida
  if (haPerdut) {
    print('¡Has perdido!');

  // Texto si se gana la partida
  } else if (haGuanyat) {
    print('¡Has ganado!');
  }

  // Poner el numero de movimientos hechos
  print('Número de movimientos: $movimientos');
}

// Funcion para colocar las minas entre ciertas filas y columnas del tablero
void colocarMinas(
  List<List<bool>> minas,
  int filaInicio,
  int filaFin,
  int columnaInicio,
  int columnaFin,
) {

  // Crear el generador de numeros y el contador de minas
  Random generadorAzar = Random();
  int colocadas = 0;

  // Bucle para colocar solo 2 minas entre las filas y columnas
  while (colocadas < 2) {

    // Seleccionar la fila y la columna donde habra una mina
    int fila = filaInicio + generadorAzar.nextInt(filaFin - filaInicio);
    int columna = columnaInicio + generadorAzar.nextInt(columnaFin - columnaInicio);

    // Condicion para ver si en la posicion seleccionada al azar habia una mina
    if (!minas[fila][columna]) {

      // Si no hay ninguna mina, poner una mina alli 
      // y sumar la cantidad de minas en 1 al contador
      minas[fila][columna] = true;
      colocadas++;
    }
  }
}

// Funcion para contar las minas que hay alrededor de la casilla seleccionada
int contarMinasAdyacentes(
  List<List<bool>> minas,
  int fila,
  int columna,
) {

  // Crear el contador de minas
  int contador = 0;

  // Comprobar las casillas en un cuadrado 3x3
  // Bucle para revisar las filas
  for (
    int desplazamientoFila = -1; 
    desplazamientoFila <= 1; 
    desplazamientoFila++
  ) {

    // Bucle para revisar las columnas
    for (
      int desplazamientoColumna = -1; 
      desplazamientoColumna <= 1; 
      desplazamientoColumna++
    ) {

      // Condicion para no revisar la casilla central
      if (desplazamientoFila == 0 && desplazamientoColumna == 0) {
        continue;
      }

      // Calcular la posicion que queremos comprobar
      int nuevaFila = fila + desplazamientoFila;
      int nuevaColumna = columna + desplazamientoColumna;

      // Comprobar que la posicion este dentro del tablero
      if (
        nuevaFila >= 0 &&
        nuevaFila < minas.length &&
        nuevaColumna >= 0 &&
        nuevaColumna < minas[0].length
      ) {

        // Comprobamos si hay una mina
        if (minas[nuevaFila][nuevaColumna]) {
          contador++;
        }
      }
    }
  }

  // Devolver la cantidad de minas que hay alrededor de la casilla
  return contador;
}

// Funcion para mostrar el estado actual del tablero
void mostrarTablero(
  List<List<String>> tablero,
  List<List<bool>> minas,
  bool mostrarMinas,
) {

  // Lista de letras que apareceran en el borde de las filas
  List<String> letras = ['A', 'B', 'C', 'D', 'E', 'F'];

  // Añadir la esquina superior izquierda para que los numeros
  // de las columnas se vean en la posicion adequada
  stdout.write(' ');

  // Mostrar números de las columnas
  for (int columna = 0; columna < tablero[0].length; columna++) {
    stdout.write(columna);
  }

  // Si el truco está activado, mostrar también la cabecera del segundo tablero
  if (mostrarMinas) {

    // Poner separacion
    stdout.write('      ');

    // Mostrar números de las columnas
    for (int columna = 0; columna < tablero[0].length; columna++) {
      stdout.write(columna);
    }
  }

  // Salto de linea para pasar a la siguiente fila
  print('');

  // Bucle para recorrer las filas
  for (int fila = 0; fila < tablero.length; fila++) {

    // Poner las letras de las filas al borde de cada 
    // fila en el tablero normal
    stdout.write(letras[fila]);

    // Bucle para recorrer las columnas en el tablero normal
    for (int columna = 0; columna < tablero[fila].length; columna++) {

      // Imprimir las casillas por pantalla del tablero normal
      stdout.write(tablero[fila][columna]);
    }

    // Si el truco está activado, mostrar el segundo tablero
    if (mostrarMinas) {

      // Poner separacion
      stdout.write('     ');

      // Poner la letra que corresponde en el borde de cada 
      // fila en el segundo tablero
      stdout.write(letras[fila]);

      // Bucle para recorrer las columnas en el segundo tablero
      for (int columna = 0; columna < tablero[fila].length; columna++) {

        // Si en la casilla que estamos poniendo hay una mina 
        // diferenciarla del resto de casillas
        if (minas[fila][columna]) {
          stdout.write('*');

        // Si no hay mina, poner lo mismo que hay en esa casilla 
        // en el tablero normal en el segundo tablero
        } else {
          stdout.write(tablero[fila][columna]);
        }
      }
    }

    // Salto de linea para pasar a la siguiente fila
    print('');
  }
}

// Funcion para mostrar el tablero que se vera al final de cada partida
void mostrarTableroFinal(
  List<List<String>> tablero,
  List<List<bool>> minas,
) {

  // Lista de letras que apareceran en el borde de las filas
  List<String> letras = ['A', 'B', 'C', 'D', 'E', 'F'];

  // Añadir la esquina superior izquierda para que los numeros
  // de las columnas se vean en la posicion adequada
  stdout.write(' ');

  // Mostrar números de las columnas
  for (int columna = 0; columna < tablero[0].length; columna++) {
    stdout.write(columna);
  }

  // Salto de linea para pasar a la siguiente fila
  print('');

  // Bucle para recorrer las filas
  for (int fila = 0; fila < tablero.length; fila++) {

    // Poner las letras de las filas al borde de cada fila
    stdout.write(letras[fila]);

    // Bucle para recorrer las columnas
    for (int columna = 0; columna < tablero[fila].length; columna++) {

      // Si en la casilla que estamos poniendo hay una mina 
      // diferenciarla del resto de casillas
      if (minas[fila][columna]) {
        stdout.write('*');

      // Si no hay mina, poner lo mismo que hay en esa casilla en el tablero normal
      } else {
        stdout.write(tablero[fila][columna]);
      }
    }

    // Salto de linea para pasar a la siguiente fila
    print('');
  }
}

// Funcion para destapar las casillas y comprobar si una mina explota
bool destaparCasilla(
  List<List<String>> tablero,
  List<List<bool>> minas,
  int fila,
  int columna,
  bool esPrimeraJugada,
  bool esJugadaUsuario,
) {

  // Comprobacion si la casilla es valida
  if (
    fila < 0 ||
    fila >= tablero.length ||
    columna < 0 ||
    columna >= tablero[0].length ||
    tablero[fila][columna] != '·'
  ) {
    return false;
  }

  // Comprobar si en la casilla seleccionada hay una mina
  if (minas[fila][columna]) {

    // Mover la mina a otra posición
    if (esPrimeraJugada) {
      moverMina(minas, fila, columna);
      
    // Si el jugador ha seleccionado la mina explota
    } else if (esJugadaUsuario) {
      return true;

    // La funcion esta descubriendo la casilla durante la recursividad,
    // a si que no hace nada
    } else {
      return false;
    }
  }

  // Contar las minas adyacentes
  int numeroMinas = contarMinasAdyacentes(minas, fila, columna);

  // Actualizar el tablero
  // Si no hay ninguna mina adyacente, vaciar la casilla
  if (numeroMinas == 0) {
    tablero[fila][columna] = ' ';

  // Si hay una o mas minas adyacentes, poner el numero de minas en la casilla
  } else {
    tablero[fila][columna] = numeroMinas.toString();
  }

  // Si la casilla no tiene minas alrededor, descubrir sus 8 adyacentes
  if (numeroMinas == 0) {
      
    // Ir moviendose por las filas adyacentes
    for (
      int desplazamientoFila = -1;
      desplazamientoFila <= 1;
      desplazamientoFila++
    ) {
        
      // Ir moviendose por las columnas adyacentes
      for (
        int desplazamientoColumna = -1;
        desplazamientoColumna <= 1;
        desplazamientoColumna++
      ) {
          
        // Llamar a esta misma funcion para repetir 
        // el proceso con todas las casillas adyacentes
        destaparCasilla(
          tablero,
          minas,
          fila + desplazamientoFila,
          columna + desplazamientoColumna,
          false,
          false,
        );
      }
    }
  }

  // Si no ha habido ninguna explosion en todo el proceso,
  // devolver false indicando que no ha explotado ninguna mina
  return false;
}

// Funcion por si la primera posicion seleccionada es una mina, cambiarla de ubicacion
void moverMina(
  List<List<bool>> minas,
  int fila,
  int columna,
) {

  // Eliminar la mina de la posicion original
  minas[fila][columna] = false;

  // Variables para comprobar el cuadrante de la bomba que se movera
  int filaInicio;
  int filaFin;
  int columnaInicio;
  int columnaFin;

  // Comprobacion del cuadrante de la fila
  // Arriba
  if (fila < 3) {
    filaInicio = 0;
    filaFin = 3;
  //Abajo
  } else {
    filaInicio = 3;
    filaFin = 6;
  }

  // Comprobacion del cuadrante de la columna
  // Izquierda
  if (columna < 5) {
    columnaInicio = 0;
    columnaFin = 5;
  // Derecha
  } else {
    columnaInicio = 5;
    columnaFin = 10;
  }

  // Crear el generador de numeros y las variables con la nueva posicion de la mina
  Random random = Random();
  int nuevaFila;
  int nuevaColumna;

  // Bucle para conseguir la nueva posicion de la mina
  do {
    // Conseguir una posicion al azar dentro del tablero, 
    // determinada por el cuadrante de la mina original
    nuevaFila = filaInicio + random.nextInt(filaFin - filaInicio);
    nuevaColumna = columnaInicio + random.nextInt(columnaFin - columnaInicio);

  // Repetir el proceso hasta encontrar una casilla que este libre
  // y que no sea la original que hemos vaciado
  } while (
    minas[nuevaFila][nuevaColumna] ||
    (nuevaFila == fila && nuevaColumna == columna)
  );

  // Cuando encuentre una que este libre, coloca alli la mina
  minas[nuevaFila][nuevaColumna] = true;
}

// Metodo para poner o quitar banderas del tablero
void gestionarBandera(
  List<List<String>> tablero,
  int fila,
  int columna,
) {

  // Si no habia una bandera marcada en la casilla, cambiar esa casilla a una bandera
  if (tablero[fila][columna] == '·') {
    tablero[fila][columna] = '#';

  // Si habia una bandera marcada en la casilla, cambiar esa bandera a una casilla normal
  } else if (tablero[fila][columna] == '#') {
    tablero[fila][columna] = '·';
  }
}

// Funcion para gestionar las trampas (mostrar las minas en el tablero)
bool gestionarTrampas(bool mostrarMinas) {
  if (mostrarMinas == false) {
    mostrarMinas = true;
    print('Trampas activadas.');
  } else {
    mostrarMinas = false;
    print('Trampas desactivadas.');
  }

  return mostrarMinas;
}

// Funcion para mostrar los comandos disponibles para ejecutar en el juego
void mostrarAyuda() {
  print('''
COMANDOS DISPONIBLES:

A0 - Destapar la casilla A0.
A0 flag - Poner o quitar una bandera.
A0 bandera - Poner o quitar una bandera.

cheat / trampes - Mostrar u ocultar las minas.
help / ajuda - Mostrar esta lista de comandos.
''');
}

// Funcion para leer la accion que quiere ejecutar el usuario
ResultadoComando leerComando(
  List<List<String>> tablero,
  List<List<bool>> minas,
  bool esPrimeraJugada,
  bool mostrarMinas,
) {

  // Texto de entrada
  print('Introduce un comando:');

  // Leer el texto que ponga el usuario
  String? entrada = stdin.readLineSync();

  // Si no hay nada en la entrada, devolver false 
  // porque no es una accion que pueda acabar con la partida
  if (entrada == null) {
    print('No has introducido ningún comando.');
    return ResultadoComando(false, mostrarMinas, false);
  }

  // Procesar el texto que ha introducido el usuario,
  // 1. trim() quita los espacios al principio y final
  // 2. toLowerCase() combierte toda la entrada a minusculas
  entrada = entrada.trim().toLowerCase();

  // Si el string de la entrada esta vascio, devolver false 
  // porque no es una accion que pueda acabar con la partida
  if (entrada.isEmpty) {
    print('No has introducido ningún comando.');
    return ResultadoComando(false, mostrarMinas, false);
  }

  // Detectar los comandos que introduzca el usuario
  // Comando de para hacer trampas
  if (entrada == 'cheat' || entrada == 'trampes') {
    mostrarMinas = gestionarTrampas(mostrarMinas);

    // Devolver false porque no es una accion que pueda acabar con la partida
    return ResultadoComando(false, mostrarMinas, false);

  // Comando para ver la lista de comandos
  } else if (entrada == 'help' || entrada == 'ajuda') {
    mostrarAyuda();

    // Devolver false porque no es una accion que pueda acabar con la partida
    return ResultadoComando(false, mostrarMinas, false);

  // Si no es ningun comando especial, pasamos a separarlos 
  // para detectar si selecciona casilla, pone bandera o simplemente no se detecta
  } else {

    // Separar el comando para poder detectar si es seleccionar casilla o poner bandera 
    List<String> partes = entrada.split(RegExp(r'\s+'));

    // Si el usuario escirbe mas de 2 partes, poner que el comando no es correcto
    if (partes.length > 2) {
      print('Comando incorrecto.');

      // Devolver false porque no es una accion que pueda acabar con la partida
      return ResultadoComando(false, mostrarMinas, false);
    }

    // Coger el string de la posicion en una variable
    String posicion = partes[0];

    // Comprobar que la posicion sean 2 caracteres exactos, si no poner que es incorrecta
    if (posicion.length != 2) {
      print('Posición incorrecta. Ejemplo: C3');

      // Devolver false porque no es una accion que pueda acabar con la partida
      return ResultadoComando(false, mostrarMinas, false);
    }

    // Para detectar la posicion de la fila, tenemos una lista con todas las filas en sus 
    // indices correspondientes, y buscamos el primer carater de la posicion, pasandolo a mayusculas, 
    // dentro de la lista i cogemos su indice, el cual es la posicion en el tablero
    List<String> letras = ['A', 'B', 'C', 'D', 'E', 'F'];
    int fila = letras.indexOf(posicion[0].toUpperCase());

    // Comprobante de la fila, por si el usuario no ha introducido una valida y indicarselo al usuario
    if (fila == -1) {
      print('La fila no existe.');

      // Devolver false porque no es una accion que pueda acabar con la partida
      return ResultadoComando(false, mostrarMinas, false);
    }

    // Coger el ultimo caracter del string que es la columna y tratar de pasarlo de string a int
    int? columna = int.tryParse(posicion.substring(1));

    // Comprobante de la columna, por si el usuario no ha introducido una valida y indicarselo al usuario
    if (columna == null || columna < 0 || columna > 9) {
      print('La columna debe ser un número entre 0 y 9.');

      // Devolver false porque no es una accion que pueda acabar con la partida
      return ResultadoComando(false, mostrarMinas, false);
    }

    // Detectar si el comando tiene dos partes
    if (partes.length == 2) {

      // Si la segunda parte del comando detecta que es para colocar una bandera, 
      // llama a la funcion que se encarga de ello
      if (partes[1] == 'flag' || partes[1] == 'bandera'){
        gestionarBandera(tablero, fila, columna);

        // Devolver false porque no es una accion que pueda acabar con la partida
        return ResultadoComando(false, mostrarMinas, false);

      // Si la segunda parte del comando no se detecta el comando de bandera, 
      // indicarle al usario que es incorrecto
      } else {
        print('Acción incorrecta. Utiliza flag o bandera.');

        // Devolver false porque no es una accion que pueda acabar con la partida
        return ResultadoComando(false, mostrarMinas, false);
      }

    // Si no se detecta que el comando tenga dos partes, se llama a la funcion para destapar la casilla
    } else {

      // Comprobar si la casilla tiene una bandera
      if (tablero[fila][columna] == '#') {
        gestionarBandera(tablero, fila, columna);
      }

      // Si la casilla esta oculta al destapar la casilla y devolver ese resultado      
      if (tablero[fila][columna] == '·') {

        // Obtener el resultado de destapar la casilla, si explota, devuelve true
        bool haPerdut = destaparCasilla(
          tablero,
          minas,
          fila,
          columna,
          esPrimeraJugada,
          true,
        );
        
        // Devolver el resultado de destapar la casilla
        return ResultadoComando(haPerdut, mostrarMinas, true);

      // Si la casilla no esta oculta, devolver false porque no es una 
      // accion que pueda acabar con la partida
      } else {
        return ResultadoComando(false, mostrarMinas, false);
      }
    }
  }
}

// Clase para gestionar los resultados de leer comando
class ResultadoComando {
  bool haPerdut;
  bool mostrarMinas;
  bool haRealizadoMovimiento;

  ResultadoComando(
    this.haPerdut,
    this.mostrarMinas,
    this.haRealizadoMovimiento,
  );
}

// Metodo para comprobar si se ha ganado la partida
bool comprobarVictoria(
  List<List<String>> tablero,
  List<List<bool>> minas,
) {

  // Recorrer las filas del tablero
  for (int fila = 0; fila < tablero.length; fila++) {

    // Recorrer las columnas del tablero
    for (int columna = 0; columna < tablero[fila].length; columna++) {

      // Comprobar si la casilla actual no tiene una mina y esta sin descrubrir
      // y delvolver que no se ha ganado si se cumple la condicion
      if (
        !minas[fila][columna] && (
          tablero[fila][columna] == '·'  || 
          tablero[fila][columna] == '#'
        )
      ) {
        return false;
      }
    }
  }

  // Si el bucle ha acabado y no hay mas casillas por descubrir
  // devolver que se ha ganado la partida
  return true;
}