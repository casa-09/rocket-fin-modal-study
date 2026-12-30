// captures burst of acceleration data during fin tap
// aftering arming board, sensor records baseline of quiet samples and records burst when the sample differs 
//from baseline by more than threshold
// burst format: TRIG,<index>(skipped by readburst.m) START / N,<n> / FS,<measured rate> / n integer counts / END
//  USE_FAKE = true tests the pipeline without the sensor (no tap)

#include <SPI.h>


const bool     USE_FAKE       = false;   // true = fake 117.3 Hz signal, no sensor
const int      CS_PIN         = 9;       
const uint16_t N_SAMPLES      = 3200;    // samples per burst (2.0 s at 1600 Hz)
const uint16_t PRE            = 160;     // samples before  tap (0.1 s)
const int16_t  THRESH         = 128;     // trigger threshold  (~0.5 g)
const uint16_t N_BASELINE     = 200;     // quiet samples averaged for the baseline
const unsigned long ARM_TIMEOUT_MS = 20000;  //20 s
const float    FS_HZ          = 1600.0;  // target rate 
const float    G_PER_COUNT    = 0.0039;  // ADXL345 full resolution, ~3.9 mg per count
const unsigned long PERIOD_US = (unsigned long)(1000000.0 / FS_HZ + 0.5);  // 625 us

// Fake signal 
const float F_FAKE    = 117.3;       
const float ZETA_FAKE = 0.01;
const float A_FAKE    = 2.0;             


const byte REG_DEVID       = 0x00;
const byte REG_BW_RATE     = 0x2C;
const byte REG_POWER_CTL   = 0x2D;
const byte REG_INT_SOURCE  = 0x30;
const byte REG_DATA_FORMAT = 0x31;
const byte REG_DATAX0      = 0x32;

SPISettings adxl(500000, MSBFIRST, SPI_MODE3);

//Timing
int16_t buf[N_SAMPLES];       
int16_t ring[PRE];             
unsigned long nextTime;        
float fsMeasured = 0.0;       
int   trigIndex  = -1;         


void writeReg(byte reg, byte val) {
  SPI.beginTransaction(adxl); digitalWrite(CS_PIN, LOW);
  SPI.transfer(reg); SPI.transfer(val);
  digitalWrite(CS_PIN, HIGH); SPI.endTransaction();
}

byte readReg(byte reg) {
  SPI.beginTransaction(adxl); digitalWrite(CS_PIN, LOW);
  SPI.transfer(0x80 | reg);                      // bit 7 = read
  byte v = SPI.transfer(0x00);
  digitalWrite(CS_PIN, HIGH); SPI.endTransaction();
  return v;
}

uint32_t nRetries = 0;             // failed reads in burst

int16_t readZ() {
  byte b[6];
  for (int attempt = 0; attempt < 3; attempt++) {
    SPI.beginTransaction(adxl); digitalWrite(CS_PIN, LOW);
    SPI.transfer(0x80 | 0x40 | REG_DATAX0);
    for (int i = 0; i < 6; i++) b[i] = SPI.transfer(0x00);
    digitalWrite(CS_PIN, HIGH); SPI.endTransaction();

    bool allZero = true;
    for (int i = 0; i < 6; i++) if (b[i] != 0) { allZero = false; break; }
    if (!allZero) break;               // good read
    nRetries++;                        // all zeros means failed read
  }
  return (int16_t)((b[5] << 8) | b[4]);
}


int16_t fakeSample(uint32_t i) {
  float t = i / FS_HZ;
  float w = 2.0 * PI * F_FAKE;
  float g = 1.0 + A_FAKE * exp(-ZETA_FAKE * w * t) * sin(w * t);
  return (int16_t) round(g / G_PER_COUNT);
}


void waitForNextSample() {
  if (USE_FAKE) {
    while ((long)(micros() - nextTime) < 0) { }  
    nextTime += PERIOD_US;
  } else {
    while ((readReg(REG_INT_SOURCE) & 0x80) == 0) { } 
  }
}


void recordFake() {
  unsigned long tFirst = 0, tLast = 0;
  trigIndex = -1;
  nextTime = micros();
  for (uint16_t i = 0; i < N_SAMPLES; i++) {
    waitForNextSample();
    if (i == 0)             tFirst = micros();
    if (i == N_SAMPLES - 1) tLast  = micros();
    buf[i] = fakeSample(i);
  }
  fsMeasured = (N_SAMPLES - 1) * 1000000.0 / (float)(tLast - tFirst);
}


bool recordTriggered() {
  // Baseline: average of quiet samples 
  nRetries = 0;
  readZ();                                      
  long sum = 0;
  for (uint16_t i = 0; i < N_BASELINE; i++) {
    waitForNextSample();
    sum += readZ();
  }
  int16_t baseline = (int16_t)(sum / N_BASELINE);
  Serial.print("BASELINE,"); Serial.println(baseline);
  Serial.println("ARMED - tap the fin");

  // Wait until sample reaches threshold
  uint16_t head = 0, filled = 0;
  unsigned long tArm = millis();
  while (true) {
    waitForNextSample();
    int16_t z = readZ();
    ring[head] = z;
    head = (head + 1) % PRE;
    if (filled < PRE) filled++;
    if (filled == PRE && abs(z - baseline) > THRESH) break;   // tap detected
    if (millis() - tArm > ARM_TIMEOUT_MS) {
      Serial.println("TIMEOUT - no tap detected, send r to try again");
      return false;
    }
  }

  //find tap trigger
  for (uint16_t k = 0; k < PRE; k++) buf[k] = ring[(head + k) % PRE];
  trigIndex = PRE - 1;

  // record burst
  unsigned long tFirst = 0, tLast = 0;
  for (uint16_t i = PRE; i < N_SAMPLES; i++) {
    waitForNextSample();
    if (i == PRE)           tFirst = micros();
    if (i == N_SAMPLES - 1) tLast  = micros();
    buf[i] = readZ();
  }
  fsMeasured = (N_SAMPLES - 1 - PRE) * 1000000.0 / (float)(tLast - tFirst);
  return true;
}

// record with no trigger
void recordQuiet() {                    
  nRetries = 0;
  unsigned long tFirst = 0, tLast = 0;
  trigIndex = -1;
  readZ();                             
  for (uint16_t i = 0; i < N_SAMPLES; i++) {
    waitForNextSample();
    if (i == 0)             tFirst = micros();
    if (i == N_SAMPLES - 1) tLast  = micros();
    buf[i] = readZ();
  }
  fsMeasured = (N_SAMPLES - 1) * 1000000.0 / (float)(tLast - tFirst);
}

// send burst
void dumpBurst() {
  if (trigIndex >= 0) {                          
    Serial.print("TRIG,"); Serial.println(trigIndex);
  }
  Serial.print("RETRIES,"); Serial.println(nRetries);
  Serial.println("START");
  Serial.print("N,");  Serial.println(N_SAMPLES);
  Serial.print("FS,"); Serial.println(fsMeasured, 3);
  for (uint16_t i = 0; i < N_SAMPLES; i++) {
    Serial.println(buf[i]);
  }
  Serial.println("END");
}



void setup() {
  Serial.begin(115200);
  unsigned long t0 = millis();
  while (!Serial && millis() - t0 < 3000) { }    // wait up to 3 s for a connection

  if (!USE_FAKE) {
    pinMode(CS_PIN, OUTPUT);
    digitalWrite(CS_PIN, HIGH);
    SPI.begin();

    byte id = readReg(REG_DEVID);
    if (id != 0xE5) {                             
      while (1) {
        Serial.print("ERROR: DEVID = 0x"); Serial.print(id, HEX);
        Serial.println(" (expected E5) - check wiring, then power-cycle");
        delay(2000);
      }
    }
    writeReg(REG_DATA_FORMAT, 0x0B);              // full resolution, +/-16 g, 4-wire SPI
    writeReg(REG_BW_RATE,     0x0E);              // 1600 Hz
    writeReg(REG_POWER_CTL,   0x08);              // start measuring
  }
  Serial.println("READY");
}



void loop() {
  if (Serial.available() > 0) {
    char c = Serial.read();
    if (c == 'r') {                             
      if (USE_FAKE) {
        recordFake();
        dumpBurst();
      } else if (recordTriggered()) {
        dumpBurst();
      }
    }
     else if (c == 'q' && !USE_FAKE) {   
      recordQuiet();
      dumpBurst();
    }
  }
}