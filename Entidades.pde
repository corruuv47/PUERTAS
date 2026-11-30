// Rush
float PROB_RUSH_BASE = 0.15;
float PROB_RUSH_POR_PUERTA = 0.01;
float PROB_RUSH_MAX = 0.5;
int RUSH_AVISO = 420;
float RUSH_VELOCIDAD = 20;
float RUSH_TAMANIO = 200;
int DANIO_RUSH = 100;

// Dupe
float PROB_DUPE_BASE = 0.25;
float PROB_DUPE_POR_PUERTA = 0.006;
float PROB_DUPE_MAX = 0.6;
int DANIO_DUPE = 35;

// Hide
int HIDE_MAX_FRAMES = 900;
int HIDE_CUENTA = 300;
int DANIO_HIDE = 35;
int HIDE_REINICIO = 180;

// Figure
float FIGURE_VEL_PATRULLA = 1.6;
float FIGURE_VEL_PERSIGUE = 7.5;
int FIGURE_ESPERA = 150;
int DANIO_FIGURE = 100;
int FIGURE_PAUSA_GOLPE = 80;
float FIGURE_ALTO = 150;
float FIGURE_ANCHO = 115;
float FIGURE_VEL_CARRIL = 0.03;
int FIGURE_REACCION = 45;
float FIGURE_PROB_FRENTE = 0.5;
float FIGURE_UMBRAL_RUIDO = 40;
float FIGURE_RUIDO_SUBE = 4;
float FIGURE_RUIDO_BAJA = 2.5;

// Probabilidad de Rush
float probRush(int numeroHabitacion) {
  return min(PROB_RUSH_MAX, PROB_RUSH_BASE + PROB_RUSH_POR_PUERTA * numeroHabitacion);
}

// Probabilidad de Dupe
float probDupe(int numeroHabitacion) {
  return min(PROB_DUPE_MAX, PROB_DUPE_BASE + PROB_DUPE_POR_PUERTA * numeroHabitacion);
}

// Clase Rush
class Rush {
  PImage img;
  int estado = 3;
  int timer = 0;
  float x = 0;
  int dir = 1;

  Rush(PImage img) {
    this.img = img;
  }

  // Preparar en la habitacion
  void prepararHabitacion(boolean hay) {
    if (hay) {
      estado = 1;
      timer = RUSH_AVISO;
      dir = (random(1) < 0.5) ? 1 : -1;
    } else {
      estado = 3;
    }
  }

  // Reiniciar
  void reiniciar() {
    estado = 3;
  }

  // Esta activo?
  boolean activo() {
    return estado == 1 || estado == 2;
  }

  // Esta pasando?
  boolean pasando() {
    return estado == 2;
  }

  // Centro en Y
  float centroY() {
    return SUELO_Y - RUSH_TAMANIO * 0.32;
  }

  // Actualizar
  void actualizar(Jugador j) {
    if (estado == 1) {
      timer--;
      if (timer <= 0) {
        estado = 2;
        x = (dir == 1) ? -RUSH_TAMANIO : ANCHO_JUEGO + RUSH_TAMANIO;
      }
    } else if (estado == 2) {
      x += dir * RUSH_VELOCIDAD;
      if (!j.esta_escondido && golpea(j)) {
        registrarEncuentro("Rush", false);
        j.recibirDanio(DANIO_RUSH, "Rush");
      }
      if (x < -RUSH_TAMANIO * 1.5 || x > ANCHO_JUEGO + RUSH_TAMANIO * 1.5) {
        estado = 3;
        registrarEncuentro("Rush", true);
      }
    }
  }

  // Golpea al jugador
  boolean golpea(Jugador j) {
    float mitadAncho = RUSH_TAMANIO * 0.25;
    return j.posicion.x < x + mitadAncho && j.posicion.x + j.w > x - mitadAncho;
  }

  // Dibujar
  void dibujar() {
    if (estado != 2) return;
    float cy = centroY();

    noStroke();
    fill(0, 0, 0, 90);
    rect(x - RUSH_TAMANIO * 0.25, 0, RUSH_TAMANIO * 0.5, ALTO_MUNDO);
    pushMatrix();
    translate(x, cy);
    if (dir == -1) scale(-1, 1);
    image(img, -RUSH_TAMANIO / 2, -RUSH_TAMANIO / 2, RUSH_TAMANIO, RUSH_TAMANIO);
    popMatrix();
  }

  // Dibujar el aviso (!)
  void dibujarAviso(Jugador j) {
    if (!activo() || j.esta_escondido) return;
    boolean prendido = (frameCount / 8) % 2 == 0;
    fill(prendido ? color(255, 40, 40) : color(170, 0, 0));
    textSize(60);
    textAlign(CENTER, CENTER);
    text("!", j.posicion.x + j.w / 2, j.posicion.y - 26);
    textAlign(LEFT, BASELINE);
  }
}

// Clase PuertaFalsa (Dupe)
class PuertaFalsa extends Puerta {
  int numero;
  boolean usada = false;
  boolean conCandado = false;

  PuertaFalsa(float x, float y, float w, float h, int numero, boolean conCandado) {
    super(x, y, w, h);
    this.numero = numero;
    this.conCandado = conCandado;
  }

  // Dibujar puerta falsa
  void dibujarFalsa() {
    if (!usada) {
      dibujar(numero, conCandado);
      return;
    }

    pushMatrix();
    translate(x, y);
    dibujarDupeAbierta();
    popMatrix();
  }
}

// Dupe: puerta abierta
void dibujarDupeAbierta() {
  image(imgDupe, 0, 0, 75, 132);
}

// Clase Figure
class Figure {
  PImage[] izq = new PImage[4];
  PImage[] der = new PImage[4];
  int estado = 0;
  float x = 300;
  int dir = 1;
  float destino = 300;
  float objetivo = 0;
  float profundidad = 0;
  float carril = 0;
  int espera = 0;
  int pausa = 0;
  float ruido = 0;
  float animacion = 0;
  int reaccion = 0;

  Figure() {
    for (int i = 0; i < 4; i++) {
      izq[i] = loadImage("Entidades/Figure/Figure_Left" + i + ".png");
      der[i] = loadImage("Entidades/Figure/Figure_Right" + i + ".png");
    }
  }

  // Preparar en la biblioteca
  void prepararBiblioteca() {
    x = ANCHO_JUEGO * 0.6;
    dir = -1;
    pausa = 0;
    ruido = 0;
    profundidad = 0;
    carril = 0;
    elegirDestino();
  }

  // Reiniciar
  void reiniciar() {
    estado = 0;
  }

  // Esta activo?
  boolean activo() {
    return estado != 0;
  }

  // Elegir a donde ir
  void elegirDestino() {
    for (int i = 0; i < 20; i++) {
      destino = random(90, ANCHO_JUEGO - 90);
      if (abs(destino - x) > 250) break;
    }
    carril = (random(1) < FIGURE_PROB_FRENTE) ? 1 : 0;
    estado = 1;
  }

  // Alertar (te escucho)
  void alertar(Jugador j) {
    if (estado == 0) return;
    estado = 2;
    objetivo = j.posicion.x + j.w / 2;
    ruido = 100;
  }

  // Hace ruido el jugador?
  boolean haceRuido(Jugador j) {
    if (j.esta_escondido || j.enTransicionEscalera) return false;
    boolean camina = j.moviendoIzq || j.moviendoDer;
    boolean agachado = j.h < j.altoNormal || j.agachadoManual;
    return camina && !agachado;
  }

  // Actualizar
  void actualizar(Jugador j) {
    if (estado == 0) return;

    if (haceRuido(j)) ruido += FIGURE_RUIDO_SUBE;
    else ruido -= FIGURE_RUIDO_BAJA;
    ruido = constrain(ruido, 0, 100);
    boolean oye = ruido >= FIGURE_UMBRAL_RUIDO;

    if (oye) {
      if (estado != 2) sonar(sFigureRugido);
      estado = 2;
      objetivo = j.posicion.x + j.w / 2;
    }

    if (estado == 2) {
      float tuCapa = j.capaFondo ? 0 : 1;
      if (carril != tuCapa) {
        reaccion++;
        if (reaccion >= FIGURE_REACCION) { carril = tuCapa; reaccion = 0; }
      } else {
        reaccion = 0;
      }
    } else {
      reaccion = 0;
    }

    if (estado == 1) {
      dir = (destino > x) ? 1 : -1;
      x += dir * FIGURE_VEL_PATRULLA;
      animacion += 0.1;
      if (abs(destino - x) <= FIGURE_VEL_PATRULLA) {
        estado = 4;
        pausa = 0;
        espera = int(random(60, 160));
      }
    } else if (estado == 4) {
      espera--;
      if (espera <= 0) elegirDestino();
    } else if (estado == 2) {
      float paso = FIGURE_VEL_PERSIGUE;
      if (abs(objetivo - x) <= paso) {
        x = objetivo;
        if (!oye) {
          estado = 3;
          espera = FIGURE_ESPERA;
        }
      } else {
        dir = (objetivo > x) ? 1 : -1;
        x += dir * paso;
        animacion += 0.3;
      }
    } else if (estado == 3) {
      espera--;
      if (espera <= 0) elegirDestino();
    }

    if (profundidad < carril) profundidad = min(carril, profundidad + FIGURE_VEL_CARRIL);
    if (profundidad > carril) profundidad = max(carril, profundidad - FIGURE_VEL_CARRIL);

    if (pausa > 0) pausa--;
    if (pausa == 0 && !j.esta_escondido && golpea(j)) {
      if (!figureResuelto) {
        figureResuelto = true;
        registrarEncuentro("Figure", false);
      }
      if (sFigureRugido != null && !sFigureRugido.isPlaying()) sonar(sFigureRugido);
      j.recibirDanio(DANIO_FIGURE, "Figure");
      pausa = FIGURE_PAUSA_GOLPE;
    }
  }

  // Golpea al jugador
  boolean golpea(Jugador j) {
    boolean mismaCapa = j.capaFondo ? (profundidad <= 0.3) : (profundidad >= 0.7);
    if (!mismaCapa) return false;
    return j.posicion.x < x + 38 && j.posicion.x + j.w > x - 38;
  }

  // Esta al fondo?
  boolean enElFondo() {
    return profundidad < 0.5;
  }

  // Dibujar
  void dibujar(boolean delFondo) {
    if (estado == 0 || enElFondo() != delFondo) return;
    dibujarSprite(delFondo ? 170 : 255, 255);
  }

  // Dibujar silueta
  void dibujarFantasma() {
    if (estado == 0 || !enElFondo()) return;
    dibujarSprite(255, 40);
  }

  // Dibujar sprite
  void dibujarSprite(float gris, float alfa) {
    int cuadro = (estado == 3 || estado == 4) ? 0 : int(animacion) % 4;
    PImage sp = (dir == 1) ? der[cuadro] : izq[cuadro];
    tint(gris, alfa);
    image(sp, x - FIGURE_ANCHO / 2, SUELO_Y - FIGURE_ALTO, FIGURE_ANCHO, FIGURE_ALTO);
    noTint();
  }

  // Barra de ruido
  void dibujarRuido() {
    if (estado == 0) return;
    float bx = 20, by = 40;
    textoPixel("RUIDO", bx, by, 3, color(235, 225, 200));
    noStroke();
    fill(20, 16, 12);
    rect(bx, by + 28, 204, 18);
    int col = (ruido >= FIGURE_UMBRAL_RUIDO) ? color(225, 45, 45) : ((ruido > 15) ? color(255, 190, 40) : color(90, 170, 90));
    fill(col);
    rect(bx + 2, by + 30, 200 * constrain(ruido, 0, 100) / 100.0, 14);
    fill(255);
    rect(bx + 2 + 200 * FIGURE_UMBRAL_RUIDO / 100.0, by + 26, 2, 22);
    if (estado == 2) textoPixel("TE OYE!", bx + 230, by + 4, 3, color(255, 60, 60));
  }
}

// Screech
float PROB_SCREECH = 1.0;
int SCREECH_ESPERA_MIN = 150;
int SCREECH_ESPERA_MAX = 420;
int SCREECH_TIEMPO = 300;
int DANIO_SCREECH = 35;
float SCREECH_VEL = 0.06;
float SCREECH_ZONA = 0.65;
int SCREECH_FALLOS = 1;
int SCREECH_GRACIA = 40;
float CIRCULO_X = 550;
float CIRCULO_Y = 150;
float CIRCULO_R = 46;

// Clase Screech
class Screech {
  int estado = 3;
  int timer = 0;
  float marcador = 0;
  int sentido = 1;
  float zonaX = 0;
  int tiempo = 0;
  int fallos = 0;
  int animacion = 0;
  int flashFallo = 0;
  int gracia = 0;
  boolean esperaSoltar = false;

  // Preparar en la habitacion
  void prepararHabitacion(boolean oscura) {
    if (oscura && random(1) < PROB_SCREECH) {
      estado = 0;
      timer = int(random(SCREECH_ESPERA_MIN, SCREECH_ESPERA_MAX));
    } else {
      estado = 3;
    }
  }

  // Reiniciar
  void reiniciar() {
    estado = 3;
  }

  // Hay un chequeo en curso?
  boolean enCurso() {
    return estado == 1;
  }

  // Empezar el chequeo
  void empezar() {
    sonar(sScreech);
    estado = 1;
    marcador = 0;
    sentido = 1;
    zonaX = random(0, TWO_PI);
    tiempo = SCREECH_TIEMPO;
    fallos = 0;
    gracia = SCREECH_GRACIA;
    esperaSoltar = eAbajo;
  }

  // Se puede apretar E? (no al principio, ni si ya la tenias apretada)
  boolean puedeApretar() {
    return estado == 1 && gracia <= 0 && !esperaSoltar;
  }

  // Apretar E durante el chequeo
  void apretar(Jugador j) {
    float dif = (marcador - zonaX + TWO_PI * 2) % TWO_PI;
    boolean dentro = dif <= SCREECH_ZONA;
    if (dentro) {
      registrarEncuentro("Screech", true);
      estado = 4;
      animacion = 70;
    } else {
      fallos++;
      flashFallo = 12;
      if (fallos >= SCREECH_FALLOS) atacar(j);
    }
  }

  // Atacar
  void atacar(Jugador j) {
    estado = 2;
    animacion = 50;
    registrarEncuentro("Screech", false);
    sonar(sScreechAtaque);
    j.recibirDanio(DANIO_SCREECH, "Screech");
  }

  // Actualizar
  void actualizar(Jugador j) {
    if (estado == 0) {
      if (!j.esta_escondido && !j.enTransicionEscalera && !ingresandoCodigo) timer--;
      if (timer <= 0) empezar();
    } else if (estado == 1) {
      if (gracia > 0) gracia--;
      marcador += SCREECH_VEL;
      if (marcador >= TWO_PI) marcador -= TWO_PI;
      tiempo--;
      if (tiempo <= 0) atacar(j);
    } else if (estado == 2 || estado == 4) {
      animacion--;
      if (animacion <= 0) estado = 3;
    }
    if (flashFallo > 0) flashFallo--;
  }

  // Dibujar
  void dibujar(Jugador j) {
    float cx = j.posicion.x + j.w / 2;
    float cy = j.posicion.y - 70;
    if (estado == 1) {
      dibujarCaraScreech(cx + random(-2, 2), cy + random(-2, 2), 1);
      float px = CIRCULO_X, py = CIRCULO_Y, r = CIRCULO_R;
      noStroke();
      fill(6, 3, 8, 220);
      ellipse(px, py, r * 2 + 50, r * 2 + 50);
      noFill();
      strokeWeight(12);
      stroke(60, 56, 52);
      ellipse(px, py, r * 2, r * 2);
      stroke(215, 30, 40);
      arc(px, py, r * 2, r * 2, zonaX, zonaX + SCREECH_ZONA);
      noStroke();
      fill(flashFallo > 0 ? color(255, 80, 80) : color(255, 255, 255));
      ellipse(px + r * cos(marcador), py + r * sin(marcador), 18, 18);
      fill(30);
      ellipse(px + r * cos(marcador), py + r * sin(marcador), 7, 7);
      textoPixelCentro("E", px, py - 8, 3, color(235, 225, 200));
      fill(255, 215, 0);
      rect(px - 40, py + r + 32, 80 * tiempo / SCREECH_TIEMPO, 5);
    } else if (estado == 2) {
      noStroke();
      fill(150, 0, 0, 60 + animacion * 3);
      rect(0, 0, ANCHO_JUEGO, ALTO_MUNDO);
      dibujarCaraScreech(cx + random(-6, 6), cy + random(-6, 6), 1.6);
    } else if (estado == 4) {
      textoPixelCentro("LO ESPANTASTE", cx, j.posicion.y - 40, 3, color(255, 215, 0, constrain(animacion * 6, 0, 255)));
    }
  }
}

// Cara de Screech
void dibujarCaraScreech(float cx, float cy, float k) {
  float w = 120 * k;
  float h = w * imgScreech.height / imgScreech.width;
  image(imgScreech, cx - w / 2, cy - h / 2, w, h);
}
