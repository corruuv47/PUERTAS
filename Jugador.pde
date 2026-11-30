// Clase Jugador
class Jugador {
  PVector posicion;
  PVector velocidad;
  float w, h;
  float altoNormal, altoAgachado;
  boolean agachadoManual;
  boolean esta_escondido;
  int framesEscondido = 0;
  int framesAfuera = 0;
  boolean capaFondo = false;
  boolean enSegundoPiso;

  boolean enTransicionEscalera = false;
  float targetY = 0;

  boolean moviendoIzq = false;
  boolean moviendoDer = false;

  float vida = 100;
  float danioTotal = 0;
  String causaMuerte = "";
  int destelloDanio = 0;

  int direccion = 1;
  float animacion = 0;

  Jugador(float x, float y, float w, float h) {
    posicion = new PVector(x, y);
    velocidad = new PVector(0, 0);
    this.w = w;
    this.h = h;
    altoNormal = h;
    altoAgachado = 50;
    agachadoManual = false;
    esta_escondido = false;
    enSegundoPiso = false;
  }

  // Recibir dano
  void recibirDanio(float cantidad, String causa) {
    vida -= cantidad;
    danioTotal += cantidad;
    if (vida < 0) vida = 0;
    destelloDanio = 25;
    if (vida <= 0) causaMuerte = causa;
  }

  // Esta muerto?
  boolean estaMuerto() {
    return vida <= 0;
  }

  // Empezar a subir/bajar escalera
  void iniciarTransicionEscalera(boolean subir, float destinoY) {
    enTransicionEscalera = true;
    targetY = destinoY;
    enSegundoPiso = subir;
    moviendoIzq = false;
    moviendoDer = false;
  }

  // Actualizar
  void actualizar(float sueloY, Obstaculo[] obsList, Pared[] paredes) {

    if (esta_escondido) {
      framesEscondido++;
      framesAfuera = 0;
      if (framesEscondido >= HIDE_MAX_FRAMES) {
        esta_escondido = false;
        framesEscondido = 0;
        registrarEncuentro("Hide", false);
        recibirDanio(DANIO_HIDE, "Hide");
      }
    } else {
      framesAfuera++;
      if (framesAfuera >= HIDE_REINICIO) framesEscondido = 0;
    }

    if (esta_escondido) {
      velocidad.set(0, 0);
      moviendoIzq = false;
      moviendoDer = false;
      return;
    }

    if (enTransicionEscalera) {
      posicion.y = lerp(posicion.y, targetY, 0.2);
      velocidad.set(0, 0);
      if (abs(posicion.y - targetY) < 1) {
        posicion.y = targetY;
        enTransicionEscalera = false;
      }
      return;
    }

    velocidad.y += 0.6;

    boolean bajoObstaculo = false;
    float ySiMeParo = posicion.y - (altoNormal - h);

    for (int i = 0; i < obsList.length; i++) {
      Obstaculo o = obsList[i];
      if (posicion.x + w > o.x && posicion.x < o.x + o.w) {
        if (ySiMeParo + altoNormal > o.y && ySiMeParo < o.y + o.h) {
          bajoObstaculo = true;
        }
      }
    }

    boolean bajoPared = false;
    for (int i = 0; i < paredes.length; i++) {
      Pared p = paredes[i];
      if (p.activa && posicion.x + w > p.x && posicion.x < p.x + p.w) {
        if (ySiMeParo + altoNormal > p.y && ySiMeParo < p.y + p.h) {
          bajoPared = true;
        }
      }
    }

    boolean debeEstarAgachado = agachadoManual || bajoObstaculo || bajoPared;

    if (debeEstarAgachado && h == altoNormal) {
      h = altoAgachado;
      posicion.y += (altoNormal - altoAgachado);
    } else if (!debeEstarAgachado && h == altoAgachado) {
      h = altoNormal;
      posicion.y -= (altoNormal - altoAgachado);
    }

    float velocidadActual = (debeEstarAgachado) ? 2.5 : 6 * (staminaFrames > 0 ? STAMINA_MULT : 1);

    if (moviendoIzq) {
      velocidad.x = -velocidadActual;
      direccion = -1;
    } else if (moviendoDer) {
      velocidad.x = velocidadActual;
      direccion = 1;
    } else {
      velocidad.x = 0;
    }

    posicion.x += velocidad.x;

    if (posicion.x < 0) posicion.x = 0;
    if (posicion.x + w > ANCHO_JUEGO) posicion.x = ANCHO_JUEGO - w;

    if (!debeEstarAgachado) {
      for (int i = 0; i < obsList.length; i++) {
        Obstaculo o = obsList[i];
        if (posicion.x + w > o.x && posicion.x < o.x + o.w &&
            posicion.y + h > o.y && posicion.y < o.y + o.h) {
          if (velocidad.x > 0) {
            posicion.x = o.x - w;
          } else if (velocidad.x < 0) {
            posicion.x = o.x + o.w;
          }
        }
      }
    }

    for (int i = 0; i < paredes.length; i++) {
      Pared p = paredes[i];
      if (!p.activa) continue;
      if (posicion.x + w > p.x && posicion.x < p.x + p.w &&
          posicion.y + h > p.y && posicion.y < p.y + p.h) {
        if (velocidad.x > 0) {
          posicion.x = p.x - w;
        } else if (velocidad.x < 0) {
          posicion.x = p.x + p.w;
        }
      }
    }

    posicion.y += velocidad.y;

    if (posicion.y + h > sueloY) {
      posicion.y = sueloY - h;
      velocidad.y = 0;
    }
  }

  // Agacharse
  void setAgachado(boolean estado) {
    agachadoManual = estado;
  }

  // Dibujar
  void dibujar() {

    if (capaFondo) tint(150);
    dibujarCuerpo();
    if (capaFondo) noTint();
  }

  // Dibujar silueta
  void dibujarFantasma() {
    tint(255, 80);
    dibujarCuerpo();
    noTint();
  }

  // Dibujar el cuerpo
  void dibujarCuerpo() {
    boolean derecha = (direccion == 1);
    boolean agachado = h < altoNormal;
    boolean caminando = !agachado && !enTransicionEscalera && (moviendoIzq || moviendoDer);
    PImage sp;
    int cuadro = 0;

    if (agachado) {
      if (tieneLlave) sp = derecha ? spAgachadoLlave : spAgachadoLlaveIzq;
      else sp = derecha ? spAgachado : spAgachadoIzq;
    } else if (caminando) {
      animacion += 0.3;
      cuadro = int(animacion) % 5;
      sp = derecha ? spDer[cuadro] : spIzq[cuadro];
    } else {
      animacion = 0;
      if (tieneLlave) sp = derecha ? spQuietoLlave : spQuietoLlaveIzq;
      else sp = derecha ? spQuieto : spQuietoIzq;
    }

    float cx = posicion.x + w / 2;
    image(sp, cx - SPRITE_W / 2, posicion.y + h - SPRITE_H, SPRITE_W, SPRITE_H);

    if (tieneLlave && caminando) {
      float lado = derecha ? 1 : -1;
      float[] manoX = derecha ? manoDerX : manoIzqX;
      float hx = cx + manoX[cuadro];
      float hy = posicion.y + h - SPRITE_H + 52 + 20;

      noStroke();
      fill(255, 185, 0);
      rect(lado > 0 ? hx : hx - 10, hy - 1.5, 10, 3);
      rect(lado > 0 ? hx + 6 : hx - 8, hy, 2.5, 4.5);
      rect(lado > 0 ? hx + 9 : hx - 11, hy, 2, 3);
      fill(234, 168, 122);
      ellipse(hx, hy, 5, 5);
    }
  }
}

float[] manoDerX = { -16.7, 10.8, -3.6, -6.1, 1.5 };
float[] manoIzqX = { 3.1, 5.7, 4.2, -11.3, 16.1 };
final float SPRITE_W = 84;
final float SPRITE_H = 104;
PImage spQuieto, spQuietoIzq, spQuietoLlave, spQuietoLlaveIzq;
PImage spAgachado, spAgachadoIzq, spAgachadoLlave, spAgachadoLlaveIzq;
PImage[] spDer = new PImage[5];
PImage[] spIzq = new PImage[5];

// Cargar sprites
void cargarSpritesJugador() {
  spQuieto = loadImage("Personajes/Jake/Jake_RightIdle.png");
  spQuietoIzq = loadImage("Personajes/Jake/Jake_LeftIdle.png");
  spQuietoLlave = loadImage("Personajes/Jake/Jake_RightIdleKey.png");
  spQuietoLlaveIzq = loadImage("Personajes/Jake/Jake_LeftIdleKey.png");
  spAgachado = loadImage("Personajes/Jake/Jake_RightCrouched.png");
  spAgachadoIzq = loadImage("Personajes/Jake/Jake_LeftCrouched.png");
  spAgachadoLlave = loadImage("Personajes/Jake/Jake_RightCrouchedKey.png");
  spAgachadoLlaveIzq = loadImage("Personajes/Jake/Jake_CrouchedKey.png");
  for (int i = 0; i < 5; i++) {
    spDer[i] = loadImage("Personajes/Jake/Jake_RightWalk" + i + ".png");
    spIzq[i] = loadImage("Personajes/Jake/Jake_LeftWalk" + i + ".png");
  }
}

// Dibujar llave
void dibujarLlave(float x, float y, float lado) {
  noStroke();
  fill(255, 185, 0);
  ellipse(x, y, 10, 10);
  fill(30);
  ellipse(x, y, 3, 3);
  fill(255, 185, 0);
  rect(lado > 0 ? x : x - 14, y - 3, 14, 6, 1);
  rect(lado > 0 ? x + 10 : x - 13, y - 3, 3, 8, 1);
}

// Tecla E (interactuar)
void interactuarHabitacion() {

  // volver al frente (biblioteca)
  if (jugador.capaFondo) {
    jugador.capaFondo = false;
    return;
  }

  // armarios
  for (int i = 0; i < hab.armarios.length; i++) {
    if (hab.armarios[i].colisiona(jugador)) {
      jugador.esta_escondido = !jugador.esta_escondido;
      sonar(sArmario);
      return;
    }
  }

  // estantes (agarrar libros)
  for (int i = 0; i < hab.estantes.length; i++) {
    Estante e = hab.estantes[i];
    if (!e.revisado && e.cerca(jugador)) {
      e.revisado = true;
      if (e.colorLibro >= 0) {
        librosJuntados++;
        colorEncontrado[e.colorLibro] = true;

      }
      return;
    }
  }
  // escritorio (papel)
  if (hab.escritorio != null && !hab.escritorio.papelTomado && hab.escritorio.cerca(jugador)) {
    hab.escritorio.papelTomado = true;
    tienePapel = true;
    viendoNotas = true;
    return;
  }

  // escaleras
  Escalera esc = hab.escaleraCerca(jugador);
  if (esc != null) {
    if (!jugador.enSegundoPiso) {
      jugador.iniciarTransicionEscalera(true, hab.plataforma.y - jugador.h);
    } else {
      jugador.iniciarTransicionEscalera(false, suelo.y - jugador.h);
    }
    return;
  }

  // tienda
  for (int i = 0; i < hab.vitrinas.length; i++) {
    Vitrina v = hab.vitrinas[i];
    if (v.cerca(jugador)) {
      comprar(v);
      return;
    }
  }

  // cofres
  for (int i = 0; i < hab.cofres.length; i++) {
    Cofre c = hab.cofres[i];
    if (c.colisiona(jugador) && usarCofre(c)) return;
  }

  // cajones
  for (int i = 0; i < hab.cajones.length; i++) {
    CajonTres c = hab.cajones[i];
    if (c.colisiona(jugador) && usarCajon(c)) return;
  }

  // cuadros
  for (int i = 0; i < hab.cuadros.length; i++) {
    Cuadro c = hab.cuadros[i];
    if (c.cerca(jugador)) {
      cuadroMirado = c;
      textoCuadro = "Esta pintura es nombrada \"" + c.nombre() + "\"";
      cuadroHasta = millis() + 4000;
      return;
    }
  }

  // interruptor
  if (hab.interruptor != null && !hab.interruptor.activado && hab.interruptor.colisiona(jugador)) {
    hab.interruptor.activado = true;
    hab.reja.activa = false;
    return;
  }

  // puertas falsas
  for (int i = 0; i < hab.falsas.length; i++) {
    PuertaFalsa f = hab.falsas[i];
    if (!f.usada && f.colisiona(jugador)) {
      if (rush.activo()) return;
      if (f.conCandado && !tieneLlave) return;
      f.usada = true;
      if (!dupeResuelto) {
        dupeResuelto = true;
        registrarEncuentro("Dupe", false);
      }
      sonar(sDupe);
      jugador.recibirDanio(DANIO_DUPE, "Dupe");
      return;
    }
  }

  // puerta
  usarPuerta();
}

// Usar cofre
boolean usarCofre(Cofre c) {
  if (!c.abierto) {
    if (!tieneGanzua()) {
      avisar("Necesitas una ganzua elegida");
      return true;
    }
    gastarGanzua();
    c.abierto = true;
    c.caja.abiertos = 3;
    sonar(sCajon);
    for (int i = 0; i < 3; i++) {
      if (c.caja.contenido[i] == 4 && !c.caja.tomado[i]) {
        c.caja.tomado[i] = true;
        golpeTimothy();
      }
    }
    return true;
  }
  return usarCajon(c.caja);
}

// Usar cajon
boolean usarCajon(CajonTres c) {
  if (c.abiertos < 3) {
    int n = c.abiertos;
    c.abrirSiguiente();
    sonar(sCajon);
    if (c.contenido[n] == 4) {
      c.tomado[n] = true;
      golpeTimothy();
    }
    return true;
  }
  if (c.hayLlave()) {
    c.tomarLlave();
    tieneLlave = true;
    return true;
  }
  int it = c.indiceItem();
  if (it >= 0) {
    String nom = itemDeCodigo(c.contenido[it]);
    String motivo = motivoNoGuardar(nom);
    if (motivo != null) {
      avisar(motivo);
      return true;
    }
    guardarItem(nom);
    registrarHallazgo(nom, 1, c.deCofre ? "COFRE" : "CAJON");
    c.tomado[it] = true;
    return true;
  }
  if (c.hayCurita()) {
    int n = c.tomarCuritas();
    registrarHallazgo("CURITA", n, c.deCofre ? "COFRE" : "CAJON");
    jugador.vida = min(100, jugador.vida + 10 * n);
    return true;
  }
  if (c.hayOro()) {
    int monto = c.tomarOro();
    oroJugador += monto;
    oroTotalPartida += monto;
    registrarHallazgo("ORO", monto, c.deCofre ? "COFRE" : "CAJON");
    return true;
  }
  return false;
}

// Usar puerta
void usarPuerta() {
  if (!puerta.colisiona(jugador)) return;
  if (rush.activo()) return;
  if (contadorHabitaciones > 0 && hab.esBiblioteca) {

    ingresandoCodigo = true;
    codigoTipeado = "";
    jugador.moviendoIzq = false;
    jugador.moviendoDer = false;
    return;
  }
  if (habitacionTieneCandado && (tieneLlave || tieneGanzua())) {
    habitacionTieneCandado = false;
    if (tieneLlave) tieneLlave = false;
    else gastarGanzua();
  } else if (!habitacionTieneCandado) {
    if (contadorHabitaciones + 1 >= PUERTA_FINAL) {
      ganar();
    } else {
      cambiarHabitacion();
    }
  }
}

// Teclado del codigo (biblioteca)
void teclasCodigo(boolean esc) {
  if (esc) {
    ingresandoCodigo = false;
    return;
  }
  if (key == 'r' || key == 'R') {
    viendoNotas = !viendoNotas;
    return;
  }
  if (key >= '0' && key <= '9' && codigoTipeado.length() < LIBROS_NECESARIOS) {
    codigoTipeado += key;
  } else if ((key == BACKSPACE || key == DELETE) && codigoTipeado.length() > 0) {
    codigoTipeado = codigoTipeado.substring(0, codigoTipeado.length() - 1);
  } else if (key == ENTER || key == RETURN) {
    if (codigoTipeado.equals(hab.codigoCorrecto())) {
      ingresandoCodigo = false;
      cambiarHabitacion();
    } else {
      mensajeCodigo = "CODIGO INCORRECTO";
      mensajeCodigoHasta = millis() + 2000;
      codigoTipeado = "";
    }
  }
}
