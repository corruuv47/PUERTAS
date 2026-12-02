// Sonidos
import processing.sound.*;

SoundFile sMusica, sAlertRush, sRush, sPuertaAbrir, sScreechAtaque, sArmario;
SoundFile sDupe, sFigureRugido;
SoundFile sPasos, sScreech, sStamina, sCajon, sMuerte, sPato, sOscuridad;
boolean musicaActiva = true;
boolean efectosActivos = true;
int opcionOpciones = 0;
boolean musicaSonando = false;
boolean rushSonando = false;
float volumenRush = 1;
int rushAnterior = 3;
boolean muerteSonada = false;

// Pausa
boolean pausado = false;
int opcionPausa = 0;
int inicioPausa = 0;

// Cargar un sonido
SoundFile cargarSonido(String nombre) {
  try {
    return new SoundFile(this, sketchPath("Sonidos/" + nombre));
  } catch (Exception e) {
    println("No se pudo cargar " + nombre);
    return null;
  }
}

// Cargar todos
void cargarSonidos() {
  sMusica = cargarSonido("MusicaLobby.mp3");
  sAlertRush = cargarSonido("AlertRush.mp3");
  sRush = cargarSonido("RushSonido.mp3");
  sPuertaAbrir = cargarSonido("PuertaAbrir.mp3");
  sScreechAtaque = cargarSonido("PuertaEquivocada.mp3");
  sDupe = cargarSonido("GetOut.mp3");
  sFigureRugido = cargarSonido("FigureRugido.mp3");
  sArmario = cargarSonido("EntrarArmario.mp3");
  sPasos = cargarSonido("FigurePasos.mp3");
  sScreech = cargarSonido("ScreechAparece.mp3");
  sStamina = cargarSonido("StaminaDrink.mp3");
  sCajon = cargarSonido("ChestOpen.mp3");
  sMuerte = cargarSonido("Muerte.mp3");
  sPato = cargarSonido("DuckToy.mp3");
  sOscuridad = cargarSonido("Oscuridad.mp3");
}

// Efectos activados?
boolean efectosOn() {
  return sonidoActivo && efectosActivos;
}

// Sonar
void sonar(SoundFile s) {
  if (s == null || !efectosOn()) return;
  s.play();
}

// Parar los sonidos de la partida
void detenerSonidosPartida() {
  if (rushSonando && sRush != null) sRush.stop();
  rushSonando = false;
  if (sPasos != null && sPasos.isPlaying()) sPasos.stop();
  if (sFigureRugido != null && sFigureRugido.isPlaying()) sFigureRugido.stop();
}

// Actualizar los sonidos (cada frame)
void actualizarSonidos() {
  // musica del menu
  boolean enMenu = (estado == ESTADO_MENU || estado == ESTADO_CONTROLES || estado == ESTADO_OPCIONES || estado == ESTADO_ESTADISTICAS || estado == ESTADO_RANKING);
  boolean quiere = sonidoActivo && musicaActiva && enMenu;
  if (sMusica != null) {
    if (quiere && !musicaSonando) {
      sMusica.loop();
      musicaSonando = true;
    } else if (!quiere && musicaSonando) {
      sMusica.stop();
      musicaSonando = false;
    }
  }
  if (estado != ESTADO_JUEGO) {
    detenerSonidosPartida();
    return;
  }
  if (pausado) return;

  // muerte
  if (jugador.estaMuerto()) {
    if (!muerteSonada) {
      muerteSonada = true;
      detenerSonidosPartida();
      sonar(sMuerte);
    }
    return;
  }

  // Rush
  if (rush.estado == 1 && rushAnterior != 1) sonar(sAlertRush);
  if (rush.estado == 2 && rushAnterior != 2 && sRush != null && efectosOn()) {
    volumenRush = 1;
    sRush.amp(1);
    sRush.play();
    rushSonando = true;
  }
  if (rush.estado != 2 && rushSonando) {
    volumenRush -= 0.006;
    if (volumenRush <= 0) {
      sRush.stop();
      rushSonando = false;
    } else {
      sRush.amp(volumenRush);
    }
  }
  rushAnterior = rush.estado;

  // pasos de Figure
  boolean camina = contadorHabitaciones > 0 && hab.esBiblioteca && figure.activo() && figure.pausa <= 0;
  if (sPasos != null && efectosOn()) {
    if (camina && !sPasos.isPlaying()) {
      float d = abs(figure.x - (jugador.posicion.x + jugador.w / 2));
      sPasos.amp(constrain(1 - d / 800.0, 0.2, 1));
      sPasos.play();
    } else if (!camina && sPasos.isPlaying()) {
      sPasos.stop();
    }
  }
}

// Pausar
void pausar() {
  pausado = true;
  opcionPausa = 0;
  inicioPausa = millis();
  jugador.moviendoIzq = false;
  jugador.moviendoDer = false;
  if (rushSonando && sRush != null) sRush.pause();
  if (sPasos != null && sPasos.isPlaying()) sPasos.stop();
}

// Continuar
void reanudar() {
  pausado = false;
  inicioPartida += millis() - inicioPausa;
  if (rushSonando && sRush != null && efectosOn()) sRush.play();
}

// Teclas de la pausa
void teclasPausa(boolean esc) {
  if (esc) {
    reanudar();
  } else if (key == 'w' || key == 'W' || keyCode == UP) {
    opcionPausa = 0;
  } else if (key == 's' || key == 'S' || keyCode == DOWN) {
    opcionPausa = 1;
  } else if (key == ENTER || key == RETURN || key == ' ' || key == 'e' || key == 'E') {
    if (opcionPausa == 0) {
      reanudar();
    } else {
      pausado = false;
      cinematicaT = -1;
      detenerSonidosPartida();
      estado = ESTADO_MENU;
    }
  }
}

// Menu de pausa
void dibujarPausa() {
  if (!pausado) return;
  noStroke();
  fill(0, 170);
  rect(0, 0, ANCHO_JUEGO, ALTO_JUEGO);
  panelPixel(330, 190, 440, 270);
  textoPixelSombra("PAUSA", ANCHO_JUEGO / 2, 226, 7, color(255, 215, 0), color(90, 40, 5));
  opcionPixel("CONTINUAR", ANCHO_JUEGO / 2, 330, 4, opcionPausa == 0);
  opcionPixel("IR AL MENU", ANCHO_JUEGO / 2, 390, 4, opcionPausa == 1);
}

// Teclas de las opciones
void teclasOpciones(boolean esc) {
  if (esc || key == 'b' || key == 'B') {
    estado = ESTADO_MENU;
  } else if (key == 'w' || key == 'W' || keyCode == UP) {
    opcionOpciones = (opcionOpciones + 2) % 3;
  } else if (key == 's' || key == 'S' || keyCode == DOWN) {
    opcionOpciones = (opcionOpciones + 1) % 3;
  } else if (key == ENTER || key == RETURN || key == ' ' || key == 'e' || key == 'E' ||
             key == 'a' || key == 'A' || key == 'd' || key == 'D' || keyCode == LEFT || keyCode == RIGHT) {
    if (opcionOpciones == 0) sonidoActivo = !sonidoActivo;
    else if (opcionOpciones == 1) musicaActiva = !musicaActiva;
    else efectosActivos = !efectosActivos;
  }
}
