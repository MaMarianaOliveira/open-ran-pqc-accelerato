#include <Crypto.h>
#include <SHA3.h>

// Instancia o algoritmo SHA3-256 (Padrão "Aceler" base do Cyber)
SHA3_256 sha3;

// Nosso "payload" de teste: 25 bytes simulando um pacote Open RAN
// Texto contido: "TCC Acelerador PQC Vidor!"
uint8_t payload[25] = {
  0x54, 0x43, 0x43, 0x20, 0x41, 0x63, 0x65, 0x6c, 0x65, 0x72, 
  0x61, 0x64, 0x6f, 0x72, 0x20, 0x50, 0x51, 0x43, 0x20, 0x56, 
  0x69, 0x64, 0x6f, 0x72, 0x21
};

// Variável para armazenar o hash gerado (32 bytes)
uint8_t hashResult[32];

// Variáveis de tempo
unsigned long t_inicio;
unsigned long t_fim;
unsigned long latencia;

void setup() {
  // Inicializa a Serial
  Serial.begin(9600);
  
  // Aguarda abrir o Serial Monitor para começar
  while (!Serial);

  Serial.println("---------------------------------------------------");
  Serial.println("   BENCHMARK SHA-3 (ARM Cortex-M0+)   ");
  Serial.println("---------------------------------------------------");
}

void loop() {
  // Marca o tempo de início (em microssegundos)
  t_inicio = micros();

  // --- Execução do Algoritmo ---
  sha3.reset();
  sha3.update(payload, sizeof(payload));
  sha3.finalize(hashResult, sizeof(hashResult));
  // -----------------------------

  // Marca o tempo de fim
  t_fim = micros();

  // Calcula a latência
  latencia = t_fim - t_inicio;

  // Imprime os resultados conforme o print
  Serial.print("Latencia do SHA-3 na CPU: ");
  Serial.print(latencia);
  Serial.println(" us");

  Serial.print("Hash de Saida: ");
  for (int i = 0; i < 32; i++) {
    if (hashResult[i] < 0x10) Serial.print("0");
    Serial.print(hashResult[i], HEX);
  }
  Serial.println();
  Serial.println("---------------------------------------------------");

  // Aguarda 2 segundos para o próximo teste
  delay(2000);
}
