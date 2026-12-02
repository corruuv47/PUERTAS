// Base de datos (MySQL / MariaDB de XAMPP)
import java.util.ArrayList;
import java.util.Properties;
import java.sql.Connection;
import java.sql.Driver;
import java.sql.Statement;
import java.sql.CallableStatement;
import java.sql.ResultSet;
import java.sql.Types;

String BD_HOST = "localhost";
int BD_PUERTO = 3306;
String BD_USUARIO = "root";
String BD_CLAVE = "";
String BD_NOMBRE = "puertas";
String BD_SCRIPT = "puertas.sql";

// Estado de la conexion (se muestra en estadisticas)
String mensajeBase = "";

// Registros de la partida en curso
class RegEncuentro {
  String entidad;
  int puerta;
  String resultado;
  RegEncuentro(String entidad, int puerta, String resultado) {
    this.entidad = entidad;
    this.puerta = puerta;
    this.resultado = resultado;
  }
}

class RegCompra {
  String item;
  RegCompra(String item) {
    this.item = item;
  }
}

class RegHallazgo {
  String item;
  int cantidad;
  String origen;
  int puerta;
  RegHallazgo(String item, int cantidad, String origen, int puerta) {
    this.item = item;
    this.cantidad = cantidad;
    this.origen = origen;
    this.puerta = puerta;
  }
}

// Partida terminada, lista para subir
class PartidaTerminada {
  int habitacion;
  int oro;
  int duracion;
  boolean victoria;
  String causa;
  ArrayList<RegEncuentro> encuentros;
  ArrayList<RegCompra> compras;
  ArrayList<RegHallazgo> hallazgos;
}

ArrayList<RegEncuentro> encuentros = new ArrayList<RegEncuentro>();
ArrayList<RegCompra> compras = new ArrayList<RegCompra>();
ArrayList<RegHallazgo> hallazgos = new ArrayList<RegHallazgo>();
ArrayList<PartidaTerminada> colaSubida = new ArrayList<PartidaTerminada>();
int oroTotalPartida = 0;
boolean dupeResuelto = false;
boolean figureResuelto = false;
boolean subiendo = false;

// Empezar a registrar una partida nueva
void reiniciarRegistros() {
  encuentros = new ArrayList<RegEncuentro>();
  compras = new ArrayList<RegCompra>();
  hallazgos = new ArrayList<RegHallazgo>();
  oroTotalPartida = 0;
  dupeResuelto = false;
  figureResuelto = false;
}

// Registrar un encuentro con una entidad
void registrarEncuentro(String entidad, boolean exitoso) {
  encuentros.add(new RegEncuentro(entidad, contadorHabitaciones, exitoso ? "EXITOSO" : "FALLIDO"));
}

// Registrar una compra en la tienda
void registrarCompra(String item) {
  compras.add(new RegCompra(nombreItemBase(item)));
}

// Registrar algo que se agarro de un cajon o cofre
void registrarHallazgo(String item, int cantidad, String origen) {
  hallazgos.add(new RegHallazgo(nombreItemBase(item), cantidad, origen, contadorHabitaciones));
}

// Nombre del item como esta en la tabla Items
String nombreItemBase(String item) {
  return item.substring(0, 1).toUpperCase() + item.substring(1).toLowerCase();
}

// Al salir de una habitacion se cierran los encuentros que quedaron abiertos
void cerrarEncuentrosHabitacion() {
  if (contadorHabitaciones == 0 || hab == null) return;
  if (hab.esBiblioteca && !figureResuelto) {
    figureResuelto = true;
    registrarEncuentro("Figure", true);
  }
  if (hab.falsas.length > 0 && !dupeResuelto) {
    registrarEncuentro("Dupe", true);
  }
  dupeResuelto = false;
}

// Terminar la partida y mandarla a la base
void guardarPartida(boolean victoria, String causa) {
  PartidaTerminada p = new PartidaTerminada();
  p.habitacion = contadorHabitaciones;
  p.oro = oroTotalPartida;
  p.duracion = segundosPartida();
  p.victoria = victoria;
  p.causa = victoria ? "Ninguna" : causa;
  p.encuentros = encuentros;
  p.compras = compras;
  p.hallazgos = hallazgos;
  synchronized (colaSubida) {
    colaSubida.add(p);
  }
  reiniciarRegistros();
  thread("subirPartidas");
}

// Abrir conexion (si la base no existe la crea con el script)
Connection abrirConexion() throws Exception {
  Driver driver = (Driver) Class.forName("org.mariadb.jdbc.Driver").getDeclaredConstructor().newInstance();
  Properties datos = new Properties();
  datos.put("user", BD_USUARIO);
  datos.put("password", BD_CLAVE);
  String url = "jdbc:mariadb://" + BD_HOST + ":" + BD_PUERTO + "/?connectTimeout=2500&socketTimeout=8000";
  Connection con = driver.connect(url, datos);
  if (con == null) throw new Exception("No se pudo conectar");

  Statement st = con.createStatement();
  ResultSet rs = st.executeQuery("SHOW DATABASES LIKE '" + BD_NOMBRE + "'");
  boolean existe = rs.next();
  rs.close();
  if (!existe) crearBase(con);
  st.execute("USE " + BD_NOMBRE);
  st.close();
  return con;
}

// Crear la base con el archivo exportado de phpMyAdmin
void crearBase(Connection con) throws Exception {
  String[] lineas = loadStrings(BD_SCRIPT);
  if (lineas == null) throw new Exception("Falta el archivo " + BD_SCRIPT);
  Statement st = con.createStatement();
  String delimitador = ";";
  String sentencia = "";
  for (int i = 0; i < lineas.length; i++) {
    String l = lineas[i].trim();
    if (l.length() == 0 || l.startsWith("--") || l.startsWith("/*")) continue;
    if (l.toUpperCase().startsWith("DELIMITER ")) {
      delimitador = l.substring(10).trim();
      continue;
    }
    sentencia += l + "\n";
    if (l.endsWith(delimitador)) {
      sentencia = sentencia.substring(0, sentencia.lastIndexOf(delimitador));
      if (sentencia.trim().length() > 0) st.execute(sentencia);
      sentencia = "";
    }
  }
  st.close();
}

// Subir las partidas que estan esperando (corre en otro hilo)
void subirPartidas() {
  if (subiendo) return;
  subiendo = true;
  Connection con = null;
  try {
    con = abrirConexion();
    con.setAutoCommit(false);
    while (true) {
      PartidaTerminada p = null;
      synchronized (colaSubida) {
        if (colaSubida.size() > 0) p = colaSubida.get(0);
      }
      if (p == null) break;
      subirUna(con, p);
      con.commit();
      synchronized (colaSubida) {
        colaSubida.remove(0);
      }
    }
    mensajeBase = "Partida guardada en la base";
  }
  catch (Exception e) {
    mensajeBase = "No se pudo guardar: " + e.getMessage();
    println(mensajeBase);
    try {
      if (con != null) con.rollback();
    }
    catch (Exception e2) {
    }
  }
  try {
    if (con != null) con.close();
  }
  catch (Exception e3) {
  }
  subiendo = false;
}

// Subir una partida con sus encuentros, compras y hallazgos
void subirUna(Connection con, PartidaTerminada p) throws Exception {
  CallableStatement cs = con.prepareCall("{call sp_GuardarPartida(?, ?, ?, ?, ?, ?)}");
  cs.setInt(1, p.habitacion);
  cs.setInt(2, p.oro);
  cs.setInt(3, p.duracion);
  cs.setBoolean(4, p.victoria);
  cs.setString(5, p.causa);
  cs.registerOutParameter(6, Types.INTEGER);
  cs.execute();
  int codigo = cs.getInt(6);
  cs.close();

  for (int i = 0; i < p.encuentros.size(); i++) {
    RegEncuentro e = p.encuentros.get(i);
    cs = con.prepareCall("{call sp_RegistrarEncuentro(?, ?, ?, ?)}");
    cs.setInt(1, codigo);
    cs.setString(2, e.entidad);
    cs.setInt(3, e.puerta);
    cs.setString(4, e.resultado);
    cs.execute();
    cs.close();
  }
  for (int i = 0; i < p.compras.size(); i++) {
    cs = con.prepareCall("{call sp_RegistrarCompra(?, ?)}");
    cs.setInt(1, codigo);
    cs.setString(2, p.compras.get(i).item);
    cs.execute();
    cs.close();
  }
  for (int i = 0; i < p.hallazgos.size(); i++) {
    RegHallazgo h = p.hallazgos.get(i);
    cs = con.prepareCall("{call sp_RegistrarHallazgo(?, ?, ?, ?, ?)}");
    cs.setInt(1, codigo);
    cs.setString(2, h.item);
    cs.setInt(3, h.cantidad);
    cs.setString(4, h.origen);
    cs.setInt(5, h.puerta);
    cs.execute();
    cs.close();
  }
}

// Estadisticas (se leen de las vistas)
int ESTADISTICAS_CARGANDO = 0;
int ESTADISTICAS_LISTAS = 1;
int ESTADISTICAS_ERROR = 2;
int estadoEstadisticas = ESTADISTICAS_CARGANDO;
String errorEstadisticas = "";

int statPartidas, statVictorias, statDerrotas, statMejorHab, statOroTotal;
String[] statEntidades = new String[0];
int[] statEvitadas = new int[0];
int[] statFallidas = new int[0];
int[] statMuertes = new int[0];
String[] statItems = new String[0];
int[] statItemsTotal = new int[0];
int statItemsHallados;

// Pedir las estadisticas (corre en otro hilo)
void cargarEstadisticas() {
  estadoEstadisticas = ESTADISTICAS_CARGANDO;
  Connection con = null;
  try {
    con = abrirConexion();
    Statement st = con.createStatement();

    ResultSet rs = st.executeQuery("SELECT * FROM vEstadisticasGenerales");
    if (rs.next()) {
      statPartidas = rs.getInt("Partidas");
      statVictorias = rs.getInt("Victorias");
      statDerrotas = rs.getInt("Derrotas");
      statMejorHab = rs.getInt("MejorHabitacion");
      statOroTotal = rs.getInt("OroTotal");
    }
    rs.close();

    ArrayList<String> nombres = new ArrayList<String>();
    ArrayList<Integer> evi = new ArrayList<Integer>();
    ArrayList<Integer> fal = new ArrayList<Integer>();
    rs = st.executeQuery("SELECT Entidad, Evitadas, Fallidas FROM vEvitadasPorEntidad ORDER BY Entidad");
    while (rs.next()) {
      nombres.add(rs.getString("Entidad"));
      evi.add(rs.getInt("Evitadas"));
      fal.add(rs.getInt("Fallidas"));
    }
    rs.close();
    statEntidades = new String[nombres.size()];
    statEvitadas = new int[nombres.size()];
    statFallidas = new int[nombres.size()];
    statMuertes = new int[nombres.size()];
    for (int i = 0; i < nombres.size(); i++) {
      statEntidades[i] = nombres.get(i);
      statEvitadas[i] = evi.get(i);
      statFallidas[i] = fal.get(i);
    }

    rs = st.executeQuery("SELECT Entidad, Muertes FROM vMuertesPorEntidad");
    while (rs.next()) {
      for (int i = 0; i < statEntidades.length; i++) {
        if (statEntidades[i].equalsIgnoreCase(rs.getString("Entidad"))) statMuertes[i] = rs.getInt("Muertes");
      }
    }
    rs.close();

    statItemsHallados = 0;
    statItems = new String[] { "Linterna", "Encendedor", "Ganzua", "Stamina", "Pila", "Curita" };
    statItemsTotal = new int[statItems.length];
    rs = st.executeQuery("SELECT Item, Total FROM vItemsHallados ORDER BY Item");
    while (rs.next()) {
      String nombre = rs.getString("Item");
      int total = rs.getInt("Total");
      if (!nombre.equalsIgnoreCase("Oro")) {
        for (int i = 0; i < statItems.length; i++) {
          if (statItems[i].equalsIgnoreCase(nombre)) statItemsTotal[i] = total;
        }
        statItemsHallados += total;
      }
    }
    rs.close();
    st.close();
    estadoEstadisticas = ESTADISTICAS_LISTAS;
  }
  catch (Exception e) {
    errorEstadisticas = e.getMessage();
    println(errorEstadisticas);
    estadoEstadisticas = ESTADISTICAS_ERROR;
  }
  try {
    if (con != null) con.close();
  }
  catch (Exception e2) {
  }
}

// Abrir la pantalla de estadisticas
void abrirEstadisticas() {
  estado = ESTADO_ESTADISTICAS;
  estadoEstadisticas = ESTADISTICAS_CARGANDO;
  thread("cargarEstadisticas");
}

// Teclas de estadisticas
void teclasEstadisticas(boolean esc) {
  if (esc || key == ENTER || key == RETURN || key == ' ') {
    estado = ESTADO_MENU;
  } else if ((key == 'r' || key == 'R') && estadoEstadisticas == ESTADISTICAS_ERROR) {
    estadoEstadisticas = ESTADISTICAS_CARGANDO;
    thread("cargarEstadisticas");
  }
}

// Pantalla de estadisticas
void dibujarEstadisticas() {
  dibujarFondoRetro(false);
  textoPixelSombra("ESTADISTICAS", ANCHO_JUEGO / 2, 24, 8, color(255, 215, 0), color(90, 40, 5));
  int dorado = color(255, 215, 0);
  int crema = color(235, 225, 200);
  int gris = color(154, 145, 133);

  if (estadoEstadisticas == ESTADISTICAS_CARGANDO) {
    panelPixel(250, 240, 600, 160);
    textoPixelCentro("CARGANDO...", ANCHO_JUEGO / 2, 310, 5, crema);
  } else if (estadoEstadisticas == ESTADISTICAS_ERROR) {
    panelPixel(150, 210, 800, 260);
    textoPixelCentro("SIN CONEXION CON LA BASE", ANCHO_JUEGO / 2, 250, 4, color(190, 80, 70));
    textoPixelCentro("PRENDE MYSQL EN XAMPP", ANCHO_JUEGO / 2, 320, 3, crema);
    textoPixelCentro("R: REINTENTAR", ANCHO_JUEGO / 2, 380, 3, dorado);
  } else {
    // general
    panelPixel(50, 110, 450, 300);
    textoPixel("GENERAL", 80, 128, 3, dorado);
    lineaStat("PARTIDAS", "" + statPartidas, 80, 470, 172, 3);
    lineaStat("VICTORIAS", "" + statVictorias, 80, 470, 208, 3);
    lineaStat("DERROTAS", "" + statDerrotas, 80, 470, 244, 3);
    lineaStat("MEJOR HABITACION", "" + statMejorHab, 80, 470, 280, 3);
    lineaStat("ORO TOTAL", "" + statOroTotal, 80, 470, 316, 3);
    lineaStat("ITEMS HALLADOS", "" + statItemsHallados, 80, 470, 352, 3);

    // entidades
    panelPixel(530, 110, 520, 300);
    textoPixel("ENTIDADES", 560, 128, 3, dorado);
    textoPixelDerecha("EVITADAS", 825, 132, 2, gris);
    textoPixelDerecha("FALLIDAS", 930, 132, 2, gris);
    textoPixelDerecha("MUERTES", 1030, 132, 2, gris);
    int totalEvitadas = 0;
    int totalFallidas = 0;
    int totalMuertes = 0;
    for (int i = 0; i < statEntidades.length; i++) {
      float fy = 164 + i * 30;
      textoPixel(statEntidades[i], 560, fy, 3, crema);
      textoPixelDerecha("" + statEvitadas[i], 825, fy, 3, dorado);
      textoPixelDerecha("" + statFallidas[i], 930, fy, 3, dorado);
      textoPixelDerecha("" + statMuertes[i], 1030, fy, 3, dorado);
      totalEvitadas += statEvitadas[i];
      totalFallidas += statFallidas[i];
      totalMuertes += statMuertes[i];
    }
    fill(color(90, 60, 25));
    rect(560, 164 + statEntidades.length * 30 + 2, 470, 3);
    float fy2 = 164 + statEntidades.length * 30 + 14;
    textoPixel("TOTAL", 560, fy2, 3, crema);
    textoPixelDerecha("" + totalEvitadas, 825, fy2, 3, dorado);
    textoPixelDerecha("" + totalFallidas, 930, fy2, 3, dorado);
    textoPixelDerecha("" + totalMuertes, 1030, fy2, 3, dorado);

    // items hallados
    panelPixel(50, 430, 1000, 150);
    textoPixel("ITEMS HALLADOS", 80, 448, 3, dorado);
    for (int i = 0; i < statItems.length; i++) {
      float ix = 80 + (i % 3) * 320;
      float iy = 490 + (i / 3) * 36;
      lineaStat(statItems[i], "" + statItemsTotal[i], ix, ix + 280, iy, 3);
    }
  }

  textoPixelCentro("ENTER O ESC: VOLVER", ANCHO_JUEGO / 2, 640, 2, gris);
  lineasCRT();
}

// Ranking: las 5 partidas con mas oro
int estadoRanking = ESTADISTICAS_CARGANDO;
String errorRanking = "";
String[] rankFecha = new String[0];
int[] rankOro = new int[0];
int[] rankHab = new int[0];
int[] rankDuracion = new int[0];
boolean[] rankVictoria = new boolean[0];

// Pedir el ranking (corre en otro hilo)
void cargarRanking() {
  estadoRanking = ESTADISTICAS_CARGANDO;
  Connection con = null;
  try {
    con = abrirConexion();
    Statement st = con.createStatement();
    ResultSet rs = st.executeQuery("SELECT Fecha, OroJuntado, HabAlcanzada, Duracion, Victoria FROM Partidas ORDER BY OroJuntado DESC, Fecha DESC LIMIT 5");
    ArrayList<String> fechas = new ArrayList<String>();
    ArrayList<Integer> oros = new ArrayList<Integer>();
    ArrayList<Integer> habs = new ArrayList<Integer>();
    ArrayList<Integer> duraciones = new ArrayList<Integer>();
    ArrayList<Boolean> victorias = new ArrayList<Boolean>();
    while (rs.next()) {
      String f = rs.getString("Fecha");
      fechas.add(f.substring(8, 10) + "/" + f.substring(5, 7) + "/" + f.substring(2, 4));
      oros.add(rs.getInt("OroJuntado"));
      habs.add(rs.getInt("HabAlcanzada"));
      duraciones.add(rs.getInt("Duracion"));
      victorias.add(rs.getBoolean("Victoria"));
    }
    rs.close();
    st.close();
    rankFecha = new String[fechas.size()];
    rankOro = new int[fechas.size()];
    rankHab = new int[fechas.size()];
    rankDuracion = new int[fechas.size()];
    rankVictoria = new boolean[fechas.size()];
    for (int i = 0; i < fechas.size(); i++) {
      rankFecha[i] = fechas.get(i);
      rankOro[i] = oros.get(i);
      rankHab[i] = habs.get(i);
      rankDuracion[i] = duraciones.get(i);
      rankVictoria[i] = victorias.get(i);
    }
    estadoRanking = ESTADISTICAS_LISTAS;
  }
  catch (Exception e) {
    errorRanking = e.getMessage();
    println(errorRanking);
    estadoRanking = ESTADISTICAS_ERROR;
  }
  try {
    if (con != null) con.close();
  }
  catch (Exception e2) {
  }
}

// Abrir la pantalla de ranking
void abrirRanking() {
  estado = ESTADO_RANKING;
  estadoRanking = ESTADISTICAS_CARGANDO;
  thread("cargarRanking");
}

// Teclas del ranking
void teclasRanking(boolean esc) {
  if (esc || key == ENTER || key == RETURN || key == ' ') {
    estado = ESTADO_MENU;
  } else if ((key == 'r' || key == 'R') && estadoRanking == ESTADISTICAS_ERROR) {
    estadoRanking = ESTADISTICAS_CARGANDO;
    thread("cargarRanking");
  }
}

// Pantalla de ranking
void dibujarRanking() {
  dibujarFondoRetro(false);
  textoPixelSombra("RANKING", ANCHO_JUEGO / 2, 24, 9, color(255, 215, 0), color(90, 40, 5));
  int dorado = color(255, 215, 0);
  int crema = color(235, 225, 200);
  int gris = color(154, 145, 133);

  if (estadoRanking == ESTADISTICAS_CARGANDO) {
    panelPixel(250, 240, 600, 160);
    textoPixelCentro("CARGANDO...", ANCHO_JUEGO / 2, 310, 5, crema);
  } else if (estadoRanking == ESTADISTICAS_ERROR) {
    panelPixel(150, 210, 800, 260);
    textoPixelCentro("SIN CONEXION CON LA BASE", ANCHO_JUEGO / 2, 250, 4, color(190, 80, 70));
    textoPixelCentro("PRENDE MYSQL EN XAMPP", ANCHO_JUEGO / 2, 320, 3, crema);
    textoPixelCentro("R: REINTENTAR", ANCHO_JUEGO / 2, 380, 3, dorado);
  } else {
    panelPixel(50, 120, 1000, 440);
    textoPixel("TOP 5 PARTIDAS CON MAS ORO", 90, 140, 3, dorado);
    textoPixel("FECHA", 140, 196, 2, gris);
    textoPixelDerecha("ORO", 440, 196, 2, gris);
    textoPixelDerecha("HAB", 580, 196, 2, gris);
    textoPixelDerecha("TIEMPO", 720, 196, 2, gris);
    textoPixel("RESULTADO", 780, 196, 2, gris);
    for (int i = 0; i < rankFecha.length; i++) {
      float fy = 232 + i * 60;
      int c = (i == 0) ? dorado : crema;
      textoPixel("" + (i + 1), 90, fy, 3, c);
      textoPixel(rankFecha[i], 140, fy, 3, c);
      textoPixelDerecha("" + rankOro[i], 440, fy, 3, c);
      textoPixelDerecha("" + rankHab[i], 580, fy, 3, c);
      textoPixelDerecha(nf(rankDuracion[i] / 60, 2) + ":" + nf(rankDuracion[i] % 60, 2), 720, fy, 3, c);
      textoPixel(rankVictoria[i] ? "VICTORIA" : "DERROTA", 780, fy, 3, c);
    }
    if (rankFecha.length == 0) textoPixelCentro("TODAVIA NO HAY PARTIDAS", ANCHO_JUEGO / 2, 330, 3, gris);
  }

  textoPixelCentro("ENTER O ESC: VOLVER", ANCHO_JUEGO / 2, 640, 2, gris);
  lineasCRT();
}
