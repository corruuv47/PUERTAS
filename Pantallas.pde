final int CANT_OPCIONES_MENU = 6;
// Teclas del menu
void teclasMenu() {
  if (keyCode == UP || key == 'w' || key == 'W') {
    opcionMenu = (opcionMenu + CANT_OPCIONES_MENU - 1) % CANT_OPCIONES_MENU;
  } else if (keyCode == DOWN || key == 's' || key == 'S') {
    opcionMenu = (opcionMenu + 1) % CANT_OPCIONES_MENU;
  } else if (key == ENTER || key == RETURN || key == ' ') {
    if (opcionMenu == 0) empezarPartida();
    else if (opcionMenu == 1) estado = ESTADO_OPCIONES;
    else if (opcionMenu == 2) abrirEstadisticas();
    else if (opcionMenu == 3) abrirRanking();
    else if (opcionMenu == 4) estado = ESTADO_CONTROLES;
    else exit();
  }
}

// Teclas de la pantalla final
void teclasFin(boolean esc) {
  if (esc) {
    estado = ESTADO_MENU;
    return;
  }
  if (keyCode == UP || keyCode == DOWN || keyCode == LEFT || keyCode == RIGHT ||
      key == 'w' || key == 'W' || key == 's' || key == 'S' || key == 'a' || key == 'A' || key == 'd' || key == 'D') {
    opcionFin = 1 - opcionFin;
  } else if (key == ENTER || key == RETURN || key == ' ') {
    if (opcionFin == 0) empezarPartida();
    else estado = ESTADO_MENU;
  }
}

// Tiempo en texto
String tiempoTexto(int segundos) {
  return nf(segundos / 60, 2) + ":" + nf(segundos % 60, 2);
}

// Opcion del menu
void opcionPixel(String t, float cx, float y, float tam, boolean elegida) {
  if (elegida) {
    boolean mueve = (frameCount / 20) % 2 == 0;
    float ancho = anchoPixel(t, tam);
    int dorado = color(255, 215, 0);
    textoPixelCentro(t, cx, y, tam, dorado);
    textoPixel(">", cx - ancho / 2 - 7 * tam + (mueve ? 0 : tam), y, tam, dorado);
    textoPixel("<", cx + ancho / 2 + 2 * tam - (mueve ? 0 : tam), y, tam, dorado);
  } else {
    textoPixelCentro(t, cx, y, tam, color(170, 150, 115));
  }
}

// Linea de estadistica
void lineaStat(String nombre, String valor, float xIzq, float xDer, float y, float tam) {
  textoPixel(nombre, xIzq, y, tam, color(215, 205, 185));
  textoPixelDerecha(valor, xDer, y, tam, color(255, 215, 0));
}

// Panel
void panelPixel(float x, float y, float w, float h) {
  noStroke();
  fill(4, 3, 9, 225);
  rect(x, y, w, h);
  fill(color(190, 135, 50));
  rect(x, y, w, 4);
  rect(x, y + h - 4, w, 4);
  rect(x, y, 4, h);
  rect(x + w - 4, y, 4, h);
  fill(color(90, 60, 25));
  rect(x + 8, y + 8, w - 16, 2);
  rect(x + 8, y + h - 10, w - 16, 2);
  rect(x + 8, y + 8, 2, h - 16);
  rect(x + w - 10, y + 8, 2, h - 16);
  fill(0);
  rect(x, y, 4, 4);
  rect(x + w - 4, y, 4, 4);
  rect(x, y + h - 4, 4, 4);
  rect(x + w - 4, y + h - 4, 4, 4);
}

// Efecto CRT
void lineasCRT() {
  noStroke();
  fill(0, 0, 0, 34);
  for (int y = 0; y < ALTO_JUEGO; y += 4) {
    rect(0, y, ANCHO_JUEGO, 2);
  }
}

// Fondo retro
void dibujarFondoRetro(boolean conPuertas) {
  noStroke();
  fill(color(14, 12, 28));
  rect(0, 0, ANCHO_JUEGO, 520);
  fill(color(21, 18, 42));
  for (int x = 0; x < ANCHO_JUEGO; x += 44) rect(x, 0, 22, 520);
  fill(color(46, 28, 14));
  rect(0, 500, ANCHO_JUEGO, 40);
  fill(color(62, 38, 18));
  rect(0, 500, ANCHO_JUEGO, 8);
  fill(color(74, 48, 24));
  rect(0, 540, ANCHO_JUEGO, 160);
  fill(color(52, 32, 14));
  for (int fila = 0; fila < 5; fila++) {
    float yy = 540 + fila * 32;
    rect(0, yy, ANCHO_JUEGO, 4);
    for (int x = (fila % 2) * 90; x < ANCHO_JUEGO; x += 180) rect(x, yy, 4, 32);
  }

  if (conPuertas) {
    float[] xs = { 60, 190, 835, 965 };
    int[] nums = { 7, 18, 33, 49 };
    for (int i = 0; i < 4; i++) {
      Puerta p = new Puerta(xs[i], 540 - 132, 75, 132);
      p.dibujar(nums[i], false);

      boolean prendida = !(i == 2 && (frameCount % 120) < 8);
      fill(color(60, 50, 40));
      rect(xs[i] + 29, 360, 16, 6);
      if (prendida) {
        fill(255, 205, 110, 40);
        rect(xs[i] - 10, 290, 95, 80);
        fill(255, 205, 110, 55);
        rect(xs[i] + 8, 320, 59, 46);
        fill(color(255, 225, 150));
        rect(xs[i] + 31, 346, 12, 14);
      }
    }
  }
}

// Menu
void dibujarMenu() {
  dibujarFondoRetro(true);

  textoPixelSombra("PUERTAS", ANCHO_JUEGO / 2, 56, 16, color(255, 215, 0), color(90, 40, 5));
  textoPixelCentro("El peor juego de la historia", ANCHO_JUEGO / 2, 186, 3, color(255, 225, 150));

  panelPixel(360, 226, 380, 376);
  String[] ops = { "JUGAR", "OPCIONES", "ESTADISTICAS", "RANKING", "GUIA", "SALIR" };
  for (int i = 0; i < CANT_OPCIONES_MENU; i++) {
    opcionPixel(ops[i], ANCHO_JUEGO / 2, 260 + i * 54, 4, opcionMenu == i);
  }
}

// Parrafo
float parrafoPixel(String texto, float x, float y, float anchoMax, float tam, float interlineado, int col) {
  String[] palabras = split(texto, ' ');
  String linea = "";
  for (int i = 0; i < palabras.length; i++) {
    String prueba = (linea.length() == 0) ? palabras[i] : linea + " " + palabras[i];
    if (anchoPixel(prueba, tam) > anchoMax && linea.length() > 0) {
      textoPixel(linea, x, y, tam, col);
      y += interlineado;
      linea = palabras[i];
    } else {
      linea = prueba;
    }
  }
  if (linea.length() > 0) {
    textoPixel(linea, x, y, tam, col);
    y += interlineado;
  }
  return y;
}

// Guia
void dibujarControles() {
  dibujarFondoRetro(false);
  textoPixelSombra("GUIA", ANCHO_JUEGO / 2, 40, 9, color(255, 215, 0), color(90, 40, 5));

  panelPixel(110, 140, 880, 470);
  int dorado = color(255, 215, 0);
  int crema = color(235, 225, 200);

  parrafoPixel("\"Puertas es un juego que puede parecer dificil, pero es un simple proceso de intentar y equivocarse. Que cada muerte sea una leccion.\"", 150, 168, 800, 3, 34, color(255, 225, 150));

  fill(color(90, 60, 25));
  rect(150, 316, 800, 3);

  textoPixel("A, D", 160, 330, 3, dorado);
  textoPixel("<< MOVERSE", 460, 330, 3, crema);
  
  textoPixel("S", 160, 360, 3, dorado);
  textoPixel("<< AGACHARSE", 460, 360, 3, crema);
  
  textoPixel("E", 160, 390, 3, dorado);
  textoPixel("<< INTERACTUAR", 460, 390, 3, crema);
  
  textoPixel("ESC", 160, 480, 3, dorado);
  textoPixel("<< PAUSA", 460, 480, 3, crema);
  
  textoPixelCentro("Tocar ENTER o ESC para volver.", ANCHO_JUEGO / 2, 640, 2, color(154, 145, 133));
  lineasCRT();
}

// Opciones
void dibujarOpciones() {
  dibujarFondoRetro(false);
  textoPixelSombra("OPCIONES", ANCHO_JUEGO / 2, 50, 9, color(255, 215, 0), color(90, 40, 5));
  panelPixel(250, 210, 600, 250);
  String[] nombres = { "GENERAL", "MUSICA", "EFECTOS DE SONIDO" };
  boolean[] valores = { sonidoActivo, musicaActiva, efectosActivos };
  for (int i = 0; i < 3; i++) {
    float fy = 258 + i * 62;
    boolean sel = (opcionOpciones == i);
    if (sel) textoPixel(">", 275, fy, 4, color(255, 215, 0));
    textoPixel(nombres[i], 310, fy, 4, sel ? color(255, 215, 0) : color(235, 225, 200));
    textoPixelDerecha(valores[i] ? "SI" : "NO", 810, fy, 4, valores[i] ? color(255, 215, 0) : color(190, 80, 70));
  }
  textoPixelCentro("W/S: ELEGIR   ENTER: CAMBIAR   ESC: VOLVER", ANCHO_JUEGO / 2, 640, 2, color(154, 145, 133));
  lineasCRT();
}

// Leccion de cada muerte
String leccionMuerte(String causa) {
  if (causa.equals("Rush")) return "Rush avisa antes de venir: escondete en un armario.";
  if (causa.equals("Dupe")) return "No todas las puertas son reales: desconfia si hay varias juntas.";
  if (causa.equals("Figure")) return "Figure escucha el ruido: movete con cuidado cerca de el.";
  if (causa.equals("Screech")) return "En la oscuridad, reacciona rapido cuando aparece Screech.";
  if (causa.equals("Hide")) return "No te quedes mucho en el armario: sali antes de que se acabe el tiempo.";
  if (causa.equals("Timothy")) return "Los cajones esconden sorpresas: no los abras con poca vida.";
  return "";
}

// Pantalla de muerte
void dibujarMuerte() {
  noStroke();
  fill(color(6, 2, 4));
  rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
  for (int i = 0; i < 6; i++) {
    fill(150, 10, 20, 16);
    ellipse(ANCHO_JUEGO / 2, 160, 960 - i * 140, 640 - i * 100);
  }

  if (jugador.causaMuerte.equals("Dupe")) {
    pushMatrix();
    translate(ANCHO_JUEGO / 2 - 75, 14);
    scale(2.0);
    dibujarDupeAbierta();
    popMatrix();
  } else if (jugador.causaMuerte.equals("Screech")) {
    dibujarCaraScreech(ANCHO_JUEGO / 2, 150, 2.4);
  } else if (jugador.causaMuerte.equals("Hide")) {
    pushMatrix();
    translate(ANCHO_JUEGO / 2 - 90, 20);
    scale(1.7);
    fill(70, 38, 14);
    rect(0, 0, 106, 140);
    fill(34, 18, 6);
    rect(8, 8, 90, 124);
    fill(90, 50, 20);
    rect(0, 0, 106, 8);
    fill(210, 180, 90);
    rect(48, 66, 4, 14);
    rect(56, 66, 4, 14);
    popMatrix();
  } else if (jugador.causaMuerte.equals("Figure")) {
    image(figure.izq[1], ANCHO_JUEGO / 2 - 95, 12, 190, 248);
  } else if (jugador.causaMuerte.equals("Timothy")) {
    float tx = ANCHO_JUEGO / 2, ty = 150;
    stroke(20, 15, 15);
    strokeWeight(8);
    for (int i = 0; i < 4; i++) {
      line(tx - 20, ty, tx - 90 - i * 12, ty - 50 + i * 36);
      line(tx + 20, ty, tx + 90 + i * 12, ty - 50 + i * 36);
    }
    noStroke();
    fill(30, 22, 22);
    ellipse(tx, ty + 10, 100, 90);
    ellipse(tx, ty - 30, 60, 50);
    fill(220, 30, 30);
    ellipse(tx - 12, ty - 34, 12, 12);
    ellipse(tx + 12, ty - 34, 12, 12);
  } else {
    image(imgRush, ANCHO_JUEGO / 2 - 110, 36, 220, 220);
  }

  textoPixelSombra("MORISTE", ANCHO_JUEGO / 2, 284, 14, color(225, 45, 45), color(70, 8, 10));
  textoPixelCentro("Has muerto por " + jugador.causaMuerte, ANCHO_JUEGO / 2, 392, 4, color(240, 235, 225));
  textoPixelCentro(leccionMuerte(jugador.causaMuerte), ANCHO_JUEGO / 2, 428, 2, color(255, 215, 0));

  lineaStat("Habitaciones; ", nf(contadorHabitaciones, 3), 330, 770, 466, 3);
  lineaStat("Oro Recolectado: ", "" + oroJugador, 330, 770, 500, 3);
  lineaStat("Tiempo: ", tiempoTexto(segundosPartida()), 330, 770, 534, 3);

  opcionPixel("REINTENTAR", 380, 596, 4, opcionFin == 0);
  opcionPixel("MENU", 740, 596, 4, opcionFin == 1);
}

// Pantalla final
void dibujarFinal() {
  noStroke();

  int[] franjas = {
    color(20, 10, 50), color(46, 18, 84), color(96, 28, 108), color(160, 44, 100), color(220, 82, 70),
    color(246, 132, 54), color(255, 184, 70), color(255, 220, 110), color(255, 240, 160)
  };
  for (int i = 0; i < franjas.length; i++) {
    fill(franjas[i]);
    rect(0, i * 56, ANCHO_JUEGO, 57);
  }
  fill(255, 255, 255);
  for (int i = 0; i < 28; i++) {
    float sx = (i * 197 + 40) % ANCHO_JUEGO;
    float sy = (i * 53) % 150 + 6;
    if ((frameCount / 20 + i) % 7 != 0) rect(sx, sy, 4, 4);
  }

  for (int capa = 0; capa < 2; capa++) {
    float r = (capa == 0) ? 120 : 84;
    fill(capa == 0 ? color(255, 205, 100) : color(255, 242, 190));
    for (float dy = -r; dy < r; dy += 8) {
      float hw = sqrt(r * r - (dy + 4) * (dy + 4));
      hw = int(hw / 8) * 8;
      rect(ANCHO_JUEGO / 2 - hw, 330 + dy, 2 * hw, 8);
    }
  }

  fill(color(20, 44, 30));
  rect(0, 500, ANCHO_JUEGO, 200);
  fill(color(44, 92, 48));
  rect(0, 500, ANCHO_JUEGO, 12);
  for (int x = 0; x < ANCHO_JUEGO; x += 32) rect(x, 494, 12, 6);

  fill(color(110, 55, 15));
  rect(470, 254, 160, 246);
  fill(color(255, 244, 190));
  rect(482, 266, 136, 234);
  fill(color(255, 255, 235));
  rect(500, 290, 100, 210);
  fill(color(70, 30, 10));
  rect(ANCHO_JUEGO / 2 - 44, 212, 88, 34);
  textoPixelCentro(nf(PUERTA_FINAL, 3), ANCHO_JUEGO / 2, 219, 3, color(255, 215, 0));

  float cx = 70 + (frameCount * 2) % 400;
  int cuadro = int(frameCount * 0.3) % 5;
  image(spDer[cuadro], cx - SPRITE_W / 2, 508 - SPRITE_H, SPRITE_W, SPRITE_H);

  textoPixelSombra("¡ESCAPASTE!", ANCHO_JUEGO / 2, 24, 12, color(255, 215, 0), color(110, 40, 20));
  textoPixelCentro("SALISTE DEL HOTEL", ANCHO_JUEGO / 2, 128, 4, color(255, 255, 255));

  panelPixel(300, 518, 500, 122);
  lineaStat("ORO JUNTADO", "" + oroJugador, 330, 770, 538, 3);
  lineaStat("TIEMPO", tiempoTexto(segundosPartida()), 330, 770, 571, 3);
  lineaStat("DAÑO RECIBIDO", "" + int(jugador.danioTotal), 330, 770, 604, 3);

  opcionPixel("JUGAR DE NUEVO", 380, 660, 3, opcionFin == 0);
  opcionPixel("MENU", 780, 660, 3, opcionFin == 1);
  lineasCRT();
}
