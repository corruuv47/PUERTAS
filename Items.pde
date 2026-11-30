// Items
PImage imgLinterna, imgEncendedor, imgGanzua, imgStamina;
PImage imgCofreCerrado, imgCofreAbierto;
int[] cantidadSlot = new int[3];
int slotElegido = -1;
boolean confirmandoBorrar = false;
int opcionBorrar = 1;
float cargaLinterna = 100;
String luzActiva = null;
int staminaFrames = 0;
String avisoJugador = null;
int avisoJugadorHasta = 0;

final int STAMINA_DURACION = 600;
final float STAMINA_MULT = 1.5;
final int MAX_APILABLE = 3;
final float DURACION_LINTERNA = 7200;

// Reiniciar items
void reiniciarItems() {
  for (int i = 0; i < 3; i++) cantidadSlot[i] = 0;
  slotElegido = -1;
  confirmandoBorrar = false;
  cargaLinterna = 100;
  luzActiva = null;
  staminaFrames = 0;
  avisoJugador = null;
}

// Imagen de un item
PImage imagenItem(String item) {
  if (item.equals("LINTERNA")) return imgLinterna;
  if (item.equals("ENCENDEDOR")) return imgEncendedor;
  if (item.equals("GANZUA")) return imgGanzua;
  if (item.equals("STAMINA")) return imgStamina;
  return null;
}

// Item de un cajon
String itemDeCodigo(int c) {
  if (c == 5) return "PILA";
  if (c == 6) return "ENCENDEDOR";
  if (c == 7) return "GANZUA";
  if (c == 8) return "STAMINA";
  if (c == 9) return "LINTERNA";
  return null;
}

// Es apilable?
boolean esApilable(String item) {
  return item.equals("GANZUA") || item.equals("STAMINA");
}

// Slot de un item
int slotDe(String item) {
  for (int i = 0; i < 3; i++) {
    if (inventario[i] != null && inventario[i].equals(item)) return i;
  }
  return -1;
}

// Slot libre
int slotLibre() {
  for (int i = 0; i < 3; i++) {
    if (inventario[i] == null) return i;
  }
  return -1;
}

// Motivo por el que no entra (null si entra)
String motivoNoGuardar(String item) {
  if (item.equals("PILA")) {
    if (slotDe("LINTERNA") < 0) return "Necesitas una linterna";
    if (cargaLinterna >= 99.5) return "La linterna esta llena";
    return null;
  }
  int s = slotDe(item);
  if (esApilable(item)) {
    if (s >= 0) return (cantidadSlot[s] >= MAX_APILABLE) ? "Ya llevas el maximo" : null;
  } else if (s >= 0) {
    return "Ya lo tenes";
  }
  if (slotLibre() < 0) return "Inventario lleno";
  return null;
}

boolean puedeGuardar(String item) {
  return motivoNoGuardar(item) == null;
}

// Guardar item
void guardarItem(String item) {
  if (item.equals("PILA")) {
    cargaLinterna = 100;
    return;
  }
  int s = slotDe(item);
  if (s >= 0 && esApilable(item)) {
    cantidadSlot[s]++;
    return;
  }
  s = slotLibre();
  inventario[s] = item;
  cantidadSlot[s] = 1;
  if (item.equals("LINTERNA")) cargaLinterna = 100;
}

// Tiene ganzua?
boolean tieneGanzua() {
  return slotElegido >= 0 && inventario[slotElegido] != null && inventario[slotElegido].equals("GANZUA");
}

// Gastar una ganzua
void gastarGanzua() {
  int s = slotDe("GANZUA");
  if (s < 0) return;
  cantidadSlot[s]--;
  if (cantidadSlot[s] <= 0) inventario[s] = null;
}

// Elegir un slot (teclas 1, 2, 3)
void elegirSlot(int i) {
  if (inventario[i] == null) return;
  slotElegido = (slotElegido == i) ? -1 : i;
}

// Usar el item elegido (F)
void usarElegido() {
  if (slotElegido < 0 || inventario[slotElegido] == null) return;
  if (inventario[slotElegido].equals("STAMINA")) {
    staminaFrames = STAMINA_DURACION;
    sonar(sStamina);
    cantidadSlot[slotElegido]--;
    if (cantidadSlot[slotElegido] <= 0) {
      inventario[slotElegido] = null;
      slotElegido = -1;
    }
  }
}

// Tirar el item elegido
void tirarElegido() {
  if (slotElegido < 0 || inventario[slotElegido] == null) return;
  inventario[slotElegido] = null;
  cantidadSlot[slotElegido] = 0;
  slotElegido = -1;
}

// Teclas de la confirmacion
void teclasBorrar(boolean esc) {
  if (esc || key == 'n' || key == 'N') {
    confirmandoBorrar = false;
  } else if (key == 'a' || key == 'A' || keyCode == LEFT) {
    opcionBorrar = 0;
  } else if (key == 'd' || key == 'D' || keyCode == RIGHT) {
    opcionBorrar = 1;
  } else if (key == 's' || key == 'S') {
    tirarElegido();
    confirmandoBorrar = false;
  } else if (key == ENTER || key == RETURN) {
    if (opcionBorrar == 0) tirarElegido();
    confirmandoBorrar = false;
  }
}

// Cartel de confirmacion
void dibujarConfirmarBorrar() {
  if (!confirmandoBorrar || slotElegido < 0 || inventario[slotElegido] == null) return;
  noStroke();
  fill(0, 150);
  rect(0, 0, ANCHO_JUEGO, ALTO_MUNDO);
  panelPixel(300, 200, 500, 190);
  textoPixelCentro("TIRAR " + inventario[slotElegido] + "?", ANCHO_JUEGO / 2, 236, 4, color(235, 225, 200));
  textoPixelCentro("SE BORRA DE TU INVENTARIO", ANCHO_JUEGO / 2, 282, 2, color(154, 145, 133));
  opcionPixel("SI", 440, 320, 4, opcionBorrar == 0);
  opcionPixel("NO", 640, 320, 4, opcionBorrar == 1);
}

// Actualizar items
void actualizarItems() {
  if (staminaFrames > 0) staminaFrames--;
  if (slotElegido >= 0 && inventario[slotElegido] == null) slotElegido = -1;
  luzActiva = null;
  if (slotElegido >= 0) {
    String it = inventario[slotElegido];
    if (it.equals("ENCENDEDOR")) luzActiva = it;
    if (it.equals("LINTERNA") && cargaLinterna > 0) luzActiva = it;
  }
  if (luzActiva != null && luzActiva.equals("LINTERNA")) {
    cargaLinterna -= 100 / DURACION_LINTERNA;
    if (cargaLinterna <= 0) {
      cargaLinterna = 0;
      luzActiva = null;
    }
  }
}

// Radio de la luz
float radioLuz() {
  if (luzActiva == null) return 0;
  if (luzActiva.equals("LINTERNA")) return LARGO_HAZ;
  return RADIO_ENCENDEDOR_LUZ;
}

// Aviso sobre el jugador
void avisar(String t) {
  avisoJugador = t;
  avisoJugadorHasta = millis() + 2000;
}

void dibujarAvisoJugador() {
  if (avisoJugador == null || millis() > avisoJugadorHasta) return;
  textAlign(CENTER);
  textSize(16);
  fill(255, 120, 90);
  text(avisoJugador, jugador.posicion.x + jugador.w / 2, jugador.posicion.y - 18);
}

// Timothy ataca
void golpeTimothy() {
  registrarEncuentro("Timothy", false);
  jugador.recibirDanio(DANIO_TIMOTHY, "Timothy");
  sonar(sPato);
}

// Comprar en la tienda
void comprar(Vitrina v) {
  if (v.vendido) return;
  if (oroJugador < v.precio) {
    avisar("No te alcanza el oro");
    return;
  }
  String motivo = motivoNoGuardar(v.item);
  if (motivo != null) {
    avisar(motivo);
    return;
  }
  oroJugador -= v.precio;
  guardarItem(v.item);
  registrarCompra(v.item);
  if (!esApilable(v.item)) v.vendido = true;
}
