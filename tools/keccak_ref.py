"""Modelo de referência (gabarito) do núcleo simplificado keccak.v.

Reproduz, bit a bit, as duas etapas implementadas em Verilog:
  st_theta = state_in ^ {state_in[239:0], state_in[255:240]}   (rotação de 16 bits)
  st_chi   = st_theta ^ (~{st_theta[239:0], st_theta[255:240]} & {st_theta[223:0], st_theta[255:224]})

Uso: python3 keccak_ref.py
Imprime as saídas esperadas para os três estímulos do testbench tb_keccak.v.
"""

MASK = (1 << 256) - 1


def rot(x: int, k: int) -> int:
    """Equivale à concatenação Verilog {x[255-k:0], x[255:256-k]}."""
    return ((x << k) | (x >> (256 - k))) & MASK


def keccak_simplificado(state_in: int) -> int:
    st_theta = state_in ^ rot(state_in, 16)
    st_chi = st_theta ^ ((~rot(st_theta, 16) & MASK) & rot(st_theta, 32))
    return st_chi


if __name__ == "__main__":
    teste = int("ABCDEF1234567890" * 4, 16)
    estimulos = [
        ("vetor nulo", 0),
        ("valor hexadecimal", teste),
        ("complemento", (~teste) & MASK),
    ]
    for nome, entrada in estimulos:
        saida = keccak_simplificado(entrada)
        print(f"{nome}")
        print(f"  entrada: 0x{entrada:064X}")
        print(f"  saída  : 0x{saida:064X}")
        print(f"  saída (12 bits mais significativos): {saida >> 244:012b}")
