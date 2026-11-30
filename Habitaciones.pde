// Dados para candado / interruptor
float DADO_BASE = 60;
float DADO_POR_PUERTA = 0.8;
int UMBRAL_CANDADO = 40;
int UMBRAL_INTERRUPTOR = 70;
int UMBRAL_AMBAS   = 90;
// Contenido de un cajon
float PROB_LINTERNA = 0.007;
float PROB_STAMINA = 0.015;
float PROB_GANZUA = 0.02;
float PROB_ENCENDEDOR = 0.02;
float PROB_PILA = 0.03;
float PROB_ORO = 0.17;

int sortearContenidoCajon() {
  float r = random(1);
  float acum = PROB_TIMOTHY;
  if (r < acum) return 4;
  acum += PROB_LINTERNA;
  if (r < acum) return 9;
  acum += PROB_STAMINA;
  if (r < acum) return 8;
  acum += PROB_GANZUA;
  if (r < acum) return 7;
  acum += PROB_ENCENDEDOR;
  if (r < acum) return 6;
  acum += PROB_PILA;
  if (r < acum) return 5;
  acum += probCurita();
  if (r < acum) return 3;
  acum += PROB_ORO;
  if (r < acum) return 1;
  return 0;
}

// Contenido de un cofre
int sortearContenidoCofre(int i) {
  if (i == 0 && random(1) < 0.9) return 1;
  float r = random(100);
  if (r < 25) return 3;
  if (r < 43) return 5;
  if (r < 58) return 6;
  if (r < 70) return 7;
  if (r < 80) return 8;
  if (r < 85.5) return 9;
  if (r < 86) return 4;
  if (r < 99) return 1;
  return 0;
}

int sortearMontoCofre() {
  float r = random(1);
  if (r < 0.4) return 25;
  if (r < 0.75) return 50;
  return 75;
}

// Monto de oro
int sortearMonto() {
  float r = random(1);
  if (r < 0.35) return 5;
  if (r < 0.65) return 10;
  if (r < 0.85) return 25;
  if (r < 0.95) return 50;
  return 75;
}

// Curitas
float PROB_CURITA_BASE = 0.03;
float PROB_CURITA_MAX  = 0.08;

float probCurita() {
  float falta = 1 - constrain(jugador.vida / 100.0, 0, 1);
  return lerp(PROB_CURITA_BASE, PROB_CURITA_MAX, falta);
}

// Colores de los libros
String[] NOMBRE_COLOR_LIBRO = { "ROJO", "AZUL", "VERDE", "AMARILLO", "VIOLETA", "NARANJA", "CELESTE", "ROSA" };

int colorDeLibro(int c) {
  if (c == 0) return color(200, 50, 45);
  if (c == 1) return color(60, 110, 200);
  if (c == 2) return color(60, 170, 80);
  if (c == 3) return color(235, 200, 50);
  if (c == 4) return color(150, 80, 190);
  if (c == 5) return color(235, 125, 40);
  if (c == 6) return color(80, 200, 215);
  return color(235, 120, 170);
}

// Cajones y biblioteca
float PROB_CAJON = 0.5;
float PROB_COFRE = 0.4;
int PUERTA_BIBLIOTECA = 25;
int LIBROS_NECESARIOS = 5;
int CANT_ESTANTES = 10;
int CANT_COLORES = 8;
float ESCALA_PUERTA_GRANDE = 1.75;

// Crear plantillas
void crearPlantillas() {
  plantillas = new Habitacion[5];
  for (int i = 0; i < plantillas.length; i++) {
    plantillas[i] = new Habitacion(i);
  }
  biblioteca = new Habitacion(5);
  antesBiblioteca = new Habitacion(6);
  tienda = new Habitacion(7);
}

// Cambiar de habitacion
void cambiarHabitacion() {
  cerrarEncuentrosHabitacion();
  sonar(sPuertaAbrir);
  rushAnterior = 3;
  contadorHabitaciones++;
  jugador.posicion.x = 50;
  jugador.enSegundoPiso = false;
  jugador.posicion.y = suelo.y - jugador.h;
  jugador.velocidad.set(0, 0);

  tieneLlave = false;
  tienePapel = false;
  viendoNotas = false;
  ingresandoCodigo = false;
  jugador.capaFondo = false;
  jugador.framesEscondido = 0;
  llaveAgarrada = false;

  int idx = int(random(0, plantillas.length));
  while (idx == ultimaPlantilla && plantillas.length > 1) {
    idx = int(random(0, plantillas.length));
  }
  ultimaPlantilla = idx;

  figure.reiniciar();
  screech.reiniciar();
  habitacionOscura = false;
  librosJuntados = 0;
  colorEncontrado = new boolean[CANT_COLORES];
  if (contadorHabitaciones == PUERTA_BIBLIOTECA) {
    hab = biblioteca;
    hab.generarBiblioteca();
    rush.prepararHabitacion(false);
    figure.prepararBiblioteca();
    puerta = hab.puerta;
    habitacionTieneCandado = false;
    cinematicaTipo = 0;
    CINEMATICA_DURACION = 300;
    cinematicaT = 0;
    jugador.moviendoIzq = false;
    jugador.moviendoDer = false;
    return;
  }

  if (contadorHabitaciones == PUERTA_BIBLIOTECA - 1) {
    hab = antesBiblioteca;
    hab.generarAntesBiblioteca();
    rush.prepararHabitacion(false);
    puerta = hab.puerta;
    habitacionTieneCandado = false;
    return;
  }

  if (contadorHabitaciones == PUERTA_BIBLIOTECA + 1) {
    hab = tienda;
    hab.generarTienda();
    rush.prepararHabitacion(false);
    puerta = hab.puerta;
    habitacionTieneCandado = false;
    cinematicaTipo = 1;
    CINEMATICA_DURACION = 180;
    cinematicaT = 0;
    jugador.moviendoIzq = false;
    jugador.moviendoDer = false;
    return;
  }

  boolean conRush = random(1) < probRush(contadorHabitaciones);
  hab = plantillas[idx];
  hab.generar(contadorHabitaciones, conRush);
  rush.prepararHabitacion(conRush && hab.hayArmarioAlcanzable());

  puerta = hab.puerta;
  habitacionTieneCandado = hab.tieneCandado;

  // oscuridad y Screech
  habitacionOscura = random(1) < probOscura(contadorHabitaciones);
  if (habitacionOscura) sonar(sOscuridad);
  screech.prepararHabitacion(habitacionOscura);

}

boolean solapa(float ax, float ay, float aw, float ah,
               float bx, float by, float bw, float bh, float margenX) {
  return ax < bx + bw + margenX && ax + aw > bx - margenX &&
         ay < by + bh && ay + ah > by;
}

// Clase Zona
class Zona {
  float x1, x2, y;
  boolean detrasReja;

  Zona(float x1, float x2, float y, boolean detrasReja) {
    this.x1 = x1; this.x2 = x2; this.y = y; this.detrasReja = detrasReja;
  }
}

// Clase Cuadro
class Cuadro {
  float x, y, w, h;
  PImage img;
  int numero = -1;
  boolean visible = true;

  // Nombre
  String nombre() {
    return (numero >= 0) ? nombreCuadros[numero] : "";
  }

  // Esta cerca?
  boolean cerca(Jugador j) {
    return visible && j.posicion.x < x + w && j.posicion.x + j.w > x &&
           j.posicion.y < y + h + 100 && j.posicion.y + j.h > y;
  }
  Cuadro(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  // Sortear
  void sortear() {
    numero = int(random(0, imgCuadros.length));
    img = imgCuadros[numero];
  }

  // Dibujar
  void dibujar() {
    if (!visible) return;
    if (img == null || img.width <= 0) {
      noFill();
      stroke(255, 127, 39);
      strokeWeight(5);
      rect(x + 2, y + 2, w - 4, h - 4);
      noStroke();
      return;
    }

    float margen = 8;
    float disponibleW = w - 2 * margen;
    float disponibleH = h - 2 * margen;
    float proporcion = img.width / (float) img.height;
    float pw = disponibleH * proporcion;
    float ph = disponibleH;
    if (pw > disponibleW) {
      pw = disponibleW;
      ph = disponibleW / proporcion;
    }
    float px = x + (w - pw) / 2;
    float py = y + (h - ph) / 2;
    noStroke();
    fill(58, 34, 12);
    rect(px - margen, py - margen, pw + 2 * margen, ph + 2 * margen);
    fill(168, 120, 46);
    rect(px - margen + 3, py - margen + 3, pw + 2 * margen - 6, ph + 2 * margen - 6);
    fill(20);
    rect(px - 3, py - 3, pw + 6, ph + 6);
    image(img, px, py, pw, ph);
  }
}

// Clase Habitacion
class Habitacion {
  int tipo;

  PlataformaAlta plataforma;
  Escalera[] escaleras = new Escalera[0];
  Pared[] paredes = new Pared[0];
  CarritoObstaculo[] carritos = new CarritoObstaculo[0];
  Cuadro[] cuadros = new Cuadro[0];
  Zona[] zonas = new Zona[0];
  float puertaX;
  boolean puertaArriba = false;

  float[][][] conjuntosPuertas = new float[0][0][2];
  Reja rejaPosible;
  float[][] puntosInterruptor = new float[0][2];

  Puerta puerta;
  boolean tieneCandado = false;
  boolean tieneInterruptor = false;
  Reja reja;
  Interruptor interruptor;
  Armario[] armarios = new Armario[0];
  Estante[] estantes = new Estante[0];
  Escritorio escritorio;
  int[] codigo = new int[0];
  int[] numeroDeColor = new int[0];
  int[] colorDePosicion = new int[0];
  boolean esBiblioteca = false;
  boolean esAntes = false;
  boolean esTienda = false;
  Vitrina[] vitrinas = new Vitrina[0];
  Cofre[] cofres = new Cofre[0];
  CajonTres[] cajones = new CajonTres[0];
  PuertaFalsa[] falsas = new PuertaFalsa[0];
  int numeroPuertaReal = 1;
  boolean exigirArmario = false;
  Pared[] paredesColision = new Pared[0];

  float[][] ocupados = new float[8][4];
  int nOcupados = 0;

  Habitacion(int tipo) {
    this.tipo = tipo;
    float piso2 = SUELO_Y - 223;

    switch (tipo) {

      case 5:
        puertaX = 986;
        esBiblioteca = true;
        break;

      case 6:
        puertaX = 441;
        esAntes = true;
        break;

      case 7:
        puertaX = 986;
        esTienda = true;
        break;

      case 0:
        puertaX = 986;
        cuadros = new Cuadro[1];
        cuadros[0] = new Cuadro(414, 313, 228, 108);
        conjuntosPuertas = new float[][][] {
          { {110, SUELO_Y}, {915, SUELO_Y} },
          { {110, SUELO_Y}, {512, SUELO_Y}, {915, SUELO_Y} }
        };
        zonas = new Zona[1];
        zonas[0] = new Zona(150, 1050, SUELO_Y, false);
        break;

      case 1:
        plataforma = new PlataformaAlta(0, piso2, ANCHO_JUEGO, 27);
        escaleras = new Escalera[2];
        escaleras[0] = new Escalera(184, piso2, 70, SUELO_Y - piso2);
        escaleras[1] = new Escalera(834, piso2, 70, SUELO_Y - piso2);
        puertaX = 538;
        puertaArriba = true;
        cuadros = new Cuadro[1];
        cuadros[0] = new Cuadro(468, 314, 212, 103);
        conjuntosPuertas = new float[][][] {
          { {80, piso2}, {945, piso2} },
          { {100, SUELO_Y}, {925, SUELO_Y} },
          { {80, piso2}, {512, piso2}, {945, piso2} },
          { {512, piso2}, {100, SUELO_Y}, {925, SUELO_Y} }
        };
        zonas = new Zona[2];
        zonas[0] = new Zona(150, 1050, SUELO_Y, false);
        zonas[1] = new Zona(30, 1070, piso2, false);
        break;

      case 2:
        plataforma = new PlataformaAlta(0, piso2, ANCHO_JUEGO, 27);
        escaleras = new Escalera[1];
        escaleras[0] = new Escalera(880, piso2, 70, SUELO_Y - piso2);
        paredes = new Pared[2];
        paredes[0] = new Pared(323, 0, 30, 212);
        paredes[1] = new Pared(813, 0, 33, 209);
        puertaX = 538;
        puertaArriba = true;
        cuadros = new Cuadro[1];
        cuadros[0] = new Cuadro(232, 312, 210, 100);
        conjuntosPuertas = new float[][][] {
          { {39, piso2}, {986, piso2} },
          { {39, piso2}, {512, piso2}, {986, piso2} }
        };
        zonas = new Zona[2];
        zonas[0] = new Zona(150, 1050, SUELO_Y, false);
        zonas[1] = new Zona(30, 1070, piso2, false);
        break;

      case 3:
        carritos = new CarritoObstaculo[3];
        carritos[0] = new CarritoObstaculo(250, SUELO_Y - 105, 100, 105);
        carritos[1] = new CarritoObstaculo(454, SUELO_Y - 105, 100, 105);
        carritos[2] = new CarritoObstaculo(667, SUELO_Y - 105, 100, 105);
        conjuntosPuertas = new float[][][] {
          { {110, SUELO_Y}, {915, SUELO_Y} }
        };
        puertaX = 986;
        zonas = new Zona[1];
        zonas[0] = new Zona(150, 1050, SUELO_Y, false);
        break;

      case 4:
        plataforma = new PlataformaAlta(0, piso2, ANCHO_JUEGO, 27);
        escaleras = new Escalera[2];
        escaleras[0] = new Escalera(408, piso2, 70, SUELO_Y - piso2);
        escaleras[1] = new Escalera(675, piso2, 70, SUELO_Y - piso2);
        paredes = new Pared[5];
        paredes[0] = new Pared(323, 0, 34, 146);
        paredes[1] = new Pared(813, 0, 33, 146);
        paredes[2] = new Pared(323, 291, 34, 127);
        paredes[3] = new Pared(559, 291, 34, 196);
        paredes[4] = new Pared(813, 291, 35, 127);
        rejaPosible = new Reja(331, 145, 17, 119);
        puertaX = 29;
        puertaArriba = true;

        puntosInterruptor = new float[][] {
          { 520, SUELO_Y },
          { 634, SUELO_Y },
          { 779, SUELO_Y },
          { 576, piso2 }
        };
        zonas = new Zona[3];
        zonas[0] = new Zona(150, 1050, SUELO_Y, false);
        zonas[1] = new Zona(357, 1070, piso2, false);
        zonas[2] = new Zona(104, 325, piso2, true);
        break;
    }
  }

  // Generar la habitacion
  void generar(int numero) {
    generar(numero, false);
  }

  // Generar la habitacion
  void generar(int numero, boolean exigirArmario) {
    this.exigirArmario = exigirArmario;
    numeroPuertaReal = numero + 1;

    float dado = random(0, DADO_BASE) + numero * DADO_POR_PUERTA;
    tieneCandado = false;
    tieneInterruptor = false;
    if (dado > UMBRAL_AMBAS) {
      tieneCandado = true;
      tieneInterruptor = (rejaPosible != null);
    } else if (dado > UMBRAL_INTERRUPTOR) {
      if (rejaPosible != null) tieneInterruptor = true;
      else tieneCandado = true;
    } else if (dado > UMBRAL_CANDADO) {
      tieneCandado = true;
    }

    puertaPorDefecto();

    reja = null;
    if (tieneInterruptor) {
      reja = rejaPosible;
      reja.activa = true;
    }
    armarParedesColision();

    interruptor = null;
    if (tieneInterruptor) elegirInterruptor();

    boolean hayDupe = random(1) < probDupe(numero) && !tieneInterruptor && conjuntosPuertas.length > 0 &&
                      numero != PUERTA_BIBLIOTECA + 1 &&
                      numeroPuertaReal != PUERTA_BIBLIOTECA &&
                      numeroPuertaReal != PUERTA_BIBLIOTECA + 1;
    boolean ok = false;
    for (int ronda = 0; ronda < 12 && !ok; ronda++) {
      colocarFalsas(hayDupe);
      for (int intento = 0; intento < 20 && !ok; intento++) {
        ok = colocarEstructuras();
      }
    }
    if (!ok) {
      falsas = new PuertaFalsa[0];
      puertaPorDefecto();
      for (int intento = 0; intento < 20 && !ok; intento++) {
        ok = colocarEstructuras();
      }
    }

    for (int i = 0; i < cuadros.length; i++) {
      cuadros[i].sortear();
      cuadros[i].visible = !puertaTapaCuadro(cuadros[i]);
    }

    llenarCajones();

    // a veces un cajon es un cofre
    cofres = new Cofre[0];
    if (!tieneCandado && cajones.length > 0 && random(1) < PROB_COFRE) {
      int k = int(random(0, cajones.length));
      CajonTres d = cajones[k];
      cofres = new Cofre[1];
      cofres[0] = new Cofre(d.x - 5, d.y + d.h - 80, 100, 80);
      CajonTres[] resto = new CajonTres[cajones.length - 1];
      int n = 0;
      for (int i = 0; i < cajones.length; i++) {
        if (i != k) resto[n++] = cajones[i];
      }
      cajones = resto;
    }
  }

  // Generar la tienda
  void generarTienda() {
    cofres = new Cofre[0];
    exigirArmario = false;
    tieneCandado = false;
    tieneInterruptor = false;
    reja = null;
    interruptor = null;
    falsas = new PuertaFalsa[0];
    armarios = new Armario[0];
    carritos = new CarritoObstaculo[0];
    cuadros = new Cuadro[0];
    cajones = new CajonTres[0];
    armarParedesVacias();
    numeroPuertaReal = PUERTA_BIBLIOTECA + 2;
    puertaPorDefecto();

    vitrinas = new Vitrina[4];
    vitrinas[0] = new Vitrina(105, SUELO_Y - 70, 110, 70, "LINTERNA", 200);
    vitrinas[1] = new Vitrina(295, SUELO_Y - 70, 110, 70, "ENCENDEDOR", 150);
    vitrinas[2] = new Vitrina(485, SUELO_Y - 70, 110, 70, "GANZUA", 50);
    vitrinas[3] = new Vitrina(675, SUELO_Y - 70, 110, 70, "STAMINA", 100);
    cofres = new Cofre[1];
    cofres[0] = new Cofre(850, SUELO_Y - 80, 100, 80);
  }

  // Fondo de la tienda
  void dibujarFondoTienda() {
    noStroke();
    fill(22, 44, 38);
    rect(0, 0, ANCHO_JUEGO, SUELO_Y);
    fill(28, 54, 46);
    for (int i = 0; i < 22; i++) rect(i * 50 + 6, 70, 22, SUELO_Y - 170);
    fill(46, 28, 14);
    rect(0, SUELO_Y - 100, ANCHO_JUEGO, 100);
    fill(120, 84, 30);
    rect(0, SUELO_Y - 104, ANCHO_JUEGO, 5);

    // estantes con frascos
    float[] ex = { 30, 830 };
    int[] frascos = { color(200, 50, 45), color(60, 120, 200), color(70, 180, 90), color(230, 190, 50), color(160, 80, 190) };
    for (int e = 0; e < 2; e++) {
      for (int fila = 0; fila < 2; fila++) {
        float fy = 150 + fila * 70;
        fill(90, 56, 24);
        rect(ex[e], fy + 28, 240, 7);
        for (int k = 0; k < 8; k++) {
          fill(frascos[(k + fila * 2 + e) % 5]);
          rect(ex[e] + 10 + k * 28, fy + 6, 18, 22, 3);
          fill(220);
          rect(ex[e] + 13 + k * 28, fy + 2, 12, 5);
        }
      }
    }

    // toldo
    for (int i = 0; i < 22; i++) {
      fill(i % 2 == 0 ? color(176, 40, 40) : color(238, 228, 205));
      rect(i * 50, 0, 50, 46);
      ellipse(i * 50 + 25, 46, 50, 34);
    }
    fill(90, 20, 20);
    rect(0, 0, ANCHO_JUEGO, 6);

    // luces
    for (int i = 0; i < 28; i++) {
      float lx = 20 + i * 40;
      float ly = 74 + 8 * sin(i * 0.9);
      int c = (i % 3 == 0) ? color(255, 90, 90) : ((i % 3 == 1) ? color(255, 220, 100) : color(110, 200, 255));
      fill(red(c), green(c), blue(c), 45);
      ellipse(lx, ly, 26, 26);
      fill(c);
      ellipse(lx, ly, 8, 8);
    }

    // cartel
    fill(40, 24, 10);
    rect(ANCHO_JUEGO / 2 - 150, 94, 300, 60, 6);
    fill(150, 108, 34);
    rect(ANCHO_JUEGO / 2 - 144, 100, 288, 48, 4);
    fill(40, 24, 10);
    rect(ANCHO_JUEGO / 2 - 138, 106, 276, 36, 3);
    textoPixelSombra("TIENDA", ANCHO_JUEGO / 2, 112, 5, color(255, 215, 0), color(90, 40, 5));

    // alfombra
    fill(24, 90, 60);
    rect(60, SUELO_Y + 4, 790, 34);
    fill(212, 168, 60);
    rect(60, SUELO_Y + 4, 790, 3);
    rect(60, SUELO_Y + 35, 790, 3);

  }

  // Generar la habitacion antes de la biblioteca
  void generarAntesBiblioteca() {
    cofres = new Cofre[0];
    exigirArmario = false;
    tieneCandado = false;
    tieneInterruptor = false;
    reja = null;
    interruptor = null;
    falsas = new PuertaFalsa[0];
    armarios = new Armario[0];
    carritos = new CarritoObstaculo[0];
    armarParedesVacias();
    numeroPuertaReal = PUERTA_BIBLIOTECA;

    puerta = new Puerta(441, SUELO_Y - 281, 218, 281);
    puerta.doble = true;

    cuadros = new Cuadro[2];
    cuadros[0] = new Cuadro(126, 268, 200, 117);
    cuadros[1] = new Cuadro(774, 258, 200, 120);
    cuadros[0].sortear();
    cuadros[1].sortear();
    while (cuadros[1].numero == cuadros[0].numero && imgCuadros.length > 1) cuadros[1].sortear();

    cajones = new CajonTres[4];
    float[] xCajones = { 121, 241, 769, 889 };
    for (int i = 0; i < 4; i++) {
      cajones[i] = new CajonTres(xCajones[i], SUELO_Y - 65, 90, 65);
    }
    llenarCajones();
  }

  // Fondo de la habitacion antes de la biblioteca
  void dibujarFondoAntes() {
    noStroke();
    fill(52, 30, 30);
    rect(0, 0, ANCHO_JUEGO, SUELO_Y);

    // paneles de la pared
    fill(64, 38, 36);
    for (int i = 0; i < 11; i++) rect(i * 100 + 8, 40, 84, SUELO_Y - 150);
    fill(38, 22, 20);
    rect(0, SUELO_Y - 100, ANCHO_JUEGO, 100);
    fill(120, 84, 30);
    rect(0, SUELO_Y - 104, ANCHO_JUEGO, 5);
    rect(0, 28, ANCHO_JUEGO, 6);

    // luz detras de la puerta
    for (int i = 0; i < 6; i++) {
      fill(255, 215, 120, 14);
      rect(puerta.x - 20 - i * 14, puerta.y - 20 - i * 8, puerta.w + 40 + i * 28, puerta.h + 20 + i * 8);
    }

    // arco dorado
    fill(150, 108, 34);
    rect(puerta.x - 16, puerta.y - 18, puerta.w + 32, 18);
    rect(puerta.x - 16, puerta.y - 18, 16, puerta.h + 18);
    rect(puerta.x + puerta.w, puerta.y - 18, 16, puerta.h + 18);

    // alfombra
    fill(120, 20, 28);
    rect(250, SUELO_Y + 4, 600, 34);
    fill(212, 168, 60);
    rect(250, SUELO_Y + 4, 600, 3);
    rect(250, SUELO_Y + 35, 600, 3);
    for (int i = 0; i < 24; i++) rect(262 + i * 25, SUELO_Y + 18, 10, 5);

    // lamparas de pared
    float[] lx = { 372, 728 };
    for (int i = 0; i < 2; i++) {
      fill(255, 200, 90, 18);
      ellipse(lx[i], 252, 150, 150);
      fill(255, 200, 90, 30);
      ellipse(lx[i], 252, 80, 80);
      fill(150, 108, 34);
      rect(lx[i] - 10, 262, 20, 6);
      rect(lx[i] - 3, 266, 6, 22);
      fill(255, 230, 140);
      ellipse(lx[i], 250, 12, 18);
    }
  }

  // Generar la biblioteca
  void generarBiblioteca() {
    cofres = new Cofre[0];
    exigirArmario = false;
    tieneCandado = false;
    tieneInterruptor = false;
    reja = null;
    interruptor = null;
    falsas = new PuertaFalsa[0];
    cajones = new CajonTres[0];
    cuadros = new Cuadro[0];
    armarParedesVacias();
    numeroPuertaReal = PUERTA_BIBLIOTECA + 1;
    puertaPorDefecto();
    puerta.x = (ANCHO_JUEGO - puerta.w) / 2;

    float[] xEstantes = { 10, 66, 122, 178, 760, 816, 872, 928, 984, 1040 };
    estantes = new Estante[CANT_ESTANTES];
    for (int i = 0; i < CANT_ESTANTES; i++) {
      estantes[i] = new Estante(xEstantes[i], SUELO_Y - 170, 52, 170);
    }

    numeroDeColor = new int[CANT_COLORES];
    for (int c = 0; c < CANT_COLORES; c++) numeroDeColor[c] = int(random(0, 10));

    int[] orden = new int[CANT_COLORES];
    for (int c = 0; c < CANT_COLORES; c++) orden[c] = c;
    for (int c = CANT_COLORES - 1; c > 0; c--) {
      int q = int(random(0, c + 1));
      int t = orden[c]; orden[c] = orden[q]; orden[q] = t;
    }
    codigo = new int[LIBROS_NECESARIOS];
    colorDePosicion = new int[LIBROS_NECESARIOS];
    for (int p = 0; p < LIBROS_NECESARIOS; p++) {
      colorDePosicion[p] = orden[p];
      codigo[p] = numeroDeColor[orden[p]];
    }

    int[] estanteDe = new int[CANT_ESTANTES];
    for (int k = 0; k < CANT_ESTANTES; k++) estanteDe[k] = k;
    for (int k = CANT_ESTANTES - 1; k > 0; k--) {
      int q = int(random(0, k + 1));
      int t = estanteDe[k]; estanteDe[k] = estanteDe[q]; estanteDe[q] = t;
    }
    for (int c = 0; c < CANT_COLORES; c++) estantes[estanteDe[c]].colorLibro = c;
    for (int i = 0; i < CANT_ESTANTES; i++) estantes[i].variante = int(random(0, 2));

    escritorio = new Escritorio(240, SUELO_Y - 70, 110, 70);
    armarios = new Armario[2];
    armarios[0] = new Armario(358, SUELO_Y - 150, 100, 150);
    armarios[1] = new Armario(650, SUELO_Y - 150, 100, 150);
  }

  // Codigo correcto
  String codigoCorrecto() {
    String t = "";
    for (int p = 0; p < codigo.length; p++) t += codigo[p];
    return t;
  }

  // Posicion del color en el codigo
  int posicionDeColor(int cual) {
    for (int p = 0; p < colorDePosicion.length; p++) {
      if (colorDePosicion[p] == cual) return p;
    }
    return -1;
  }

  // Numero del libro
  int digitoDeColor(int cual) {
    return numeroDeColor[cual];
  }

  // Paredes vacias
  void armarParedesVacias() {
    paredesColision = new Pared[0];
  }

  // Paredes de colision
  void armarParedesColision() {
    int extra = (reja != null) ? 1 : 0;
    paredesColision = new Pared[paredes.length + extra];
    for (int i = 0; i < paredes.length; i++) paredesColision[i] = paredes[i];
    if (reja != null) paredesColision[paredes.length] = reja;
  }

  // Colocar estructuras
  boolean colocarEstructuras() {
    nOcupados = 0;
    for (int i = 0; i < falsas.length; i++) ocupar(falsas[i].x, falsas[i].y, falsas[i].w, falsas[i].h);

    int cantidad = 1 + int(random(0, 2));
    if (tieneCandado && exigirArmario) cantidad = 2;
    boolean[] esCajon = new boolean[cantidad];
    for (int i = 0; i < cantidad; i++) esCajon[i] = (random(1) < PROB_CAJON);
    if (exigirArmario) esCajon[cantidad - 1] = false;
    if (tieneCandado) esCajon[0] = true;

    Armario[] arm = new Armario[cantidad];
    CajonTres[] caj = new CajonTres[cantidad];
    int na = 0;
    int nc = 0;

    for (int i = 0; i < cantidad; i++) {
      float w = esCajon[i] ? 90 : 100;
      float h = esCajon[i] ? 65 : 150;
      float[] p = buscarLugar(w, h, !esCajon[i]);
      if (p == null) continue;
      ocupar(p[0], p[1], w, h);
      if (esCajon[i]) {
        caj[nc] = new CajonTres(p[0], p[1], w, h);
        nc++;
      } else {
        arm[na] = new Armario(p[0], p[1], w, h);
        na++;
      }
    }

    armarios = new Armario[na];
    for (int i = 0; i < na; i++) armarios[i] = arm[i];
    cajones = new CajonTres[nc];
    for (int i = 0; i < nc; i++) cajones[i] = caj[i];

    if (na + nc == 0) return false;
    if (tieneCandado && nc == 0) return false;
    if (exigirArmario && !hayArmarioAlcanzable()) return false;
    return true;
  }

  // Hay armario alcanzable?
  boolean hayArmarioAlcanzable() {
    for (int i = 0; i < armarios.length; i++) {
      Armario a = armarios[i];
      boolean detrasDeLaReja = reja != null && reja.activa && plataforma != null &&
                               abs(a.y + a.h - plataforma.y) < 2 && a.x < reja.x;
      if (!detrasDeLaReja) return true;
    }
    return false;
  }

  // Puerta
  void puertaPorDefecto() {
    float piso = puertaArriba ? plataforma.y : SUELO_Y;
    if (numeroPuertaReal == PUERTA_BIBLIOTECA || numeroPuertaReal == PUERTA_BIBLIOTECA + 1) {
      float pw = 75 * ESCALA_PUERTA_GRANDE;
      float ph = 132 * ESCALA_PUERTA_GRANDE;
      float px = min(puertaX, 1075 - pw);
      puerta = new Puerta(px, piso - ph, pw, ph);
      puerta.doble = true;
    } else {
      puerta = new Puerta(puertaX, piso - 132, 75, 132);
    }
  }

  // Puertas falsas (Dupe)
  void colocarFalsas(boolean hayDupe) {
    falsas = new PuertaFalsa[0];
    puertaPorDefecto();
    if (!hayDupe) return;

    float[][] conjunto = conjuntosPuertas[int(random(0, conjuntosPuertas.length))];
    int real = int(random(0, conjunto.length));
    puerta = new Puerta(conjunto[real][0], conjunto[real][1] - 132, 75, 132);

    PuertaFalsa[] tmp = new PuertaFalsa[conjunto.length - 1];
    int n = 0;
    for (int i = 0; i < conjunto.length; i++) {
      if (i == real) continue;
      tmp[n] = new PuertaFalsa(conjunto[i][0], conjunto[i][1] - 132, 75, 132,
                               numeroFalso(numeroPuertaReal, tmp, n), tieneCandado);
      n++;
    }
    falsas = tmp;
  }

  // Numero de puerta falsa
  int numeroFalso(int real, PuertaFalsa[] otras, int cuantas) {
    int[] candidatos = { real - 2, real - 1, real + 1, real + 2 };
    for (int t = 0; t < 60; t++) {
      int v = candidatos[int(random(0, 4))];
      boolean ok = (v >= 1 && v <= PUERTA_FINAL);
      for (int j = 0; j < cuantas; j++) {
        if (otras[j].numero == v) ok = false;
      }
      if (ok) return v;
    }
    return (real > 1) ? real - 1 : real + 1;
  }

  // Puerta tapa cuadro?
  boolean puertaTapaCuadro(Cuadro c) {
    if (puertaDelante(puerta, c)) return true;
    for (int i = 0; i < falsas.length; i++) {
      if (puertaDelante(falsas[i], c)) return true;
    }
    return false;
  }

  // Puerta delante?
  boolean puertaDelante(Puerta d, Cuadro c) {
    boolean mismoPiso = abs((d.y + d.h) - SUELO_Y) < 2;
    return mismoPiso && d.x < c.x + c.w && d.x + d.w > c.x;
  }

  // Elegir interruptor
  void elegirInterruptor() {
    int k = int(random(0, puntosInterruptor.length));
    interruptor = new Interruptor(puntosInterruptor[k][0], puntosInterruptor[k][1]);
  }

  // Ocupar lugar
  void ocupar(float x, float y, float w, float h) {
    ocupados[nOcupados][0] = x;
    ocupados[nOcupados][1] = y;
    ocupados[nOcupados][2] = w;
    ocupados[nOcupados][3] = h;
    nOcupados++;
  }

  float[] buscarLugar(float w, float h, boolean esArmario) {
    for (int intento = 0; intento < 80; intento++) {
      Zona z = zonaAlAzar();
      if (z == null) return null;
      if (z.x2 - z.x1 < w) continue;
      float x = random(z.x1, z.x2 - w);
      float y = z.y - h;
      if (lugarLibre(x, y, w, h, esArmario)) return new float[] { x, y };
    }
    return null;
  }

  Zona zonaAlAzar() {
    float total = 0;
    for (int i = 0; i < zonas.length; i++) total += zonas[i].x2 - zonas[i].x1;
    if (total <= 0) return null;
    float r = random(total);
    for (int i = 0; i < zonas.length; i++) {
      r -= zonas[i].x2 - zonas[i].x1;
      if (r <= 0) return zonas[i];
    }
    return zonas[zonas.length - 1];
  }

  // Lugar libre?
  boolean lugarLibre(float x, float y, float w, float h, boolean esArmario) {
    for (int i = 0; i < paredes.length; i++) {
      Pared p = paredes[i];
      if (solapa(x, y, w, h, p.x, p.y, p.w, p.h, 10)) return false;
    }
    if (reja != null && solapa(x, y, w, h, reja.x, reja.y, reja.w, reja.h, 10)) return false;

    for (int i = 0; i < carritos.length; i++) {
      CarritoObstaculo c = carritos[i];
      if (solapa(x, y, w, h, c.x, c.y, c.w, c.h, 10)) return false;
    }

    for (int i = 0; i < escaleras.length; i++) {
      Escalera e = escaleras[i];
      if (x < e.x + e.w + 25 && x + w > e.x - 25) return false;
    }

    if (solapa(x, y, w, h, puerta.x, puerta.y, puerta.w, puerta.h, 25)) return false;

    if (esArmario && interruptor != null &&
        solapa(x, y, w, h, interruptor.x, interruptor.y, interruptor.w, interruptor.h, 10)) return false;

    if (esArmario) {
      for (int i = 0; i < cuadros.length; i++) {
        Cuadro c = cuadros[i];
        if (solapa(x, y, w, h, c.x, c.y, c.w, c.h, 0)) return false;
      }
    }

    for (int i = 0; i < nOcupados; i++) {
      if (solapa(x, y, w, h, ocupados[i][0], ocupados[i][1], ocupados[i][2], ocupados[i][3], 40)) return false;
    }
    return true;
  }

  // Llenar cajones
  void llenarCajones() {
    for (int c = 0; c < cajones.length; c++) {
      cajones[c].sortear();
    }
    if (tieneCandado && cajones.length > 0) {
      int c = int(random(0, cajones.length));
      int i = int(random(0, 3));
      cajones[c].contenido[i] = 2;
    }
  }

  // Dibujar lo que esta al fondo
  void dibujarCapaFondo() {
    figure.dibujar(true);
    if (jugador.capaFondo && !jugador.esta_escondido) jugador.dibujar();
  }

  // Dibujar
  void dibujar() {
    if (esBiblioteca) dibujarFondoBiblioteca();
    if (esAntes) dibujarFondoAntes();
    if (esTienda) dibujarFondoTienda();
    for (int i = 0; i < paredes.length; i++) paredes[i].dibujar();
    if (reja != null) reja.dibujar();
    if (plataforma != null) plataforma.dibujar();
    for (int i = 0; i < escaleras.length; i++) escaleras[i].dibujar();
    for (int i = 0; i < falsas.length; i++) falsas[i].dibujarFalsa();
    if (esBiblioteca) dibujarCapaFondo();
    for (int i = 0; i < estantes.length; i++) estantes[i].dibujar();
    if (esBiblioteca && escritorio != null) escritorio.dibujar();
    for (int i = 0; i < cuadros.length; i++) cuadros[i].dibujar();
    for (int i = 0; i < carritos.length; i++) carritos[i].dibujar();
    for (int i = 0; i < armarios.length; i++) armarios[i].dibujar();
    for (int i = 0; i < cajones.length; i++) cajones[i].dibujar();
    for (int i = 0; i < cofres.length; i++) cofres[i].dibujar();
    for (int i = 0; i < vitrinas.length; i++) vitrinas[i].dibujar();
    if (interruptor != null) interruptor.dibujar();
  }

  // Fondo de la biblioteca
  void dibujarFondoBiblioteca() {
    noStroke();
    fill(46, 31, 25);
    rect(0, 0, ANCHO_JUEGO, SUELO_Y);

    int columnas = 9;
    float anchoCol = ANCHO_JUEGO / (float) columnas;
    for (int c = 0; c < columnas; c++) {
      float cx = c * anchoCol;
      boolean ventana = (c == 2 || c == 6);
      if (puerta != null && cx + anchoCol / 2 > puerta.x - 90 && cx + anchoCol / 2 < puerta.x + puerta.w + 90) continue;
      fill(30, 19, 13);
      rect(cx + 3, 30, anchoCol - 6, SUELO_Y - 30);
      int filas = 7;
      float altoFila = (SUELO_Y - 50) / filas;
      for (int f = 0; f < filas; f++) {
        float fy = 38 + f * altoFila;
        if (ventana && f < 3) continue;
        fill(52, 33, 18);
        rect(cx + 6, fy + altoFila - 5, anchoCol - 12, 4);
        float bx = cx + 9;
        int k = 0;
        while (bx < cx + anchoCol - 14) {
          float bw = 5 + ((k * 7 + c * 3 + f) % 5);
          int tono = (k * 3 + c + f * 2) % 6;
          if (tono == 0) fill(88, 28, 24);
          else if (tono == 1) fill(28, 56, 76);
          else if (tono == 2) fill(112, 88, 38);
          else if (tono == 3) fill(36, 70, 44);
          else if (tono == 4) fill(70, 44, 72);
          else fill(60, 40, 28);
          float bh = altoFila - 12 - ((k + f + c) % 4) * 4;
          rect(bx, fy + altoFila - 5 - bh, bw, bh);
          bx += bw + 1;
          k++;
        }
      }
      if (ventana) {
        float wx = cx + 14;
        float ww = anchoCol - 28;
        fill(20, 28, 48);
        rect(wx, 44, ww, 3 * ((SUELO_Y - 50) / 7.0) - 10);
        ellipse(wx + ww / 2, 44, ww, ww * 0.8);
        fill(120, 140, 190, 70);
        rect(wx + 4, 50, ww - 8, 3 * ((SUELO_Y - 50) / 7.0) - 22);
        fill(230, 235, 255, 150);
        ellipse(wx + ww * 0.65, 95, 22, 22);
        fill(60, 40, 24);
        rect(wx + ww / 2 - 2, 44, 4, 3 * ((SUELO_Y - 50) / 7.0) - 10);
      }
    }

    float zx = (puerta != null) ? puerta.x - 100 : 854;
    float zf = (puerta != null) ? puerta.x + puerta.w + 100 : ANCHO_JUEGO;
    fill(52, 34, 22);
    rect(zx, 30, zf - zx, SUELO_Y - 30);
    for (float px2 = zx + 4; px2 < zf - 36; px2 += 46) {
      fill(62, 41, 26);
      rect(px2, 46, 36, SUELO_Y - 46 - 30);
      fill(40, 26, 17);
      rect(px2 + 4, 56, 28, 3);
      rect(px2 + 4, SUELO_Y - 30 - 18, 28, 3);
    }
    if (puerta != null) {
      fill(30, 19, 13);
      rect(puerta.x - 24, puerta.y - 34, puerta.w + 48, puerta.h + 34);
      fill(150, 105, 48);
      rect(puerta.x - 18, puerta.y - 26, puerta.w + 36, puerta.h + 26);
      arc(puerta.x + puerta.w / 2, puerta.y - 26, puerta.w + 36, 60, PI, TWO_PI);
      fill(100, 66, 30);
      rect(puerta.x - 10, puerta.y - 16, puerta.w + 20, puerta.h + 16);
      arc(puerta.x + puerta.w / 2, puerta.y - 16, puerta.w + 20, 44, PI, TWO_PI);
      fill(255, 225, 140, 40);
      ellipse(puerta.x + puerta.w / 2, puerta.y - 30, puerta.w + 80, 90);
    }

    fill(66, 40, 20);
    rect(0, SUELO_Y - 26, ANCHO_JUEGO, 26);
    fill(88, 54, 26);
    rect(0, SUELO_Y - 26, ANCHO_JUEGO, 4);
    fill(70, 42, 20);
    rect(0, 0, ANCHO_JUEGO, 30);
    fill(96, 60, 28);
    rect(0, 26, ANCHO_JUEGO, 4);

    stroke(120, 78, 36);
    strokeWeight(4);
    line(488 - 330, SUELO_Y, 528 - 330, 160);
    line(528 - 330, SUELO_Y, 568 - 330, 160);
    strokeWeight(3);
    for (int i = 0; i < 9; i++) {
      float ty = SUELO_Y - 30 - i * 36;
      float t0 = (SUELO_Y - ty) / (SUELO_Y - 160.0);
      line(488 - 330 + t0 * 40, ty, 528 - 330 + t0 * 40, ty);
    }
    noStroke();

    float[] lamparas = { 190, 550, 910 };
    for (int i = 0; i < lamparas.length; i++) {
      float lx = lamparas[i];
      fill(255, 200, 110, 14);
      ellipse(lx, 190, 420, 340);
      fill(255, 210, 130, 22);
      ellipse(lx, 160, 220, 180);
      stroke(40, 30, 20);
      strokeWeight(2);
      line(lx, 30, lx, 110);
      noStroke();
      fill(30, 70, 50);
      rect(lx - 26, 110, 52, 8);
      triangle(lx - 40, 140, lx + 40, 140, lx, 112);
      fill(255, 230, 160);
      ellipse(lx, 142, 36, 10);
    }

    fill(100, 22, 28);
    rect(30, SUELO_Y + 10, ANCHO_JUEGO - 60, 70);
    fill(190, 150, 60);
    rect(30, SUELO_Y + 10, ANCHO_JUEGO - 60, 4);
    rect(30, SUELO_Y + 76, ANCHO_JUEGO - 60, 4);
    fill(130, 34, 38);
    for (int i = 0; i < 18; i++) {
      rect(52 + i * 57, SUELO_Y + 30, 22, 30);
    }
  }

  Escalera escaleraCerca(Jugador j) {
    for (int i = 0; i < escaleras.length; i++) {
      if (escaleras[i].colisiona(j)) return escaleras[i];
    }
    return null;
  }
}
