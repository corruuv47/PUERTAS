// Suelo
class Suelo {
  float x, y, w, h;
  Suelo(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
  void dibujar() {
    fill(80);
    noStroke();
    rect(x, y, w, h);
  }
}

// Plataforma alta
class PlataformaAlta {
  float x, y, w, h;
  PlataformaAlta(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
  void dibujar() {
    fill(100);
    noStroke();
    rect(x, y, w, h);
  }
}

// Escalera
class Escalera {
  float x, y, w, h;
  Escalera(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
  void dibujar() {
    fill(95, 55, 30);
    noStroke();
    rect(x, y, 10, h, 2);
    rect(x + w - 10, y, 10, h, 2);

    stroke(130, 80, 45);
    strokeWeight(5);
    for (float i = y + 15; i < y + h - 10; i += 22) {
      line(x + 6, i, x + w - 6, i);
      stroke(70, 40, 20);
      line(x + 6, i + 2, x + w - 6, i + 2);
      stroke(130, 80, 45);
    }
    noStroke();
  }

  boolean colisiona(Jugador j) {

    return j.posicion.x + j.w > x &&
           j.posicion.x < x + w &&
           j.posicion.y + j.h >= y &&
           j.posicion.y <= y + h;
  }
}

// Armario (Hide)
class Armario {
  float x, y, w, h;
  Armario(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
  void dibujar() {
    image(imgArmario, x, y - 4, w, h + 4);
  }

  boolean colisiona(Jugador j) {
    return j.posicion.x < x + w + 15 &&
           j.posicion.x + j.w > x - 15 &&
           j.posicion.y + j.h >= y + h - 15 &&
           j.posicion.y + j.h <= y + h + 10;
  }
}

// Obstaculo
class Obstaculo {
  float x, y, w, h;
  Obstaculo(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
}

// Carrito
class CarritoObstaculo extends Obstaculo {
  CarritoObstaculo(float x, float y, float w, float h) {
    super(x, y, w, h);
  }

  void dibujar() {
    image(imgCarrito, x, y, w, h);
  }
}

// Ascensor
class Ascensor {
  float x, y, w, h;
  Ascensor(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
  void dibujar() {
    image(imgElevador, x, y, w, h);
  }
}

// Recepcion
class Recepcion {
  float x, y, w, h;
  Recepcion(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  void dibujar() {

    noStroke();
    fill(48, 46, 44);
    rect(x - 8, y - 150, w + 16, h + 150);
    fill(72, 68, 64);
    rect(x - 8, y - 150, w + 16, 5);

    float tx = x + 20;
    float ty = y - 124;
    fill(0, 70);
    rect(tx + 3, ty + 3, 80, 52, 3);
    fill(92, 62, 36);
    stroke(60, 38, 20);
    strokeWeight(2);
    rect(tx, ty, 80, 52, 3);
    noStroke();
    fill(205);
    for (int i = 0; i < 4; i++) {
      ellipse(tx + 14 + i * 18, ty + 10, 5, 5);
    }
    if (!llaveAgarrada) {
      fill(255, 185, 0);
      ellipse(tx + 14, ty + 22, 10, 10);
      fill(92, 62, 36);
      ellipse(tx + 14, ty + 22, 4, 4);
      fill(255, 185, 0);
      rect(tx + 12.5, ty + 26, 3, 18);
      rect(tx + 15.5, ty + 36, 4, 2);
      rect(tx + 15.5, ty + 41, 3, 2);
    }

    fill(139, 90, 43);
    rect(x, y + 10, w, h - 10);
    fill(118, 74, 34);
    for (int i = 0; i < 3; i++) {
      rect(x + 10 + i * 43, y + 20, 36, h - 32, 2);
    }
    fill(178, 124, 70);
    rect(x - 6, y, w + 12, 10, 2);

    fill(60);
    rect(x + 105, y - 3, 22, 3);
    rect(x + 112, y - 12, 8, 10);
    fill(40);
    rect(x + 98, y - 34, 36, 23, 2);
    fill(70, 105, 125);
    rect(x + 101, y - 31, 30, 17);

    fill(215, 175, 55);
    ellipse(x + 36, y - 8, 22, 14);
    rect(x + 25, y - 4, 22, 4, 1);
    ellipse(x + 36, y - 16, 4, 4);
  }

  boolean colisionaLlave(Jugador j) {
    return j.posicion.x < x + 120 &&
           j.posicion.x + j.w > x - 10 &&
           j.posicion.y < y + h &&
           j.posicion.y + j.h > y - 140;
  }
}

// Puerta
class Puerta {
  float x, y, w, h;
  Puerta(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  boolean doble = false;

  void dibujar(int numHabitacion, boolean conCandado) {
    if (doble) {
      dibujarDoble(numHabitacion, conCandado);
      return;
    }
    float k = w / 75.0;
    pushMatrix();
    translate(x, y);
    scale(k);
    fill(110, 55, 15);
    noStroke();
    rect(0, 0, 75, 132);

    noFill();
    stroke(80, 35, 5);
    strokeWeight(3);
    rect(8, 8, 59, 116);
    noStroke();

    fill(255, 215, 0);
    ellipse(18, 66, 10, 10);

    if (conCandado) {
      fill(218, 165, 32);
      rect(12, 76, 12, 12, 2);
      noFill();
      stroke(218, 165, 32);
      strokeWeight(2);
      arc(18, 76, 8, 10, PI, TWO_PI);
      noStroke();
    }

    fill(80, 35, 5, 150);
    rect(75 / 2.0 - 25, 25, 50, 26, 4);
    noFill();
    stroke(255, 215, 0, 100);
    strokeWeight(1);
    rect(75 / 2.0 - 25, 25, 50, 26, 4);
    noStroke();

    String numeroFormateado = nf(numHabitacion, 3);
    fill(255, 225, 150);
    textSize(16);
    textAlign(CENTER, CENTER);
    text(numeroFormateado, 75 / 2.0, 38);
    textAlign(LEFT, BASELINE);
    popMatrix();
  }

  void dibujarDoble(int numHabitacion, boolean conCandado) {
    float sx = w / 218.0;
    float sy = h / 281.0;
    int marco = color(185, 122, 87);
    int panel = color(97, 64, 46);
    int manija = color(77, 50, 36);
    pushMatrix();
    translate(x, y);
    scale(sx, sy);
    noStroke();
    fill(marco);
    rect(0, 0, 218, 281);
    fill(panel);
    rect(12, 12, 87, 259);
    rect(119 - 13, 12, 87 + 1, 259);
    noFill();
    stroke(marco);
    strokeWeight(5);
    rect(15, 15, 81, 253);
    rect(106, 15, 82, 253);
    noStroke();
    fill(marco);
    rect(98, 12, 8, 259);
    fill(manija);
    rect(91, 131, 5, 43);
    rect(109, 131, 5, 43);
    fill(panel);
    rect(61, 32, 89, 45);
    noFill();
    stroke(marco);
    strokeWeight(4);
    rect(63, 34, 85, 41);
    noStroke();
    if (conCandado) {
      fill(218, 165, 32);
      rect(116, 182, 26, 26, 3);
      noFill();
      stroke(218, 165, 32);
      strokeWeight(4);
      arc(129, 182, 16, 20, PI, TWO_PI);
      noStroke();
    }
    popMatrix();
    fill(255, 255, 0);
    textSize(28 * sx);
    textAlign(CENTER, CENTER);
    text(nf(numHabitacion, 3), x + 105.5 * sx, y + 55 * sy);
    textAlign(LEFT, BASELINE);
  }

  String obtenerMensaje(boolean conCandado, boolean tieneLlave) {
    if (conCandado) {
      if (tieneLlave) return "Tocar E para abrir candado";
      else return "Esta puerta esta cerrada";
    } else {
      return "Tocar E para abrir";
    }
  }

  boolean colisiona(Jugador j) {
    return j.posicion.x < x + w &&
           j.posicion.x + j.w > x &&
           j.posicion.y < y + h &&
           j.posicion.y + j.h > y;
  }
}

// Pared
class Pared {
  float x, y, w, h;
  boolean activa = true;

  Pared(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  void dibujar() {
    if (!activa) return;
    fill(100);
    noStroke();
    rect(x, y, w, h);
  }
}

// Reja
class Reja extends Pared {
  Reja(float x, float y, float w, float h) {
    super(x, y, w, h);
  }

  void dibujar() {
    if (!activa) return;
    fill(136, 0, 21);
    noStroke();
    rect(x, y, w, h);
  }
}

// Interruptor
class Interruptor {
  float x, y, w, h;
  float piso;
  boolean activado = false;

  Interruptor(float xCentro, float piso) {
    this.w = 30;
    this.h = 56;
    this.x = xCentro - w / 2;
    this.piso = piso;
    this.y = piso - 125;
  }

  void dibujar() {

    PImage img = activado ? imgInterruptorOn : imgInterruptorOff;
    if (img != null) {
      image(img, x, y, w, h);
      return;
    }

    fill(60);
    stroke(35);
    strokeWeight(2);
    rect(x, y, w, h, 3);
    noStroke();

    fill(150);
    rect(x + 5, y + 5, 7, h - 10, 2);
    fill(20);
    if (!activado) rect(x + 5, y + 5, 7, 12, 2);
    else rect(x + 5, y + h - 17, 7, 12, 2);

    if (!activado) fill(225, 40, 40); else fill(100, 12, 20);
    rect(x + 16, y + 8, 10, 16, 2);
    if (activado) fill(45, 205, 95); else fill(18, 85, 40);
    rect(x + 16, y + 32, 10, 16, 2);
  }

  boolean colisiona(Jugador j) {
    return abs(j.posicion.y + j.h - piso) < 6 &&
           j.posicion.x < x + w + 20 &&
           j.posicion.x + j.w > x - 20;
  }
}

// Cajon
class CajonTres {
  float x, y, w, h;
  int[] contenido = new int[3];
  int[] monto = new int[3];
  boolean[] tomado = new boolean[3];
  int abiertos = 0;
  boolean deCofre = false;

  CajonTres(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  void dibujar() {
    float cuerpo = h - 6;

    fill(80, 40, 10);
    noStroke();
    rect(x + 6, y + h - 6, 5, 6);
    rect(x + w - 11, y + h - 6, 5, 6);

    fill(120, 66, 18);
    rect(x, y, w, cuerpo, 4);

    stroke(80, 40, 10);
    strokeWeight(2);
    line(x, y + cuerpo/3, x + w, y + cuerpo/3);
    line(x, y + (cuerpo/3)*2, x + w, y + (cuerpo/3)*2);
    noStroke();

    float alturaCajon = cuerpo/3 - 3;

    for (int i = 0; i < 3; i++) {
      if (abiertos > i) {
        fill(50, 25, 5);
        rect(x + 4, y + i * (cuerpo/3) + 2, w - 8, alturaCajon, 2);

        float centroY = y + i * (cuerpo/3) + alturaCajon/2;

        if (contenido[i] == 1 && !tomado[i]) {
          fill(255, 215, 0);
          float d = 10 + monto[i] / 12.0;
          ellipse(x + w/2, centroY, d, d);
          fill(218, 165, 32);
          ellipse(x + w/2, centroY, d / 2, d / 2);
        } else if (contenido[i] == 3 && !tomado[i]) {

          fill(240, 205, 160);
          rect(x + w/2 - 11, centroY - 4, 22, 8, 2);
          fill(215, 170, 120);
          rect(x + w/2 - 4, centroY - 4, 8, 8);
        } else if (contenido[i] == 2 && !tomado[i]) {
          fill(255, 185, 0);
          noStroke();
          ellipse(x + w/2 - 6, centroY, 10, 10);
          rect(x + w/2 - 6, centroY - 3, 14, 6, 1);
          rect(x + w/2 + 4, centroY - 3, 3, 8, 1);
        } else if (contenido[i] >= 5 && !tomado[i]) {
          String nom = itemDeCodigo(contenido[i]);
          PImage im = imagenItem(nom);
          if (im != null) {
            image(im, x + w/2 - 11, centroY - 11, 22, 22);
          } else {
            fill(60, 200, 90);
            rect(x + w/2 - 7, centroY - 5, 14, 10, 1);
            fill(220);
            rect(x + w/2 + 7, centroY - 2, 2, 4);
          }
        }
      }
    }

    fill(210);
    ellipse(x + w/2, y + cuerpo/6, 5, 5);
    ellipse(x + w/2, y + cuerpo/2, 5, 5);
    ellipse(x + w/2, y + (cuerpo/6)*5, 5, 5);
  }

  void abrirSiguiente() {
    if (abiertos < 3) abiertos++;
  }

  boolean hayLlave() {
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] == 2 && !tomado[i]) return true;
    }
    return false;
  }

  boolean hayOro() {
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] == 1 && !tomado[i]) return true;
    }
    return false;
  }

  int indiceItem() {
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] >= 5 && !tomado[i] && puedeGuardar(itemDeCodigo(contenido[i]))) return i;
    }
    return -1;
  }

  int indiceBloqueado() {
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] >= 5 && !tomado[i]) return i;
    }
    return -1;
  }

  void sortearCofre() {
    for (int i = 0; i < 3; i++) {
      contenido[i] = sortearContenidoCofre(i);
      if (contenido[i] == 1) monto[i] = sortearMontoCofre();
    }
  }

  void sortear() {
    for (int i = 0; i < 3; i++) {
      contenido[i] = sortearContenidoCajon();
      if (contenido[i] == 1) monto[i] = sortearMonto();
    }
  }

  boolean hayCurita() {
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] == 3 && !tomado[i]) return true;
    }
    return false;
  }

  int tomarCuritas() {
    int total = 0;
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] == 3 && !tomado[i]) {
        tomado[i] = true;
        total++;
      }
    }
    return total;
  }

  void tomarLlave() {
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] == 2 && !tomado[i]) tomado[i] = true;
    }
  }

  int tomarOro() {
    int total = 0;
    for (int i = 0; i < abiertos; i++) {
      if (contenido[i] == 1 && !tomado[i]) {
        tomado[i] = true;
        total += monto[i];
      }
    }
    return total;
  }

  String obtenerMensaje() {
    if (abiertos < 3) return "Tocar E para abrir cajón";
    if (hayLlave()) return "Tocar E para agarrar llave";
    int it = indiceItem();
    if (it >= 0) return "Tocar E para agarrar " + itemDeCodigo(contenido[it]).toLowerCase();
    if (hayCurita()) return "Tocar E para agarrar curita";
    if (hayOro()) return "Tocar E para agarrar oro";
    int bl = indiceBloqueado();
    if (bl >= 0) {
      String nom = itemDeCodigo(contenido[bl]);
      return "No podes llevar " + nom.toLowerCase() + " (" + motivoNoGuardar(nom).toLowerCase() + ")";
    }
    return null;
  }

  boolean colisiona(Jugador j) {
    return j.posicion.x < x + w + 20 &&
           j.posicion.x + j.w > x &&
           j.posicion.y < y + h &&
           j.posicion.y + j.h > y;
  }
}

// Dibujar un objeto de cajon o cofre
void dibujarObjetoCajon(int cod, int monto, float cx, float cy, float t) {
  noStroke();
  if (cod == 1) {
    float d = (10 + monto / 12.0) * t;
    fill(255, 215, 0);
    ellipse(cx, cy, d, d);
    fill(218, 165, 32);
    ellipse(cx, cy, d / 2, d / 2);
  } else if (cod == 3) {
    fill(240, 205, 160);
    rect(cx - 11 * t, cy - 4 * t, 22 * t, 8 * t, 2);
    fill(215, 170, 120);
    rect(cx - 4 * t, cy - 4 * t, 8 * t, 8 * t);
  } else if (cod >= 5) {
    PImage im = imagenItem(itemDeCodigo(cod));
    if (im != null) {
      image(im, cx - 11 * t, cy - 11 * t, 22 * t, 22 * t);
    } else {
      fill(60, 200, 90);
      rect(cx - 7 * t, cy - 5 * t, 14 * t, 10 * t, 1);
      fill(220);
      rect(cx + 7 * t, cy - 2 * t, 2 * t, 4 * t);
    }
  }
}

// Cofre (necesita ganzua)
class Cofre {
  float x, y, w, h;
  boolean abierto = false;
  CajonTres caja;

  Cofre(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
    caja = new CajonTres(x, y, w, h);
    caja.deCofre = true;
    caja.sortearCofre();
  }

  boolean colisiona(Jugador j) {
    return caja.colisiona(j);
  }

  String obtenerMensaje() {
    if (!abierto) {
      if (tieneGanzua()) return "Tocar E para abrir el cofre (gasta una ganzua)";
      return "Cofre cerrado: elegi una ganzua";
    }
    return caja.obtenerMensaje();
  }

  void dibujar() {
    if (!abierto) {
      image(imgCofreCerrado, x, y + h - 80, 100, 80);
      return;
    }
    image(imgCofreAbierto, x, y + h - 91, 98, 91);
    for (int i = 0; i < 3; i++) {
      if (caja.tomado[i] || caja.contenido[i] == 0) continue;
      dibujarObjetoCajon(caja.contenido[i], caja.monto[i], x + w * (i + 0.5) / 3.0, y - 24, 1.1);
    }
  }
}

// Vitrina (tienda)
class Vitrina {
  float x, y, w, h;
  String item;
  int precio;
  boolean vendido = false;

  Vitrina(float x, float y, float w, float h, String item, int precio) {
    this.x = x; this.y = y; this.w = w; this.h = h;
    this.item = item;
    this.precio = precio;
  }

  boolean cerca(Jugador j) {
    return j.posicion.x < x + w + 10 && j.posicion.x + j.w > x - 10;
  }

  void dibujar() {
    noStroke();
    fill(70, 40, 16);
    rect(x, y, w, h);
    fill(120, 76, 30);
    rect(x - 6, y - 8, w + 12, 12, 3);
    fill(40, 22, 8);
    rect(x + 8, y + 18, w - 16, h - 26);
    fill(150, 108, 34);
    rect(x + 8, y + 18, w - 16, 3);

    float cx = x + w / 2;
    float sy = y - 150;
    fill(40, 24, 10);
    rect(cx - 70, sy, 140, 56, 4);
    fill(238, 225, 190);
    rect(cx - 66, sy + 4, 132, 48, 3);

    if (vendido) {
      textoPixelCentro("AGOTADO", cx, sy + 20, 2, color(176, 40, 40));
      return;
    }

    textoPixelCentro(item, cx, sy + 8, 2, color(50, 30, 10));
    textoPixelCentro("" + precio, cx - 8, sy + 28, 3, color(150, 100, 0));
    fill(255, 215, 0);
    ellipse(cx + anchoPixel("" + precio, 3) / 2 + 6, sy + 36, 14, 14);
    fill(218, 165, 32);
    ellipse(cx + anchoPixel("" + precio, 3) / 2 + 6, sy + 36, 7, 7);

    PImage im = imagenItem(item);
    float bob = 3 * sin(frameCount * 0.06 + x);
    if (im != null) image(im, cx - 38, y - 80 + bob, 76, 76);
    if (esApilable(item)) {
      int s = slotDe(item);
      if (s >= 0) textoPixelCentro("x" + cantidadSlot[s] + "/" + MAX_APILABLE, cx, y + 28, 2, color(255, 215, 0));
    }
  }
}

// Estante (biblioteca)
class Estante {
  float x, y, w, h;
  int colorLibro = -1;
  boolean revisado = false;
  String mensaje = "";
  int mensajeHasta = 0;

  Estante(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  int variante = 0;

  void dibujar() {
    noStroke();
    PImage sp = imgEstanteria[variante % 2];
    if (sp != null && sp.width > 0) {
      image(sp, x, y, w, h);
    } else {
      fill(70, 38, 14);
      rect(x, y, w, h);
    }

    if (colorLibro >= 0) {
      int fila = colorLibro % 4;
      float filaH = h * 0.2;
      float fy = y + h * (0.08 + 0.23 * fila);
      float bx = x + w * (0.22 + 0.17 * (colorLibro % 3));
      if (revisado) {
        fill(18, 10, 4);
        rect(bx, fy + 2, 7, filaH - 2);
      } else {
        fill(lerpColor(colorDeLibro(colorLibro), color(60, 38, 22), 0.5));
        rect(bx, fy + 2, 7, filaH - 2);
      }
    }
  }

  boolean cerca(Jugador j) {
    return j.posicion.x < x + w + 10 && j.posicion.x + j.w > x - 10 &&
           j.posicion.y + j.h >= y + h - 15 && j.posicion.y + j.h <= y + h + 10;
  }
}

// Escritorio (biblioteca)
class Escritorio {
  float x, y, w, h;
  boolean papelTomado = false;

  Escritorio(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  void dibujar() {
    noStroke();
    fill(40, 22, 8);
    rect(x + 8, y + 14, 10, h - 14);
    rect(x + w - 18, y + 14, 10, h - 14);
    fill(95, 55, 22);
    rect(x, y, w, 14);
    fill(120, 72, 30);
    rect(x, y, w, 4);
    fill(75, 42, 16);
    rect(x + 22, y + 14, w - 44, 26);
    fill(210, 180, 90);
    rect(x + w / 2 - 6, y + 24, 12, 4);

    fill(30, 60, 40);
    rect(x + w - 34, y - 16, 4, 16);
    triangle(x + w - 46, y - 16, x + w - 14, y - 16, x + w - 30, y - 32);
    fill(255, 220, 140, 40);
    ellipse(x + w - 30, y - 8, 60, 40);

    fill(120, 35, 30);
    rect(x + 12, y - 8, 34, 8);
    fill(35, 70, 100);
    rect(x + 16, y - 15, 28, 7);

    if (!papelTomado) {
      fill(255, 245, 215);
      rect(x + w / 2 - 22, y - 8, 44, 8);
      fill(150, 140, 120);
      rect(x + w / 2 - 16, y - 6, 32, 1);
      rect(x + w / 2 - 16, y - 3, 24, 1);

      float b = sin(frameCount * 0.12) * 4;
      fill(255, 215, 0);
      triangle(x + w / 2 - 8, y - 34 + b, x + w / 2 + 8, y - 34 + b, x + w / 2, y - 22 + b);
    }
  }

  boolean cerca(Jugador j) {
    return j.posicion.x < x + w + 10 && j.posicion.x + j.w > x - 10 &&
           j.posicion.y + j.h >= y + h - 15 && j.posicion.y + j.h <= y + h + 10;
  }
}
