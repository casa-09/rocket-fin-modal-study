// check that microcontroller is connected to accelerometer (ADXL345)
// check sampling rate (should be about 1600)
// check accelerometer reading (should be about z= 1 g)
#include <SPI.h>
const int CS_PIN = 9;                      
SPISettings adxl(2000000, MSBFIRST, SPI_MODE3);

void writeReg(byte reg, byte val) {
  SPI.beginTransaction(adxl); digitalWrite(CS_PIN, LOW);
  SPI.transfer(reg); SPI.transfer(val);
  digitalWrite(CS_PIN, HIGH); SPI.endTransaction();
}

byte readReg(byte reg) {
  SPI.beginTransaction(adxl); digitalWrite(CS_PIN, LOW);
  SPI.transfer(0x80 | reg);                  // bit 7 = read
  byte v = SPI.transfer(0x00);
  digitalWrite(CS_PIN, HIGH); SPI.endTransaction();
  return v;
}

int16_t readZ() {                            // burst-read all 6 data bytes, keep Z
  byte b[6];
  SPI.beginTransaction(adxl); digitalWrite(CS_PIN, LOW);
  SPI.transfer(0x80 | 0x40 | 0x32);          // read + multi-byte, start at DATAX0
  for (int i = 0; i < 6; i++) b[i] = SPI.transfer(0x00);
  digitalWrite(CS_PIN, HIGH); SPI.endTransaction();
  return (int16_t)((b[5] << 8) | b[4]);
}

void setup() {
  Serial.begin(115200);
  while (!Serial) {}
  pinMode(CS_PIN, OUTPUT); digitalWrite(CS_PIN, HIGH);
  SPI.begin();

  byte id = readReg(0x00);
  Serial.print("DEVID = 0x"); Serial.println(id, HEX);      // expect E5
  if (id != 0xE5) { Serial.println("Not found - check wiring"); while (1) {} }

  writeReg(0x31, 0x0B);   // DATA_FORMAT: full resolution, +/-16 g, 4-wire SPI
  writeReg(0x2C, 0x0E);   // BW_RATE: 1600 Hz
  writeReg(0x2D, 0x08);   // POWER_CTL: start measuring
  Serial.print("BW_RATE = 0x"); Serial.println(readReg(0x2C), HEX);  // expect E
}

void loop() {
  unsigned long n = 0, t0 = micros();
  while (micros() - t0 < 1000000UL) {        // count new samples for 1 s
    if (readReg(0x30) & 0x80) { readZ(); n++; }   // INT_SOURCE DATA_READY bit
  }
  float zg = readZ() * 0.0039;               // ~3.9 mg per count
  Serial.print("samples/s = "); Serial.print(n);
  Serial.print("   Z = "); Serial.print(zg, 3); Serial.println(" g");
}
