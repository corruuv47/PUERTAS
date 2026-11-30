// Nueva partida
void nuevaPartida() {
  contadorHabitaciones = 0;
  tieneLlave = false;
  tienePapel = false;
  viendoNotas = false;
  ingresandoCodigo = false;
  llaveAgarrada = false;
  oroJugador = 0;
  habitacionTieneCandado = true;
  ultimaPlantilla = -1;
  rush.reiniciar();
  figure.reiniciar();
  screech.reiniciar();
  habitacionOscura = false;
  librosJuntados = 0;
  inicioPartida = millis();
  muerteRegistrada = false;
  reiniciarRegistros();
  muerteSonada = false;
  pausado = false;
  detenerSonidosPartida();
  for (int i = 0; i < inventario.length; i++) inventario[i] = null;
  reiniciarItems();

  suelo = new Suelo(0, SUELO_Y, ANCHO_JUEGO, ALTO_MUNDO - SUELO_Y);
  puerta = new Puerta(986, suelo.y - 132, 75, 132);

  ascensorH0 = new Ascensor(ANCHO_JUEGO / 2 - 90, suelo.y - 200, 180, 200);
  jugador = new Jugador(ascensorH0.x + (ascensorH0.w - 40) / 2, suelo.y - 90, 40, 90);

  recepcionH0 = new Recepcion(70, suelo.y - 75, 140, 75);

  carritosH0 = new CarritoObstaculo[2];
  carritosH0[0] = new CarritoObstaculo(320, suelo.y - 105, 100, 105);
  carritosH0[1] = new CarritoObstaculo(680, suelo.y - 105, 100, 105);

  if (random(1) < 0.5) {
    hayCajonH0 = true;
    cajonH0 = new CajonTres(838, suelo.y - 65, 90, 65);
    cajonH0.sortear();
  } else {
    hayCajonH0 = false;
  }
}

// Dibujar la partida
void dibujarPartida() {
  noStroke();
  fill(30);
  rect(0, 0, ANCHO_JUEGO, ALTO_MUNDO);

  boolean muerto = jugador.estaMuerto();
  if (muerto && !muerteRegistrada) {
    muerteRegistrada = true;
    ingresandoCodigo = false;
    tiempoFin = millis();
    opcionFin = 0;
    guardarPartida(false, jugador.causaMuerte);
  }

  pushMatrix();
  if (rush.pasando()) translate(random(-3, 3), random(-3, 3));
  suelo.dibujar();

  Obstaculo[] obsActuales;
  Pared[] paredesActuales = sinParedes;
  float sueloActual = suelo.y;

  if (contadorHabitaciones == 0) {
    ascensorH0.dibujar();
    recepcionH0.dibujar();
    for (int i = 0; i < carritosH0.length; i++) {
      carritosH0[i].dibujar();
    }
    if (hayCajonH0) {
      cajonH0.dibujar();
    }
    obsActuales = carritosH0;
  } else {
    hab.dibujar();
    obsActuales = hab.carritos;
    paredesActuales = hab.paredesColision;
    if (hab.plataforma != null && jugador.enSegundoPiso) sueloActual = hab.plataforma.y;
  }

  puerta.dibujar(contadorHabitaciones + 1, habitacionTieneCandado);
  if (contadorHabitaciones > 0) figure.dibujar(false);

  if (!muerto && cinematicaT < 0 && !pausado) {
    jugador.actualizar(sueloActual, obsActuales, paredesActuales);
    actualizarItems();
    if (contadorHabitaciones > 0) rush.actualizar(jugador);
    figure.actualizar(jugador);
    if (contadorHabitaciones > 0) screech.actualizar(jugador);
  }

  if (!jugador.esta_escondido && !jugador.capaFondo) {
    jugador.dibujar();
  }
  if (contadorHabitaciones > 0 && hab.esBiblioteca) {
    figure.dibujarFantasma();
    if (jugador.capaFondo && !jugador.esta_escondido) jugador.dibujarFantasma();
  }
  if (habitacionOscura && contadorHabitaciones > 0) {
    dibujarOscuridad();
    if (!jugador.esta_escondido && !jugador.capaFondo) jugador.dibujar();
  }
  if (!muerto) mostrarMensajesInteraccion();
  dibujarNombreCuadro();
  dibujarAvisoJugador();
  rush.dibujar();
  rush.dibujarAviso(jugador);
  screech.dibujar(jugador);
  figure.dibujarRuido();
  dibujarCuentaHide();
  if (contadorHabitaciones > 0 && hab.esBiblioteca) {
    noStroke();
    fill(4, 3, 9, 200);
    rect(796, 12, 296, 82);
    dibujarLibrosHUD(18);
  }
  if (contadorHabitaciones > 0 && hab.esBiblioteca && viendoNotas) dibujarNotas();
  if (ingresandoCodigo) dibujarPanelCodigo();
  popMatrix();

  dibujarHUD();
  dibujarConfirmarBorrar();
  if (cinematicaT >= 0) {
    if (cinematicaTipo == 0) dibujarCinematicaBiblioteca();
    else dibujarCinematicaSalida();
  }

  if (jugador.destelloDanio > 0) {
    noStroke();
    fill(200, 0, 0, jugador.destelloDanio * 6);
    rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
    jugador.destelloDanio--;
  }
  if (muerto) dibujarMuerte();
  dibujarPausa();
}

// Empezar partida
void empezarPartida() {
  nuevaPartida();
  estado = ESTADO_JUEGO;
}

// Ganar
void ganar() {
  sonar(sPuertaAbrir);
  estado = ESTADO_FINAL;
  tiempoFin = millis();
  opcionFin = 0;
  cerrarEncuentrosHabitacion();
  guardarPartida(true, "Ninguna");
}

// Segundos de la partida
int segundosPartida() {
  int fin = (estado == ESTADO_JUEGO && !jugador.estaMuerto()) ? millis() : tiempoFin;
  return max(0, (fin - inicioPartida) / 1000);
}

// Mensajes de "Tocar E"
void mostrarMensajesInteraccion() {
  fill(255, 255, 0);
  textSize(15);
  textAlign(CENTER);

  if (contadorHabitaciones == 0) {
    if (recepcionH0.colisionaLlave(jugador) && !llaveAgarrada) {
      text("Tocar E para agarrar llave", recepcionH0.x + 45, recepcionH0.y - 145);
    } else if (hayCajonH0 && cajonH0.colisiona(jugador)) {
      String msg = cajonH0.obtenerMensaje();
      if (msg != null) text(msg, cajonH0.x + cajonH0.w / 2, cajonH0.y - 15);
    }
  } else {
    for (int i = 0; i < hab.armarios.length; i++) {
      Armario a = hab.armarios[i];
      if (a.colisiona(jugador)) {
        String txt = jugador.esta_escondido ? "Tocar E para salir" : "Tocar E para esconderse";
        text(txt, a.x + a.w / 2, a.y - 15);
      }
    }

    for (int i = 0; i < hab.estantes.length; i++) {
      Estante e = hab.estantes[i];
      if (millis() < e.mensajeHasta) {
        text(e.mensaje, e.x + e.w / 2, e.y - 15);
      } else if (!e.revisado && e.cerca(jugador)) {
        text("Tocar E para agarrar el libro", e.x + e.w / 2, e.y - 15);
      }
    }
    if (hab.escritorio != null && !hab.escritorio.papelTomado && hab.escritorio.cerca(jugador)) {
      text("Tocar E para agarrar el papel", hab.escritorio.x + hab.escritorio.w / 2, hab.escritorio.y - 45);
    }

    Escalera esc = hab.escaleraCerca(jugador);
    if (esc != null && !jugador.enTransicionEscalera) {
      if (!jugador.enSegundoPiso) {
        text("Tocar E para subir", esc.x + esc.w / 2, esc.y - 15);
      } else {
        text("Tocar E para bajar", esc.x + esc.w / 2, esc.y - 15);
      }
    }

    for (int i = 0; i < hab.cajones.length; i++) {
      CajonTres c = hab.cajones[i];
      if (c.colisiona(jugador)) {
        String msg = c.obtenerMensaje();
        if (msg != null) text(msg, c.x + c.w / 2, c.y - 15);
      }
    }

    if (hab.interruptor != null && !hab.interruptor.activado && hab.interruptor.colisiona(jugador)) {
      text("Tocar E para usar el interruptor", hab.interruptor.x + hab.interruptor.w / 2, hab.interruptor.y - 15);
    }

    for (int i = 0; i < hab.falsas.length; i++) {
      PuertaFalsa f = hab.falsas[i];
      if (!f.usada && f.colisiona(jugador)) {
        String msg = rush.activo() ? "No se puede abrir: ¡Rush viene!" : f.obtenerMensaje(f.conCandado, tieneLlave);
        text(msg, f.x + f.w / 2, f.y - 15);
      }
    }

    for (int i = 0; i < hab.cofres.length; i++) {
      Cofre c = hab.cofres[i];
      String msg = c.colisiona(jugador) ? c.obtenerMensaje() : null;
      if (msg != null) text(msg, c.x + c.w / 2, c.y - (c.abierto ? 50 : 20));
    }

    for (int i = 0; i < hab.vitrinas.length; i++) {
      Vitrina v = hab.vitrinas[i];
      if (!v.vendido && v.cerca(jugador)) {
        text("Tocar E para comprar (" + v.precio + " oro)", v.x + v.w / 2, v.y - 160);
      }
    }

    for (int i = 0; i < hab.cuadros.length; i++) {
      Cuadro c = hab.cuadros[i];
      if (!c.cerca(jugador)) continue;
      if (!hayCajonPendiente()) {
        text("Tocar E para mirar el cuadro", c.x + c.w / 2, c.y + c.h + 26);
      }
    }
  }

  if (puerta.colisiona(jugador)) {
    String msg = rush.activo() ? "No se puede abrir: ¡Rush viene!" : puerta.obtenerMensaje(habitacionTieneCandado, tieneLlave || tieneGanzua());
    if (contadorHabitaciones > 0 && hab.esBiblioteca && !rush.activo()) {
      msg = "Tocar E para escribir el codigo";
    }
    text(msg, constrain(puerta.x + puerta.w / 2, 140, ANCHO_JUEGO - 140), puerta.y - 15);
  }

  textAlign(LEFT);
}

// Cinematica de la biblioteca
void dibujarCinematicaBiblioteca() {
  int t = cinematicaT;
  float cx = ANCHO_JUEGO / 2;
  float py = 70, ph = 460;
  noStroke();
  fill(0);
  rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);

  float apertura = constrain((t - 40) / 100.0, 0, 1);
  if (apertura > 0) {
    for (int i = 0; i < 6; i++) {
      fill(255, 225, 150, 28 * apertura);
      rect(cx - 120 * apertura - i * 24, 120 - i * 10, 240 * apertura + i * 48, 400 + i * 20);
    }
  }

  float hoja = 130 * (1 - apertura);
  fill(185, 122, 87);
  rect(cx - 150, py - 20, 300, ph + 30);
  fill(60, 40, 28);
  rect(cx - 130, py, 260, ph);
  if (apertura > 0) {
    fill(255, 232, 170, 60 + 180 * apertura);
    rect(cx - 130, py, 260, ph);
  }

  // Figure sale y amaga
  if (t >= 120 && t < 270) {
    float k;
    if (t < 200) k = 0.6 + (t - 120) * 0.005;
    else if (t < 222) k = 1.0 + (t - 200) * 0.05;
    else k = 2.1 - (t - 222) * 0.025;
    float a = (t < 150) ? (t - 120) * 8.5 : (t > 250 ? 255 - (t - 250) * 12 : 255);
    float fw = 230 * k;
    float fh = 300 * k;
    float base = py + ph + (k - 1) * 150;
    float sacudida = (t >= 200 && t < 235) ? random(-6, 6) : 0;
    tint(255, constrain(a, 0, 255));
    image(figure.izq[1], cx - fw / 2 + sacudida, base - fh, fw, fh);
    noTint();
    if (t >= 205 && t < 232) {
      noStroke();
      fill(150, 0, 0, 70);
      rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
    }
  }

  fill(97, 64, 46);
  rect(cx - 130, py, hoja, ph);
  rect(cx + 130 - hoja, py, hoja, ph);
  textoPixelCentro("025", cx, py - 56, 4, color(255, 215, 0));

  if (t < 30) {
    fill(0, 255 - t * 8.5);
    rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
  }
  if (t > 265) {
    fill(0, constrain(255 * (t - 265) / 35.0, 0, 255));
    rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
  }

  if (!pausado) cinematicaT++;
  if (cinematicaT >= CINEMATICA_DURACION) cinematicaT = -1;
}

// Cinematica de salida
void dibujarCinematicaSalida() {
  int t = cinematicaT;
  float cx = ANCHO_JUEGO / 2;
  noStroke();

  if (t < 150) {
    fill(10, 6, 4);
    rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
    float apertura = constrain((t - 20) / 80.0, 0, 1);
    float py = 70, ph = 460;

    if (apertura > 0) {
      for (int i = 0; i < 7; i++) {
        fill(255, 225, 150, 26 * apertura);
        rect(cx - 130 * apertura - i * 26, py - i * 8, 260 * apertura + i * 52, ph + i * 16);
      }
    }
    fill(185, 122, 87);
    rect(cx - 150, py - 20, 300, ph + 30);
    fill(255, 232, 170, 60 + 190 * apertura);
    rect(cx - 130, py, 260, ph);
    float hoja = 130 * (1 - apertura);
    fill(97, 64, 46);
    rect(cx - 130, py, hoja, ph);
    rect(cx + 130 - hoja, py, hoja, ph);
    textoPixelCentro("026", cx, py - 56, 4, color(255, 215, 0));

    if (t < 20) {
      fill(0, 255 - t * 12.75);
      rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
    }
    if (t > 100) {
      fill(255, constrain((t - 100) * 5, 0, 255));
      rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
    }
  } else {
    fill(255, 255 * (CINEMATICA_DURACION - t) / 30.0);
    rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
  }

  if (!pausado) cinematicaT++;
  if (cinematicaT >= CINEMATICA_DURACION) cinematicaT = -1;
}

// Nombre del cuadro
void dibujarNombreCuadro() {
  if (textoCuadro == null || millis() > cuadroHasta) return;
  textAlign(CENTER);
  textSize(18);
  fill(255, 255, 0);
  text(textoCuadro, ANCHO_JUEGO / 2, SUELO_Y + 62);
}

// Cuenta de Hide
void dibujarCuentaHide() {
  if (contadorHabitaciones == 0 || !jugador.esta_escondido) return;
  int resta = HIDE_MAX_FRAMES - jugador.framesEscondido;
  if (resta > HIDE_CUENTA) return;

  int n = constrain(ceil(resta / 60.0), 0, 5);
  for (int i = 0; i < hab.armarios.length; i++) {
    Armario a = hab.armarios[i];
    if (a.colisiona(jugador)) {
      textoPixelCentro("" + n, a.x + a.w / 2, a.y - 80, 8, n <= 1 ? color(255, 50, 50) : color(255, 215, 0));
    }
  }
}

// Papel de la biblioteca
void dibujarHojaPapel(float px, float py, float pw, float ph) {
  int tinta = color(38, 44, 96);
  pushMatrix();
  translate(px + pw / 2, py + ph / 2);
  rotate(-0.035);
  translate(-pw / 2, -ph / 2);
  noStroke();
  fill(0, 0, 0, 90);
  rect(7, 8, pw, ph);
  fill(240, 229, 196);
  rect(0, 0, pw, ph);
  fill(226, 212, 176);
  rect(0, ph - 6, pw, 6);
  triangle(pw - 30, ph, pw, ph, pw, ph - 30);
  fill(250, 244, 222);
  triangle(pw - 30, ph, pw - 30, ph - 30, pw, ph - 30);
  stroke(184, 198, 214);
  strokeWeight(1);
  for (float ry = 74; ry < ph - 24; ry += 38) line(10, ry, pw - 10, ry);
  stroke(216, 120, 120);
  line(46, 10, 46, ph - 10);
  noStroke();
  fill(250, 235, 140, 190);
  rect(pw / 2 - 40, -9, 80, 20);

  float paso = (pw - 70) / LIBROS_NECESARIOS;
  for (int p = 0; p < LIBROS_NECESARIOS; p++) {
    int c = hab.colorDePosicion[p];
    int col = colorDeLibro(c);
    int oscuro = lerpColor(col, color(0), 0.35);
    float tam = 32 + 4 * sin(p * 2.3);
    float sx = 52 + p * paso;
    float sy = ph / 2 - tam / 2 + 3 * sin(p * 1.7 + 0.5);
    pushMatrix();
    translate(sx + tam / 2, sy + tam / 2);
    rotate(0.07 * sin(p * 3.3 + 1));
    translate(-tam / 2, -tam / 2);
    strokeCap(ROUND);
    stroke(col);
    strokeWeight(5);
    for (float zy = 3; zy < tam - 1; zy += 6) {
      float j1 = 3 * sin(p * 5.7 + zy), j2 = 3 * sin(p * 2.9 + zy * 1.3);
      line(-1 + j1, zy, tam + 1 + j2, zy + 3 * sin(zy + p));
    }
    stroke(oscuro);
    strokeWeight(3);
    line(-2, 1, tam + 2, -1 + 2 * sin(p));
    line(tam + 1, -2, tam - 1, tam + 3);
    line(tam + 2, tam - 1, 2 * cos(p), tam + 1);
    line(-1, tam + 2, 1 + sin(p * 2), 6 + 2 * cos(p));
    strokeCap(SQUARE);
    noStroke();
    popMatrix();
  }

  int lapiz = color(92, 92, 104);
  for (int p = 0; p < LIBROS_NECESARIOS; p++) {
    float nx = 52 + p * paso + 11;
    pushMatrix();
    translate(nx, ph / 2 + 36 + 3 * sin(p * 2.1));
    rotate(0.15 * sin(p * 5.3));
    textoPixel("" + (p + 1), 0, 0, 3, lapiz);
    popMatrix();
  }

  noFill();
  stroke(lapiz);
  strokeWeight(2);

  ellipse(86, 74, 36, 34);
  fill(lapiz); ellipse(79, 69, 4, 4); ellipse(93, 69, 4, 4); noFill();
  arc(86, 76, 20, 14, 0.2, PI - 0.2);

  ellipse(176, 70, 22, 22);
  for (int r = 0; r < 8; r++) {
    float ang = r * TWO_PI / 8 + 0.2;
    line(176 + cos(ang) * 15, 70 + sin(ang) * 15, 176 + cos(ang) * 24, 70 + sin(ang) * 24);
  }

  beginShape();
  for (int r = 0; r < 10; r++) {
    float rad = (r % 2 == 0) ? 17 : 7;
    float ang = -HALF_PI + r * PI / 5;
    vertex(240 + cos(ang) * rad, 70 + sin(ang) * rad);
  }
  endShape(CLOSE);

  beginShape();
  vertex(120, 138); bezierVertex(100, 120, 112, 106, 120, 118); bezierVertex(128, 106, 140, 120, 120, 138);
  endShape();

  for (int r = 0; r < 5; r++) {
    float ang = r * TWO_PI / 5;
    ellipse(222 + cos(ang) * 9, 106 + sin(ang) * 9, 10, 10);
  }
  ellipse(222, 106, 8, 8);
  line(222, 116, 224, 134);
  noStroke();
  popMatrix();
}

// Notas (tecla R)
void dibujarNotas() {
  float px = 20, py = 100, pw = 290, ph = 330;
  if (!tienePapel) {
    panelPixel(px, py, pw, ph);
    textoPixelCentro("NOTAS", px + pw / 2, py + 18, 3, color(255, 215, 0));
  }
  if (!tienePapel) {
    textoPixel("TODAVIA NO TENES", px + 24, py + 62, 2, color(235, 225, 200));
    textoPixel("EL PAPEL. ESTA EN", px + 24, py + 86, 2, color(235, 225, 200));
    textoPixel("EL ESCRITORIO", px + 24, py + 110, 2, color(235, 225, 200));
  } else {
    dibujarHojaPapel(px, py, pw, ph);
  }
  textoPixelCentro("TOCAR R PARA", px + pw / 2, py + ph + 18, 2, color(235, 225, 200));
  textoPixelCentro("ABRIR O CERRAR", px + pw / 2, py + ph + 40, 2, color(235, 225, 200));
}

// Panel del codigo
void dibujarPanelCodigo() {
  float px = ANCHO_JUEGO / 2 - 230;
  panelPixel(px, 70, 460, 190);
  textoPixelCentro("CODIGO DE LA PUERTA", ANCHO_JUEGO / 2, 92, 3, color(255, 215, 0));
  for (int i = 0; i < LIBROS_NECESARIOS; i++) {
    float bx = ANCHO_JUEGO / 2 - 5 * 38 + i * 76 + 6;
    noStroke();
    fill(color(190, 135, 50));
    rect(bx, 130, 64, 70);
    fill(8, 6, 4);
    rect(bx + 3, 133, 58, 64);
    if (i < codigoTipeado.length()) {
      textoPixelCentro("" + codigoTipeado.charAt(i), bx + 32, 146, 7, color(255, 240, 200));
    } else if (i == codigoTipeado.length() && (frameCount / 20) % 2 == 0) {
      fill(255, 215, 0);
      rect(bx + 14, 188, 36, 4);
    }
  }
  if (millis() < mensajeCodigoHasta) {
    textoPixelCentro(mensajeCodigo, ANCHO_JUEGO / 2, 214, 3, color(255, 60, 60));
  } else {
    textoPixelCentro("ENTER PROBAR   ESC SALIR", ANCHO_JUEGO / 2, 222, 2, color(154, 145, 133));
  }
}

// Hay cajon pendiente
boolean hayCajonPendiente() {
  for (int i = 0; i < hab.cajones.length; i++) {
    CajonTres c = hab.cajones[i];
    if (c.colisiona(jugador) && c.obtenerMensaje() != null) return true;
  }
  return false;
}

// Oscuridad
float PROB_OSCURA_BASE = 0.12;
float PROB_OSCURA_POR_PUERTA = 0.006;
float PROB_OSCURA_MAX = 0.35;
int PRIMERA_OSCURA = 8;

// Probabilidad de habitacion oscura
float probOscura(int numeroHabitacion) {
  if (numeroHabitacion < PRIMERA_OSCURA) return 0;
  return min(PROB_OSCURA_MAX, PROB_OSCURA_BASE + PROB_OSCURA_POR_PUERTA * (numeroHabitacion - PRIMERA_OSCURA));
}

// Luces
PImage[] luzLinterna = new PImage[2];
PImage luzEncendedor, brilloEncendedor;
float LARGO_HAZ = 340;
float ANGULO_HAZ = 0.42;
float RADIO_ENCENDEDOR_LUZ = 70;

// Crear las mascaras de luz (una sola vez)
void crearLuces() {
  int atras = 40;
  int w = (int) LARGO_HAZ + atras;
  int h = 300;
  luzLinterna[1] = createImage(w, h, ARGB);
  luzLinterna[0] = createImage(w, h, ARGB);
  luzLinterna[1].loadPixels();
  luzLinterna[0].loadPixels();
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      float u = x - atras;
      float v = y - h / 2.0;
      float luz = 0;
      float d = sqrt(u * u + v * v);
      if (d < 42) luz = 1 - d / 42;
      if (u > 0) {
        float ang = abs(atan2(v, u));
        float porAngulo = 1 - pow(ang / ANGULO_HAZ, 2);
        float porLargo = 1 - pow(u / LARGO_HAZ, 2.0);
        if (porAngulo > 0 && porLargo > 0) luz = max(luz, porAngulo * porLargo);
      }
      int c = color(0, 0, 0, 245 * (1 - constrain(luz, 0, 1)));
      luzLinterna[1].pixels[y * w + x] = c;
      luzLinterna[0].pixels[y * w + (w - 1 - x)] = c;
    }
  }
  luzLinterna[1].updatePixels();
  luzLinterna[0].updatePixels();

  int t = (int) (RADIO_ENCENDEDOR_LUZ * 2);
  luzEncendedor = createImage(t, t, ARGB);
  brilloEncendedor = createImage(t, t, ARGB);
  luzEncendedor.loadPixels();
  brilloEncendedor.loadPixels();
  for (int y = 0; y < t; y++) {
    for (int x = 0; x < t; x++) {
      float d = dist(x, y, t / 2.0, t / 2.0) / RADIO_ENCENDEDOR_LUZ;
      float luz = constrain(1 - pow(constrain((d - 0.1) / 0.9, 0, 1), 1.2), 0, 1);
      luzEncendedor.pixels[y * t + x] = color(0, 0, 0, 245 * (1 - luz));
      brilloEncendedor.pixels[y * t + x] = color(255, 190, 60, 70 * luz);
    }
  }
  luzEncendedor.updatePixels();
  brilloEncendedor.updatePixels();
}

// Dibujar la oscuridad
void dibujarOscuridad() {
  noStroke();
  if (luzActiva == null) {
    fill(0, 242);
    rect(0, 0, ANCHO_JUEGO, ALTO_MUNDO);
    return;
  }
  float cx = jugador.posicion.x + jugador.w / 2;
  float cy = jugador.posicion.y + jugador.h * 0.35;
  PImage m;
  float ox, oy;
  boolean encendedor = luzActiva.equals("ENCENDEDOR");
  if (!encendedor && cargaLinterna < 20 && frameCount % 25 < 4) encendedor = true;
  if (encendedor) {
    m = luzEncendedor;
    ox = cx - m.width / 2;
    oy = cy - m.height / 2;
  } else if (jugador.direccion == 1) {
    m = luzLinterna[1];
    ox = cx - 40;
    oy = cy - m.height / 2;
  } else {
    m = luzLinterna[0];
    ox = cx - (m.width - 40);
    oy = cy - m.height / 2;
  }
  fill(0, 245);
  rect(0, 0, ANCHO_JUEGO, max(0, oy + 1));
  rect(0, min(ALTO_MUNDO, oy + m.height - 1), ANCHO_JUEGO, max(0, ALTO_MUNDO - (oy + m.height - 1)));
  rect(0, max(0, oy), max(0, ox + 1), min(ALTO_MUNDO, oy + m.height) - max(0, oy));
  rect(min(ANCHO_JUEGO, ox + m.width - 1), max(0, oy), max(0, ANCHO_JUEGO - (ox + m.width - 1)), min(ALTO_MUNDO, oy + m.height) - max(0, oy));
  image(m, ox, oy);
  if (luzActiva.equals("ENCENDEDOR")) image(brilloEncendedor, cx - brilloEncendedor.width / 2, cy - brilloEncendedor.height / 2);
}

