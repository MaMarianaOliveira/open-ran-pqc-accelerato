#include <FPGA.h>           
#include "FPGA_Bitstream.h" 

#define LED_PIN LED_BUILTIN // LED integrado para monitoramento visual

void setup() {
  pinMode(LED_PIN, OUTPUT);
  
  // Inicializa a porta USB nativa da MKR Vidor 4000
  Serial.begin(115200); 
  
  // Aguarda até 3 segundos para você abrir o Monitor Serial no PC antes de começar
  // Se não abrir, o código continua rodando mesmo assim
  unsigned long startWait = millis();
  while (!Serial && (millis() - startWait < 3000)) {
    digitalWrite(LED_PIN, HIGH); delay(50);
    digitalWrite(LED_PIN, LOW);  delay(50);
  }

  Serial.println("\n>>> PQC ACCEL: MODO AUTO-SUFICIENTE <<<");
  Serial.println("Inicializando a FPGA com o Bitstream interno...");

  // Configura a interface JTAG interna: 32 bits de largura, 16 registradores
  if (!FPGA.begin(32, 16)) { 
    Serial.println("Erro Crítico: Falha ao inicializar a FPGA.");
    while (1) {
      // Pisca o LED em padrão de erro (muito rápido) se a FPGA falhar
      digitalWrite(LED_PIN, HIGH); delay(100);
      digitalWrite(LED_PIN, LOW);  delay(100);
    }
  }

  Serial.println("FPGA carregada com sucesso!");
  Serial.println("Hardware pronto. Meta O-RAN: <250us\n");
}

void loop() {
  // Pisca o LED rapidamente no início do ciclo para mostrar que o loop está ativo
  digitalWrite(LED_PIN, HIGH);
  delay(50);
  digitalWrite(LED_PIN, LOW);

  static unsigned long lastCheck = 0;
  if (millis() - lastCheck > 3000) { // Teste a cada 3 segundos
    
    uint32_t payload = 0x12345678; // Bloco de dados de teste para o Keccak
    unsigned long t_inicio, t_fim;

    // --- BLOCO DE ALTA PERFORMANCE (CRÍTICO) ---
    noInterrupts(); // Desliga interrupções do SAMD21 para eliminar o jitter
    
    t_inicio = micros(); 
    FPGA.write(0, payload);       // Envia o bloco para o registrador 0 da FPGA
    uint32_t hash = FPGA.read(0); // Lê o resultado de volta instantaneamente
    t_fim = micros(); 
    
    interrupts();   // Devolve o controle das interrupções ao microcontrolador
    // --------------------------------------------

    unsigned long latencia = t_fim - t_inicio;

    // Exibe os dados diretamente na tela do seu computador
    Serial.print("[Vidor 4000] DATA: 0x");
    Serial.print(payload, HEX);
    Serial.print(" | LATENCIA: ");
    Serial.print(latencia);
    Serial.print(" us | STATUS: ");

    if (latencia <= 250) {
      Serial.println("CONFORME O-RAN ✅");
    } else {
      Serial.println("OVERHEAD DE COMUNICAÇÃO ⚠️");
    }
    
    lastCheck = millis();
  }
  
  delay(1000); // Aguarda um segundo antes de piscar o LED de atividade novamente
}
