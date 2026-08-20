void setup() {
  Serial.begin(115200);   // Diagnostic Serial Monitor on your PC
  Serial1.begin(115200);  // Internal bridge connection to the Qualcomm Linux processor
  
  Serial.println("MCU Ready. Waiting for data from Qualcomm MPU...");
}

void loop() {
  // Read decrypted messages forwarded by the Linux side
  if (Serial1.available()) {
    String data = Serial1.readStringUntil('\n');
    Serial.print("Received Decrypted Data from Mobile App: ");
    Serial.println(data);
  }
}