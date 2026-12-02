// Objetos principales
Jugador jugador;
Suelo suelo;
Puerta puerta;

// Habitacion actual
int contadorHabitaciones = 0;

// Pantalla
boolean PANTALLA_COMPLETA = true;
final int ANCHO_JUEGO = 1100;
final int ALTO_MUNDO = 600;
final int ALTO_HUD = 100;
final int ALTO_JUEGO = ALTO_MUNDO + ALTO_HUD;
final int SUELO_Y = 487;
final int PUERTA_FINAL = 50;

// Estados del juego
final int ESTADO_MENU = 0;
final int ESTADO_CONTROLES = 1;
final int ESTADO_JUEGO = 2;
final int ESTADO_FINAL = 3;
final int ESTADO_OPCIONES = 4;
final int ESTADO_ESTADISTICAS = 5;
final int ESTADO_RANKING = 6;
int estado = ESTADO_MENU;

// Menu
int opcionMenu = 0;
boolean sonidoActivo = true;
int opcionFin = 0;

// Partida
int inicioPartida = 0;
int tiempoFin = 0;
boolean muerteRegistrada = false;

// Inventario
String[] inventario = new String[3];
boolean tieneLlave = false;
boolean llaveAgarrada = false;
int oroJugador = 0;
boolean habitacionTieneCandado = true;

// Imagenes
PImage imgCarrito, imgArmario, imgElevador;
PImage[] imgEstanteria = new PImage[2];
PImage imgDupe, imgScreech;
PImage imgInterruptorOff, imgInterruptorOn, imgRush;
PImage[] imgCuadros;

// Cuadros
String[] nombreCuadros = { "The cake is a Lie", "Rammstein", "Arsenal", "Madrid" };
String textoCuadro = null;
int cuadroHasta = 0;
Cuadro cuadroMirado = null;

// Entidades
boolean eAbajo = false;
Rush rush;
Figure figure;
Screech screech;
// Oscuridad
boolean habitacionOscura = false;

// Habitacion 0
Ascensor ascensorH0;
Recepcion recepcionH0;
CarritoObstaculo[] carritosH0;
CajonTres cajonH0;
boolean hayCajonH0 = false;

// Biblioteca
Habitacion biblioteca;
Habitacion antesBiblioteca;
Habitacion tienda;
int cinematicaTipo = 0;
float PROB_TIMOTHY = 0.005;
int DANIO_TIMOTHY = 5;

int librosJuntados = 0;
boolean[] colorEncontrado = new boolean[8];
int cinematicaT = -1;
int CINEMATICA_DURACION = 300;
boolean viendoNotas = false;
boolean tienePapel = false;
boolean ingresandoCodigo = false;
String codigoTipeado = "";
String mensajeCodigo = "";
int mensajeCodigoHasta = 0;

// Plantillas de habitaciones
Habitacion[] plantillas;
Habitacion hab;
int ultimaPlantilla = -1;
Pared[] sinParedes = new Pared[0];

// Configuracion
void settings() {
  if (PANTALLA_COMPLETA) {
    fullScreen();
  } else {

    float f = min(1.0, min((displayWidth - 40) / (float) ANCHO_JUEGO, (displayHeight - 130) / (float) ALTO_JUEGO));
    size(int(ANCHO_JUEGO * f), int(ALTO_JUEGO * f));
  }
}

// Setup
void setup() {
  if (PANTALLA_COMPLETA) {
    noCursor();
  } else {
    surface.setResizable(true);
  }

  imgCarrito = loadImage("Objetos/obstaculo.png");
  imgArmario = loadImage("Objetos/armario.png");
  imgEstanteria[0] = loadImage("Objetos/Estanteria1.png");
  imgEstanteria[1] = loadImage("Objetos/Estanteria2.png");
  imgElevador = loadImage("Objetos/elevador.png");
  imgInterruptorOff = loadImage("Objetos/interruptorApagado.png");
  imgInterruptorOn = loadImage("Objetos/interruptorPrendido.png");
  imgRush = loadImage("Entidades/rush.png");
  imgDupe = loadImage("Entidades/Dupe.png");
  imgScreech = loadImage("Entidades/Screech.png");
  imgLinterna = loadImage("Items/Linterna.png");
  imgEncendedor = loadImage("Items/Encendedor.png");
  imgGanzua = loadImage("Items/Ganzua.png");
  imgStamina = loadImage("Items/Stamina.png");
  imgCofreCerrado = loadImage("Objetos/CofreCerrado.png");
  imgCofreAbierto = loadImage("Objetos/CofreAbierto.png");
  rush = new Rush(imgRush);
  figure = new Figure();
  screech = new Screech();
  crearLuces();
  cargarSonidos();
  cargarSpritesJugador();

  imgCuadros = new PImage[4];
  imgCuadros[0] = loadImage("Cuadros/TheCakeIsALie.jpg");
  imgCuadros[1] = loadImage("Cuadros/Rammstein.jpg");
  imgCuadros[2] = loadImage("Cuadros/Arsenal.jpg");
  imgCuadros[3] = loadImage("Cuadros/Madrid.jpg");

  crearPlantillas();
  nuevaPartida();
}

// Draw
void draw() {
  background(0);
  float escala = min(width / (float) ANCHO_JUEGO, height / (float) ALTO_JUEGO);
  float offX = (width - ANCHO_JUEGO * escala) / 2;
  float offY = (height - ALTO_JUEGO * escala) / 2;

  pushMatrix();
  translate(offX, offY);
  scale(escala);

  if (estado == ESTADO_MENU) {
    dibujarMenu();
  } else if (estado == ESTADO_CONTROLES) {
    dibujarControles();
  } else if (estado == ESTADO_OPCIONES) {
    dibujarOpciones();
  } else if (estado == ESTADO_ESTADISTICAS) {
    dibujarEstadisticas();
  } else if (estado == ESTADO_RANKING) {
    dibujarRanking();
  } else if (estado == ESTADO_FINAL) {
    dibujarFinal();
  } else {
    dibujarPartida();
  }
  actualizarSonidos();
  popMatrix();

  noStroke();
  fill(0);
  rect(0, 0, offX + 1, height);
  rect(width - offX - 1, 0, offX + 1, height);
  rect(0, 0, width, offY + 1);
  rect(0, height - offY - 1, width, offY + 1);
}

// Teclas apretadas
void keyPressed() {
  boolean esc = (key == ESC);
  if (esc) key = 0;
  if (key == 'e' || key == 'E' || key == ' ') eAbajo = true;

  if (estado == ESTADO_MENU) {
    teclasMenu();
    return;
  }
  if (estado == ESTADO_CONTROLES) {
    if (esc || key == ENTER || key == RETURN || key == ' ') estado = ESTADO_MENU;
    return;
  }
  if (estado == ESTADO_ESTADISTICAS) {
    teclasEstadisticas(esc);
    return;
  }
  if (estado == ESTADO_RANKING) {
    teclasRanking(esc);
    return;
  }
  if (estado == ESTADO_OPCIONES) {
    teclasOpciones(esc);
    return;
  }
  if (estado == ESTADO_FINAL) {
    teclasFin(esc);
    return;
  }
  if (pausado) {
    teclasPausa(esc);
    return;
  }

  if (ingresandoCodigo && !jugador.estaMuerto()) {
    teclasCodigo(esc);
    return;
  }
  if (confirmandoBorrar && !jugador.estaMuerto()) {
    teclasBorrar(esc);
    return;
  }
  if (esc) {
    if (jugador.estaMuerto()) {
      estado = ESTADO_MENU;
      cinematicaT = -1;
    } else {
      pausar();
    }
    return;
  }
  if (cinematicaT >= 0) return;
  if (jugador.estaMuerto()) {
    teclasFin(false);
    return;
  }

  // chequeo de Screech: E (o espacio) para darle a lo rojo
  if ((key == 'e' || key == 'E' || key == ' ') && screech.puedeApretar()) {
    screech.apretar(jugador);
    return;
  }

  // items: teclas 1, 2, 3 (elegir), F (usar), SUPR (tirar)
  if (key >= '1' && key <= '3' && !jugador.enTransicionEscalera) {
    elegirSlot(key - '1');
    return;
  }
  if (key == 'f' || key == 'F') {
    usarElegido();
    return;
  }
  if ((key == DELETE || key == BACKSPACE) && slotElegido >= 0 && inventario[slotElegido] != null) {
    confirmandoBorrar = true;
    opcionBorrar = 1;
    jugador.moviendoIzq = false;
    jugador.moviendoDer = false;
    return;
  }

  if (jugador.esta_escondido || jugador.enTransicionEscalera) {
    if (jugador.esta_escondido && (key == 'e' || key == 'E')) {
      if (contadorHabitaciones > 0) {
        for (int i = 0; i < hab.armarios.length; i++) {
          if (hab.armarios[i].colisiona(jugador)) {
            jugador.esta_escondido = false;
            registrarEncuentro("Hide", true);
            sonar(sArmario);
            return;
          }
        }
      }
    }
    return;
  }

  if (key == 'a' || key == 'A' || keyCode == LEFT) {
    jugador.moviendoIzq = true;
    jugador.moviendoDer = false;
  }
  if (key == 'd' || key == 'D' || keyCode == RIGHT) {
    jugador.moviendoDer = true;
    jugador.moviendoIzq = false;
  }
  if (key == 's' || key == 'S' || keyCode == DOWN) {
    jugador.setAgachado(true);
  }
  if (contadorHabitaciones > 0 && hab.esBiblioteca) {

    if (key == 'w' || key == 'W' || keyCode == UP) jugador.capaFondo = !jugador.capaFondo;
    if (key == 'r' || key == 'R') viendoNotas = !viendoNotas;
  }

  if (key == 'e' || key == 'E') {
    if (contadorHabitaciones == 0) {
      if (recepcionH0.colisionaLlave(jugador) && !llaveAgarrada) {
        llaveAgarrada = true;
        tieneLlave = true;
      }
      else if (hayCajonH0 && cajonH0.colisiona(jugador) && usarCajon(cajonH0)) {

      }
      else {
        usarPuerta();
      }
    } else {
      interactuarHabitacion();
    }
  }
}

// Teclas soltadas
void keyReleased() {
  if (key == 'e' || key == 'E' || key == ' ') {
    eAbajo = false;
    screech.esperaSoltar = false;
  }
  if (estado != ESTADO_JUEGO) return;
  if (key == 'a' || key == 'A' || keyCode == LEFT) jugador.moviendoIzq = false;
  if (key == 'd' || key == 'D' || keyCode == RIGHT) jugador.moviendoDer = false;
  if (key == 's' || key == 'S' || keyCode == DOWN) {
    jugador.setAgachado(false);
  }
}
