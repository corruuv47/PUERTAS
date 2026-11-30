// HUD
void dibujarHUD() {
  float y0 = ALTO_MUNDO;
  noStroke();
  fill(color(10, 9, 8));
  rect(0, y0, ANCHO_JUEGO, ALTO_HUD);
  fill(color(70, 50, 28));
  rect(0, y0, ANCHO_JUEGO, 4);
  fill(color(34, 24, 14));
  rect(0, y0 + 4, ANCHO_JUEGO, 3);

  dibujarCorazon(34, y0 + 34, 5);
  dibujarBarraVida(90, y0 + 36, 300, 28);

  for (int i = 0; i < 3; i++) {
    dibujarSlot(450 + i * 82, y0 + 15, inventario[i], i + 1);
  }
  fill(color(58, 54, 51));
  rect(450 + 3 * 82 + 4, y0 + 20, 3, 60);
  dibujarSlotLlave(450 + 3 * 82 + 24, y0 + 15);

  dibujarOro(1062, y0 + 34);

  if (slotElegido >= 0 && inventario[slotElegido] != null) {
    String ayuda = "SUPR: TIRAR";
    if (inventario[slotElegido].equals("STAMINA")) ayuda = "F: USAR   " + ayuda;
    textoPixelDerecha(ayuda, 696, y0 + 3, 1.5, color(154, 145, 133));
  }
  if (staminaFrames > 0) {
    noStroke();
    fill(color(40, 36, 34));
    rect(90, y0 + 72, 300, 7);
    fill(color(255, 160, 40));
    rect(90, y0 + 72, 300 * staminaFrames / (float) STAMINA_DURACION, 7);
    textoPixel("STAMINA", 90, y0 + 83, 1.5, color(255, 160, 40));
  }

}

// Corazon
void dibujarCorazon(float x, float y, float t) {
  String[] f = { "0110110", "1111111", "1111111", "0111110", "0011100", "0001000" };
  noStroke();
  fill(color(80, 8, 18));
  for (int r = 0; r < f.length; r++) {
    for (int c = 0; c < 7; c++) {
      if (f[r].charAt(c) == '1') rect(x + c * t + t * 0.4, y + r * t + t * 0.4, t, t);
    }
  }
  fill(color(222, 40, 56));
  for (int r = 0; r < f.length; r++) {
    for (int c = 0; c < 7; c++) {
      if (f[r].charAt(c) == '1') rect(x + c * t, y + r * t, t, t);
    }
  }
  fill(color(255, 170, 178));
  rect(x + t, y + t, t, t);
}

// Barra de vida
void dibujarBarraVida(float x, float y, float w, float h) {
  boolean peligro = jugador.vida <= 35 && (frameCount / 15) % 2 == 0;
  noStroke();
  fill(peligro ? color(225, 45, 45) : color(200, 196, 188));
  rect(x - 4, y - 4, w + 8, h + 8);
  fill(color(42, 38, 36));
  rect(x, y, w, h);
  float ancho = w * constrain(jugador.vida, 0, 100) / 100.0;
  fill(color(200, 36, 48));
  rect(x, y, ancho, h);
  fill(color(238, 84, 94));
  rect(x, y, ancho, h / 3);
  fill(color(10, 9, 8));
  for (int i = 1; i < 10; i++) rect(x + w * i / 10.0 - 1, y, 2, h);
}

// Slots de items
void dibujarSlot(float x, float y, String item, int numero) {
  float t = 70;
  noStroke();
  boolean prendido = item != null && numero - 1 == slotElegido;
  fill(item == null ? color(61, 55, 48) : (prendido ? color(255, 215, 0) : color(120, 110, 98)));
  rect(x, y, t, t);
  fill(color(27, 24, 21));
  rect(x + 3, y + 3, t - 6, t - 6);
  if (item == null) {
    marcoPunteado(x, y, t);
  } else {
    dibujarIcono(item, x + t / 2, y + t / 2);
    int n = cantidadSlot[numero - 1];
    if (esApilable(item)) textoPixelDerecha("x" + n, x + t - 6, y + t - 14, 2, color(255, 215, 0));
    if (item.equals("LINTERNA")) {
      fill(color(10, 9, 8));
      rect(x + 8, y + t - 10, t - 16, 5);
      fill(cargaLinterna > 25 ? color(120, 220, 130) : color(225, 60, 50));
      rect(x + 8, y + t - 10, (t - 16) * cargaLinterna / 100.0, 5);
    }
  }
  textoPixel("" + numero, x + 7, y + 7, 2, color(154, 145, 133));
}

// Marco punteado
void marcoPunteado(float x, float y, float t) {
  fill(color(10, 9, 8));
  for (int i = 6; i < t - 6; i += 12) {
    rect(x + i, y, 6, 3);
    rect(x + i, y + t - 3, 6, 3);
    rect(x, y + i, 3, 6);
    rect(x + t - 3, y + i, 3, 6);
  }
}

// Slot de la llave
void dibujarSlotLlave(float x, float y) {
  float t = 70;
  boolean lleno = tieneLlave || tienePapel;
  noStroke();
  fill(lleno ? color(255, 215, 0) : color(61, 55, 48));
  rect(x, y, t, t);
  fill(lleno ? color(38, 30, 10) : color(27, 24, 21));
  rect(x + 3, y + 3, t - 6, t - 6);
  if (tienePapel) {
    dibujarIcono("PAPEL", x + t / 2, y + t / 2 - 6);
  } else if (tieneLlave) {
    dibujarIcono("LLAVE", x + t / 2, y + t / 2 - 6);
  } else {
    marcoPunteado(x, y, t);
  }
  String nombre = tienePapel ? "PAPEL" : "LLAVE";
  textoPixelCentro(nombre, x + t / 2, y + t - 17, 1.5, lleno ? color(255, 215, 0) : color(90, 84, 76));
}

// Iconos de items
void dibujarIcono(String item, float cx, float cy) {
  noStroke();
  PImage im = imagenItem(item);
  if (im != null && im.width > 0) {
    image(im, cx - 31, cy - 31, 62, 62);
    return;
  }
  if (item.equals("PILA")) {
    fill(color(60, 200, 90));
    rect(cx - 14, cy - 8, 28, 16);
    fill(color(220, 220, 220));
    rect(cx + 14, cy - 4, 4, 8);
  } else if (item.equals("LINTERNA")) {
    fill(color(255, 226, 138, 190));
    triangle(cx + 12, cy - 8, cx + 28, cy - 22, cx + 28, cy + 22);
    triangle(cx + 12, cy + 8, cx + 28, cy + 22, cx + 12, cy - 8);
    fill(color(138, 143, 152));
    rect(cx - 22, cy - 7, 26, 14);
    fill(color(85, 91, 100));
    rect(cx + 4, cy - 11, 9, 22);
    fill(color(205, 210, 218));
    rect(cx - 16, cy - 7, 4, 14);
  } else if (item.equals("GANZUA")) {
      fill(color(200, 206, 214));
      for (int i = 0; i < 6; i++) rect(cx - 14 + i * 5, cy + 10 - i * 5, 6, 6);
      rect(cx + 12, cy - 22, 12, 5);
      rect(cx + 19, cy - 22, 5, 12);
      fill(color(122, 90, 42));
      rect(cx - 24, cy + 12, 12, 8);
  } else if (item.equals("CRUCIFIJO")) {
      fill(color(250, 222, 120));
      rect(cx - 4, cy - 22, 8, 44);
      rect(cx - 15, cy - 10, 30, 8);
      fill(color(190, 150, 60));
      rect(cx - 1, cy - 22, 2, 44);
  } else if (item.equals("PAPEL")) {
      fill(color(238, 230, 205));
      rect(cx - 16, cy - 22, 32, 40);
      fill(color(150, 140, 120));
      for (int i = 0; i < 5; i++) rect(cx - 11, cy - 15 + i * 7, 22, 2);
  } else if (item.equals("LLAVE")) {
      fill(color(255, 185, 0));
      ellipse(cx - 16, cy, 18, 18);
      fill(color(38, 30, 10));
      ellipse(cx - 16, cy, 7, 7);
      fill(color(255, 185, 0));
      rect(cx - 8, cy - 3, 32, 6);
      rect(cx + 14, cy + 3, 5, 9);
      rect(cx + 5, cy + 3, 5, 7);
  }
}

// Oro
void dibujarOro(float xDerecha, float y) {
  String t = "" + oroJugador;
  float ancho = anchoPixel(t, 4);
  textoPixelDerecha(t, xDerecha, y, 4, color(255, 215, 0));
  float mx = xDerecha - ancho - 34;
  float my = y + 14;
  noStroke();
  fill(color(120, 90, 0));
  rect(mx - 12, my - 17, 24, 34);
  rect(mx - 17, my - 12, 34, 24);
  fill(color(255, 215, 0));
  rect(mx - 10, my - 15, 20, 30);
  rect(mx - 15, my - 10, 30, 20);
  fill(color(224, 180, 0));
  rect(mx - 6, my - 10, 12, 20);
}

// Libros (biblioteca)
void dibujarLibrosHUD(float y0) {
  textoPixel("LIBROS " + librosJuntados + "/" + CANT_COLORES, 806, y0 + 10, 2, color(235, 225, 200));
  textoPixelDerecha("R: NOTAS", 1086, y0 + 10, 2, color(255, 215, 0));
  for (int c = 0; c < CANT_COLORES; c++) {
    float cx = 806 + c * 36;
    noStroke();
    fill(colorDeLibro(c));
    rect(cx, y0 + 30, 30, 30);
    fill(0, 0, 0, colorEncontrado[c] ? 0 : 150);
    rect(cx, y0 + 30, 30, 30);
    String t = colorEncontrado[c] ? "" + hab.digitoDeColor(c) : "?";
    textoPixelCentro(t, cx + 15, y0 + 36, 3, color(255, 255, 255));
  }
}
