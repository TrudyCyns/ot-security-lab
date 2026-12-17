#include <Arduino.h>
#include <WiFi.h>
#include <ModbusIP_ESP8266.h>
#include "secrets.h"

const uint16_t MOTOR_COIL = 0; // gives coil 0 a readable name.
const uint16_t SPEED_HREG = 0; // holding register 0: "motor speed" setpoint, sane range 0-100
uint16_t lastSpeed = 0;
const unsigned long RECONNECT_INTERVAL_MS = 10000;

ModbusIP mb;            // creates the Modbus Object
bool lastState = false; // stores last state of the motor
unsigned long lastReconnectAttempt = 0;

void onWiFiEvent(WiFiEvent_t event, WiFiEventInfo_t info)
{
  if (event == ARDUINO_EVENT_WIFI_STA_DISCONNECTED)
  {
    Serial.print("Wi-Fi disconnected, reason code: ");
    Serial.println(info.wifi_sta_disconnected.reason);
  }
  else if (event == ARDUINO_EVENT_WIFI_STA_GOT_IP)
  {
    Serial.print("Got IP address: ");
    Serial.println(WiFi.localIP());
  }
}

// connection to network starts and finishes with the IP printed.
// it then startslistening for modbus commands and creates coil 0 so the server cna now read and write to it
void setup()
{
  Serial.begin(115200);

  WiFi.onEvent(onWiFiEvent);
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting to Wi-Fi");
  while (WiFi.status() != WL_CONNECTED)
  {
    delay(500);
    Serial.print(".");
  }
  Serial.println();
  Serial.print("Signal strength: ");
  Serial.print(WiFi.RSSI());
  Serial.println(" dBm");
  Serial.println();
  Serial.print("Connected. IP address: ");
  Serial.println(WiFi.localIP());
  WiFi.setSleep(false); // turns  off wifi power saving keeping the radio awaje at all times.

  mb.server();
  mb.addCoil(MOTOR_COIL);
  mb.addHreg(SPEED_HREG, 0); // create holding register 0, initial value 0
  Serial.println("Modbus server listening on port 502");
}

void loop()
{
  // Rejoinf wifi if connection dropped
  if (WiFi.status() != WL_CONNECTED)
  {
    if (millis() - lastReconnectAttempt >= RECONNECT_INTERVAL_MS)
    {
      Serial.println("Wi-Fi lost, reconnecting...");
      WiFi.disconnect();
      WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
      lastReconnectAttempt = millis();
    }
    delay(100);
    return;
  }

  mb.task(); // handles any Modbus commands that come through

  bool state = mb.Coil(MOTOR_COIL); // reads coil 0's value and stores it
  // if block only runs if the value has changed
  if (state != lastState)
  {
    digitalWrite(RGB_BUILTIN, state ? HIGH : LOW);
    Serial.println(state ? "Motor ON" : "Motor OFF");
    lastState = state;
  }

  uint16_t speed = mb.Hreg(SPEED_HREG); // read the register's current value.
  if (speed != lastSpeed)
  {
    Serial.print("Speed setpoint = ");
    Serial.println(speed);
    lastSpeed = speed;
  }

  delay(10);
}