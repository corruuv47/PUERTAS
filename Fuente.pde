// Letras pixeladas
String glifo(char c) {
  switch (c) {
      case 'A': return "01110100011000111111100011000110001";
      case 'B': return "11110100011000111110100011000111110";
      case 'C': return "01110100011000010000100001000101110";
      case 'D': return "11110100011000110001100011000111110";
      case 'E': return "11111100001000011110100001000011111";
      case 'F': return "11111100001000011110100001000010000";
      case 'G': return "01110100011000010111100011000101111";
      case 'H': return "10001100011000111111100011000110001";
      case 'I': return "01110001000010000100001000010001110";
      case 'J': return "00111000100001000010000101001001100";
      case 'K': return "10001100101010011000101001001010001";
      case 'L': return "10000100001000010000100001000011111";
      case 'M': return "10001110111010110101100011000110001";
      case 'N': return "10001110011010110011100011000110001";
      case 'O': return "01110100011000110001100011000101110";
      case 'P': return "11110100011000111110100001000010000";
      case 'Q': return "01110100011000110001101011001001101";
      case 'R': return "11110100011000111110101001001010001";
      case 'S': return "01111100001000001110000010000111110";
      case 'T': return "11111001000010000100001000010000100";
      case 'U': return "10001100011000110001100011000101110";
      case 'V': return "10001100011000110001100010101000100";
      case 'W': return "10001100011000110101101011101110001";
      case 'X': return "10001100010101000100010101000110001";
      case 'Y': return "10001100010101000100001000010000100";
      case 'Z': return "11111000010001000100010001000011111";
      case '0': return "01110100011001110101110011000101110";
      case '1': return "00100011000010000100001000010001110";
      case '2': return "01110100010000100010001000100011111";
      case '3': return "11110000010000101110000010000111110";
      case '4': return "00010001100101010010111110001000010";
      case '5': return "11111100001111000001000011000101110";
      case '6': return "00110010001000011110100011000101110";
      case '7': return "11111000010001000100010000100001000";
      case '8': return "01110100011000101110100011000101110";
      case '9': return "01110100011000101111000010001001100";
      case '"': return "01010010100000000000000000000000000";
      case '.': return "00000000000000000000000000110001100";
      case ',': return "00000000000000000000011000010001000";
      case ':': return "00000011000110000000011000110000000";
      case '-': return "00000000000000011111000000000000000";
      case '!': return "00100001000010000100001000000000100";
      case '?': return "01110100010000100010001000000000100";
      case '/': return "00001000010001000100010001000010000";
      case '>': return "10000010000010000010001000100010000";
      case '<': return "00001000100010001000001000001000001";
      case '*': return "00000101010111011111011101010100000";
      case '+': return "00000001000010011111001000010000000";
      case '(': return "00010001000100001000010000010000010";
      case ')': return "01000001000001000010000100010001000";
      case ' ': return "00000000000000000000000000000000000";
  }
  return "00000000000000000000000000000000000";
}

// Sacar tildes
char sinTilde(char c) {
  switch (c) {
    case 'Á': return 'A';
    case 'É': return 'E';
    case 'Í': return 'I';
    case 'Ó': return 'O';
    case 'Ú': return 'U';
    case 'Ü': return 'U';
    case 'Ñ': return 'N';
    case '¡': return '!';
    case '¿': return '?';
  }
  return c;
}

// Ancho del texto
float anchoPixel(String t, float tam) {
  return t.length() * 6 * tam - tam;
}

// Escribir texto
void textoPixel(String t, float x, float y, float tam, int col) {
  t = t.toUpperCase();
  noStroke();
  fill(col);
  for (int i = 0; i < t.length(); i++) {
    String gl = glifo(sinTilde(t.charAt(i)));
    for (int k = 0; k < 35; k++) {
      if (gl.charAt(k) == '1') {

        rect(x + i * 6 * tam + (k % 5) * tam, y + (k / 5) * tam, tam + 0.6, tam + 0.6);
      }
    }
  }
}

// Texto centrado
void textoPixelCentro(String t, float cx, float y, float tam, int col) {
  textoPixel(t, cx - anchoPixel(t, tam) / 2, y, tam, col);
}

// Texto a la derecha
void textoPixelDerecha(String t, float xDerecha, float y, float tam, int col) {
  textoPixel(t, xDerecha - anchoPixel(t, tam), y, tam, col);
}

// Texto con sombra
void textoPixelSombra(String t, float cx, float y, float tam, int col, int sombra) {
  textoPixelCentro(t, cx + tam * 0.7, y + tam * 0.7, tam, sombra);
  textoPixelCentro(t, cx, y, tam, col);
}
