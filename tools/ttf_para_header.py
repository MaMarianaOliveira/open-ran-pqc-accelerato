# inverter.py - O "tradutor" para a FPGA do Vidor
def reverse_bits(b):
    return int('{:08b}'.format(b)[::-1], 2)

input_file = "PQC_Accelerator.ttf"
output_file = "FPGA_Bitstream.h"

try:
    with open(input_file, "rb") as f:
        data = f.read()

    # Inverte os bits de cada byte (o segredo da Cyclone 10 LP)
    reversed_data = [reverse_bits(b) for b in data]

    with open(output_file, "w") as f:
        f.write("const unsigned char app[] = {\n")
        # Escreve os bytes formatados para o C++
        for i, b in enumerate(reversed_data):
            f.write(f"0x{b:02X}, ")
            if (i + 1) % 12 == 0:
                f.write("\n")
        f.write("\n};")
    
    print(f"Sucesso! O arquivo {output_file} foi gerado.")
except FileNotFoundError:
    print("Erro: O arquivo PQC_Accelerator.ttf nao foi encontrado na pasta.")