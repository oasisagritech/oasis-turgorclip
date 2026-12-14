#include <Arduino.h>
#include <Wire.h>
#include <SPI.h>
#include <SD.h>
#include <RTClib.h>
#include <esp_timer.h>
#include <math.h>
RTC_DS3231 rtc;
File logFile;
int64_t baseUs;
uint32_t baseUtc;
int64_t nextFlush;
void stopNode(const char *why) {
  Serial.println(why);
  if (logFile) logFile.close();
  while (true) delay(1000);
}
void setupStorage() {
  Serial.begin(115200);
  Wire.begin(8, 9);
  SPI.begin(12, 13, 11, 10);
  pinMode(15, OUTPUT);
  digitalWrite(15, HIGH);
  if (!rtc.begin()) stopNode("RTC missing");
  Serial.setTimeout(200);
  // Send a POSIX second over USB during the first eight seconds of boot.
  for (int i=0; i<80; ++i) {
    if (Serial.available()) {
      String line=Serial.readStringUntil('\n');
      line.trim();
      if (line.length()==10 && line.toInt()>=1704067200L) {
        rtc.adjust(DateTime((uint32_t)line.toInt()));
        break;
      }
    }
    delay(100);
  }
  if (rtc.lostPower()) stopNode("Set RTC in UTC over USB and restart");
  uint32_t old=rtc.now().unixtime();
  int64_t deadline=esp_timer_get_time()+1500000;
  do {
    baseUtc=rtc.now().unixtime();
    baseUs=esp_timer_get_time();
    if (baseUs>deadline) stopNode("RTC did not tick");
  } while (baseUtc==old);
  if (!SD.begin(10)) stopNode("SD mount failed");
  char path[24];
  for (unsigned i=0; i<100000; ++i) {
    snprintf(path,sizeof(path),"/run%05u.csv",i);
    if (!SD.exists(path)) {
      logFile=SD.open(path,FILE_WRITE);
      break;
    }
  }
  if (!logFile) stopNode("Cannot create run file");
  analogReadResolution(12);
}
uint64_t utcMs() {
  return uint64_t(baseUtc)*1000+(esp_timer_get_time()-baseUs)/1000;
}
void row(const char *line) {
  if (!logFile.println(line)) stopNode("SD write failed");
  if (esp_timer_get_time()>=nextFlush) {
    logFile.flush();
    if (logFile.getWriteError()) stopNode("SD flush failed");
    nextFlush=esp_timer_get_time()+1000000;
  }
}
void waitSlot(int64_t &next, int64_t period) {
  int64_t now=esp_timer_get_time();
  if (next==0) next=now;
  while (next<now-period) next+=period;
  while (next-esp_timer_get_time()>3000) delay(1);
  while (esp_timer_get_time()<next) delayMicroseconds(80);
  next+=period;
}
float beadC() {
  float v=analogReadMilliVolts(4);
  if (v<=5 || v>=3090) return NAN;
  float resistance=10000.0f*v/(3300.0f-v);
  return 1/(1/298.15f+logf(resistance/10000)/3950)-273.15f;
}
#include <esp_sleep.h>
void regWrite(uint8_t addr,uint16_t val) {
  Wire.beginTransmission(0x50); Wire.write(addr); Wire.write(val>>8); Wire.write(val&255);
  if (Wire.endTransmission()) stopNode("FDC write failed");
}
uint16_t regRead(uint8_t addr) {
  Wire.beginTransmission(0x50); Wire.write(addr);
  if (Wire.endTransmission(false) || Wire.requestFrom(0x50,2)!=2) stopNode("FDC read failed");
  uint16_t hi=Wire.read(); return (hi<<8)|Wire.read();
}
float capPf(int channel) {
  int mask=channel==0?8:4;
  regWrite(0x0C,0x0400|(mask<<4)); // single measurement at 100 samples/s
  delay(15);
  if (!(regRead(0x0C)&mask)) return NAN;
  uint32_t value=(uint32_t)regRead(2*channel)<<8;
  value|=regRead(2*channel+1)>>8;
  int32_t signedCode=(value & 0x800000)?(int32_t)value-16777216:(int32_t)value;
  return signedCode/524288.0f;
}
void setup() {
  setupStorage(); regWrite(8,0x1000); regWrite(9,0x3000);
  row("utc_ms,leaf_pf,gap_pf,leaf_c");
}
void loop() {
  static bool first=true;
  if (!first) { esp_sleep_enable_timer_wakeup(60000000ULL); esp_light_sleep_start(); }
  first=false;
  uint64_t start=utcMs(); float leaf=capPf(0); float gap=capPf(1);
  char line[100]; snprintf(line,sizeof(line),"%llu,%.5f,%.5f,%.2f",start,leaf,gap,beadC());
  row(line);
}
