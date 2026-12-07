# Cinemática Direta do Fanuc 200iC em FPGA — IP RTL (VHDL) para Kria KR260

IP em **VHDL puro** que calcula a posição do TCP (X, Y, Z) do robô Fanuc 200iC a partir de 6 ângulos de junta e 28 parâmetros de calibração, em **ponto flutuante IEEE-754 de 32 bits**, com FPU própria (soma/subtração, multiplicação e CORDIC de seno/cosseno). O IP foi desenvolvido para acelerar a **calibração cinemática do robô com Levenberg-Marquardt (LM) e PSO**. O PS controla o IP por **AXI4-Lite**; o IP lê as entradas e grava as saídas na DDR por **dois masters AXI4**, e o software roda em **Python no JupyterLab** da própria KR260.

| | |
|---|---|
| **Plataforma** | Xilinx Kria KR260 (Zynq UltraScale+), PYNQ |
| **Ferramentas** | Vivado 2024.2, GHDL (simulação), Octave/MATLAB (validação numérica), JupyterLab (software no PS) |
| **Linguagem** | VHDL (RTL) e Python (PS) |
| **Aritmética** | float32 (1 sinal + 8 expoente + 23 fração), FPU em VHDL |
| **Clock** | **180 MHz** |
| **Latência** | 2418 ciclos por pose = **13,4 µs** a 180 MHz |
| **Interfaces** | 1× AXI4-Lite slave, 2× AXI4 master (entrada e saída) |
| **Calibração** | Levenberg-Marquardt e PSO sobre 28 parâmetros |

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Modelo cinemático](#2-modelo-cinemático)
3. [Arquitetura de hardware](#3-arquitetura-de-hardware)
4. [Interface do IP](#4-interface-do-ip)
5. [Uso com PYNQ (Jupyter)](#5-uso-com-pynq-jupyter)
6. [Calibração com LM e PSO](#6-calibração-com-lm-e-pso)
7. [Metodologia de verificação](#7-metodologia-de-verificação)
8. [Problemas conhecidos e pontos a verificar](#8-problemas-conhecidos-e-pontos-a-verificar)
9. [Variante de 27 bits (experimental)](#9-variante-de-27-bits-experimental)
10. [Build no Vivado e diagnóstico](#10-build-no-vivado-e-diagnóstico)
11. [Estrutura do repositório](#11-estrutura-do-repositório)
12. [Roadmap](#12-roadmap)
13. [Referências](#13-referências)

---

## 1. Visão geral

A calibração cinemática do robô ajusta um vetor de 28 parâmetros para que as posições calculadas pela cinemática direta coincidam com as medidas de um laser tracker. Qualquer método de otimização (aqui, **LM** e **PSO**) precisa avaliar a cinemática direta para todas as poses medidas a cada passo. Este IP leva esse cálculo para a lógica programável.

O fluxo de uma execução é:

1. O software grava no IP os ponteiros (endereços físicos na DDR) dos três buffers: `theta`, `delta` e `saída`.
2. O software dá **START**.
3. O IP lê `delta` (28 floats) e `theta` (6 floats) da DDR, calcula e grava `X, Y, Z` (3 floats) na DDR.
4. O software lê o bit **DONE** do STATUS e consome o resultado.

Cada START processa **uma pose**. Para várias poses, o software repete o ciclo trocando os ponteiros (veja o exemplo na seção 5).

### Como o projeto foi desenvolvido

1. **Core de cálculo em VHDL** (matrizes, CORDIC, FPU, multiplicação de matrizes).
2. **Validação numérica no Octave/MATLAB:** a saída do testbench do core foi comparada com o modelo de software, **antes de criar a interface AXI**.
3. **Interface AXI PS-PL:** slave AXI4-Lite de controle e dois masters AXI4 para leitura e escrita na DDR.
4. **Software em Python no JupyterLab** (PYNQ) e calibração com LM e PSO.

---

## 2. Modelo cinemático

### Cadeia

```
T = A0 · A1 · A2 · A3 · A4 · A5 · A6 · A7        X = T[0][3]   Y = T[1][3]   Z = T[2][3]
```

| Matriz | Tipo | Parâmetros de entrada |
|---|---|---|
| **A0** | Full (6 parâmetros): base | δ0..δ5 |
| **A1** | Denavit-Hartenberg padrão | θ1, δ6, δ7 |
| **A2** | **Hayati** (evita singularidade em eixos paralelos) | θ2, δ8..δ11 |
| **A3..A6** | Denavit-Hartenberg padrão | θ3..θ6, δ12..δ26 |
| **A7** | Ferramenta: matriz fixa, só a translação em Z é calibrável | δ27 |

Unidades: **ângulos em graus** e **comprimentos em mm**. O IP converte graus para radianos internamente.

> O IP **não aplica offsets** aos ângulos de entrada. Os ângulos `θ` devem chegar já corrigidos pelo software (por exemplo, no modelo de calibração do 200iC: J2 − 90° e J3 + J2).

### Forma de cada matriz (3×4, linha a linha)

Com `cT, sT = cos, sin(Th)`, `cA, sA = cos, sin(alfa)`, `cB, sB = cos, sin(beta)`:

```
Padrão (Th, alfa, a, d):
  [ cT   -sT·cA    sT·sA    a·cT ]
  [ sT    cT·cA   -cT·sA    a·sT ]
  [ 0     sA        cA      d    ]

Hayati (Th, alfa, beta, a):
  [ cT·cB - sT·sA·sB   -sT·cA   cT·sB + sT·sA·cB   a·cT ]
  [ sT·cB + cT·sA·sB    cT·cA   sT·sB - cT·sA·cB   a·sT ]
  [ -cA·sB              sA      cA·cB              0    ]

Full (Th, alfa, beta, a, b, d):   R = Rz(Th) · Ry(beta) · Rx(alfa)
  [ cT·cB   cT·sB·sA - sT·cA   cT·sB·cA + sT·sA   a ]
  [ sT·cB   sT·sB·sA + cT·cA   sT·sB·cA - cT·sA   b ]
  [ -sB     cB·sA              cB·cA               d ]

A7 (fixa):
  [  0   1   0    0,082479      ]
  [ -1   0   0   -0,251255      ]
  [  0   0   1    142,757 + δ27 ]
```

O produto `T·Ai` é o produto homogêneo de matrizes 3×4: `R = R_T·R_Ai` e `p = R_T·p_Ai + p_T`.

### Mapa dos 28 parâmetros `delta[28]`

Os parâmetros são somados às constantes nominais dentro do IP (por exemplo, `a1 = 150 + δ6`). Com `δ = 0` o IP usa o modelo nominal.

| Índice | Matriz | Uso no cálculo |
|---|---|---|
| 0–5 | A0 | `Th0 = δ0`, `alfa0 = δ1`, `beta0 = δ2`, `a0 = δ3`, `b0 = δ4`, `d0 = δ5` |
| 6 | A1 | `a1 = 150 + δ6` |
| 7 | A1 | `alfa1 = −90 + δ7` (Th1 = θ1, d1 = 0) |
| 8 | A2 | `Th2 = θ2 + δ8` |
| 9 | A2 | `a2 = 250 + δ9` |
| 10 | A2 | `alfa2 = 180 + δ10` |
| 11 | A2 | `beta2 = δ11` |
| 12 | A3 | `Th3 = θ3 + δ12` |
| 13 | A3 | `d3 = δ13` |
| 14 | A3 | `a3 = 75 + δ14` |
| 15 | A3 | `alfa3 = −90 + δ15` |
| 16 | A4 | `Th4 = θ4 + δ16` |
| 17 | A4 | `d4 = −290 + δ17` |
| 18 | A4 | `a4 = δ18` |
| 19 | A4 | `alfa4 = 90 + δ19` |
| 20 | A5 | `Th5 = θ5 + δ20` |
| 21 | A5 | `d5 = δ21` |
| 22 | A5 | `a5 = δ22` |
| 23 | A5 | `alfa5 = −90 + δ23` |
| 24 | A6 | `d6 = −80 + δ24` (Th6 = θ6) |
| 25 | A6 | `a6 = δ25` |
| 26 | A6 | `alfa6 = 180 + δ26` |
| 27 | A7 | `z7 = 142,757 + δ27` |

### Modelo em software

[`cinematica_sw_ref.py`](cinematica_sw_ref.py) reproduz essa mesma conta em NumPy (float64 ou float32). Ele serve como referência independente em Python, além do modelo em Octave/MATLAB usado na validação do core:

```python
import numpy as np
from cinematica_sw_ref import cinematica

xyz = cinematica(theta=[10, 20, 30, 40, 50, 60], delta=np.zeros(28), dt=np.float64)
```

---

## 3. Arquitetura de hardware

### Visão do IP

```
                          ┌───────────────────── Cinematica_Fanuc_IP32 ─────────────────────┐
  PS (A53)                │                                                                 │
     │  AXI4-Lite         │  S_AXI_CTRL                                                     │
     ├───────────────────►│  CTRL · STATUS · PTR_THETA · PTR_DELTA · PTR_OUT                │
     │                    │      │                                                          │
     │                    │      ▼                                                          │
     │                    │  FSM do IP:  T_IDLE → T_READ → T_CALC → T_WRITE → T_IDLE        │
     │                    │                │         │         │                            │
     │   porta HP/HPC     │          M_AXI_IN    Cinematica_HW_Test    M_AXI_OUT            │
     │◄──────────────────►│       (lê δ e θ)        (adaptador)      (escreve X, Y, Z)      │
     │      da DDR        │                             │                                   │
     │                    │                             ▼                                   │
     │                    │                   CinematicaDireta_Top  (core de cálculo)       │
     │                    └─────────────────────────────────────────────────────────────────┘
```

- **`S_AXI_CTRL`**: slave AXI4-Lite com os registradores de controle (seção 4).
- **`M_AXI_IN`**: master AXI4 que lê da DDR. Faz duas rajadas INCR de 32 bits: `delta` (28 palavras) e depois `theta` (6 palavras).
- **`M_AXI_OUT`**: master AXI4 que grava `X, Y, Z` em uma rajada de 3 palavras.
- **FSM do IP** (no arquivo top): `T_IDLE → T_READ → T_CALC → T_WRITE`. O START do core é um **pulso de 1 ciclo**.
- **`Cinematica_HW_Test`**: adaptador que converte os vetores planos de 32 bits em arrays (`array_0_5`, `array_0_27`) para o core.

### Hierarquia do core

```
CinematicaDireta_Top      FSM: Idle → CallGera → WaitGera → (CallMult → WaitMult → NextMult) ×7 → Finalize
├─ GeraMatrizes           gera A0..A7: soma os δ às constantes nominais e chama cada Matriz*
│  ├─ MatrizFull              A0
│  ├─ MatrizPadrao_DevenitH   A1, A3, A4, A5, A6
│  └─ MatrizHayati            A2
│        (cada Matriz* tem seu cordic_sincos, multiplicadores e somadores)
└─ MulMatriz3x4           T ← T · Ai  (produto homogêneo 3×4)
```

Blocos aritméticos (ponto flutuante, todos como FSM com handshake `start`/`ready`):

| Arquivo | Função |
|---|---|
| `fpupack.vhd` | largura do formato (`FRAC_WIDTH`, `EXP_WIDTH`, `FP_WIDTH`) e constantes (π, ganho do CORDIC etc.) |
| `addsubfsm_v6.vhd` | soma e subtração FP |
| `multiplierfsm_v2.vhd` | multiplicação FP |
| `cordic_sincos.vhd` | seno e cosseno por CORDIC (24 iterações) |
| `decFP.vhd` | redução de argumento para o CORDIC (parte inteira/fracionária de `ângulo·2/π`) |
| `matriz_types_pkg.vhd` | tipos `array_0_5`, `array_0_27`, … e `DEG2RAD` |

### Desempenho

- **2418 ciclos por pose**, medido em simulação (não depende dos valores de entrada). A **180 MHz** isso dá **13,4 µs por pose**.
- Só o core, 550 poses levam 550 × 13,4 µs ≈ **7,4 ms** (sem contar o overhead do software por pose).
- No KR260, uma execução completa (escrita dos ponteiros, START, leitura da DDR, cálculo, escrita, polling) medida pelo Python levou **≈ 0,04 ms**. Essa medida foi feita nos testes de bancada com o PL a **100 MHz**, onde o core sozinho leva 24,2 µs.

---

## 4. Interface do IP

### Registradores AXI4-Lite

Endereço base de exemplo: `0xA0000000` (definido no Address Editor do Vivado).

| Offset | Nome | Acesso | Descrição |
|---|---|---|---|
| `0x00` | `CTRL` | RW | bit 0 = **START** (detectado por **borda**: escreva 0 e depois 1); bit 1 = **RESET** do core e da FSM do IP |
| `0x04` | `STATUS` | RO | veja abaixo |
| `0x08` | `PTR_THETA` | RW | endereço físico do buffer de θ (6 floats) |
| `0x0C` | `PTR_DELTA` | RW | endereço físico do buffer de δ (28 floats) |
| `0x10` | `PTR_OUT` | RW | endereço físico do buffer de saída (3 floats: X, Y, Z) |

**`STATUS`:**

| Bits | Significado |
|---|---|
| 0 | `DONE`: fica em 1 até o próximo START |
| 1 | `BUSY` |
| 5:4 | estado da FSM: `0` idle, `1` leitura, `2` cálculo, `3` escrita |
| 6, 7, 8 | pulsos de 1 ciclo (`rd_done`, `core_done`, `wr_done`), úteis só em depuração: o polling não os enxerga |

### Layout dos buffers na DDR

| Buffer | Conteúdo | Tamanho |
|---|---|---|
| `theta` | 6 × float32: θ1..θ6, em graus | 24 B |
| `delta` | 28 × float32: δ0..δ27 | 112 B |
| `saida` | 3 × float32: X, Y, Z, em mm | 12 B |

Regras dos buffers:

- Os endereços devem ser **físicos** e alinhados a 4 bytes.
- Uma rajada AXI **não pode cruzar uma fronteira de 4 KB**.
- O PS precisa de `flush()` antes do START e `invalidate()` depois do DONE, a não ser que o IP use a porta coerente HPC.

### Sequência de uso

```
1. escrever PTR_THETA, PTR_DELTA, PTR_OUT
2. CTRL = 0, depois CTRL = 1          (borda de subida dispara o cálculo)
3. ler STATUS até DONE = 1
4. CTRL = 0                           (prepara a próxima borda)
5. invalidate() e ler X, Y, Z
```

---

## 5. Uso com PYNQ (Jupyter)

O código de software roda no **JupyterLab da KR260**. Copie `design_1.bit` e `design_1.hwh` (mesmo nome) para a pasta do notebook. No Kria, descarregue o app padrão antes de carregar o overlay (`xmutil unloadapp`).

```python
import time
import numpy as np
from pynq import Overlay, allocate, MMIO

class FanucIP:
    CTRL, STATUS, PTR_THETA, PTR_DELTA, PTR_OUT = 0x00, 0x04, 0x08, 0x0C, 0x10

    def __init__(self, bitfile="design_1.bit"):
        self.ol = Overlay(bitfile)
        nome = [n for n in self.ol.ip_dict if "fanuc" in n.lower() or "cinematica" in n.lower()][0]
        info = self.ol.ip_dict[nome]
        self.mmio = MMIO(info["phys_addr"], info["addr_range"])
        self.theta = allocate(shape=(6,),  dtype=np.float32)
        self.delta = allocate(shape=(28,), dtype=np.float32)
        self.saida = allocate(shape=(3,),  dtype=np.float32)
        self.mmio.write(self.PTR_THETA, self.theta.physical_address)
        self.mmio.write(self.PTR_DELTA, self.delta.physical_address)
        self.mmio.write(self.PTR_OUT,   self.saida.physical_address)

    def reset(self):
        self.mmio.write(self.CTRL, 2); time.sleep(0.01); self.mmio.write(self.CTRL, 0)

    def run(self, theta, delta, timeout=1.0):
        self.theta[:] = theta; self.delta[:] = delta; self.saida[:] = np.nan
        for b in (self.theta, self.delta, self.saida):
            b.flush()
        self.mmio.write(self.CTRL, 0)          # START é por borda
        self.mmio.write(self.CTRL, 1)
        t0 = time.time()
        while not (self.mmio.read(self.STATUS) & 1):
            if time.time() - t0 > timeout:
                self.reset()
                raise TimeoutError(f"IP travou, STATUS = 0x{self.mmio.read(self.STATUS):08X}")
        self.mmio.write(self.CTRL, 0)
        self.saida.invalidate()
        return np.array(self.saida)

    def close(self):
        for b in (self.theta, self.delta, self.saida):
            b.freebuffer()

ip  = FanucIP()
xyz = ip.run(theta=[10, 20, 30, 40, 50, 60], delta=np.zeros(28))
print(xyz)        # esperado: [633.3956  223.13808 -476.5874 ]
```

### Várias poses (exemplo, não medido)

Como cada START processa uma pose, o software troca os ponteiros a cada pose. Cada pose usa um **passo de 32 bytes** em `theta` e **16 bytes** em `saida`. Esse preenchimento evita que uma rajada cruze a fronteira de 4 KB, o que aconteceria com passos de 24 e 12 bytes.

```python
def run_batch(ip, thetas, delta):            # thetas: (N, 6)
    N = len(thetas)
    th  = allocate(shape=(N * 8,), dtype=np.float32)   # 8 floats = 32 B por pose
    out = allocate(shape=(N * 4,), dtype=np.float32)   # 4 floats = 16 B por pose
    th[:] = 0; th.reshape(N, 8)[:, :6] = thetas; th.flush()
    ip.delta[:] = delta; ip.delta.flush()
    for i in range(N):
        ip.mmio.write(ip.PTR_THETA, th.physical_address  + 32 * i)
        ip.mmio.write(ip.PTR_OUT,   out.physical_address + 16 * i)
        ip.mmio.write(ip.CTRL, 0); ip.mmio.write(ip.CTRL, 1)
        while not (ip.mmio.read(ip.STATUS) & 1): pass
    ip.mmio.write(ip.CTRL, 0)
    out.invalidate()
    return np.array(out).reshape(N, 4)[:, :3]
```

---

## 6. Calibração com LM e PSO

O IP é o avaliador da cinemática direta para os dois otimizadores, que ficam no PS (Python). Os dados de calibração são as posições medidas pelo laser tracker (550 poses no conjunto de dados do projeto).

| | **Levenberg-Marquardt (LM)** | **PSO** |
|---|---|---|
| **Tipo** | local, baseado em gradiente | global, baseado em população |
| **Formulação** | mínimos quadrados sobre os resíduos `(mx−X, my−Y, mz−Z)` de todas as poses | minimiza o erro médio euclidiano entre medido e calculado |
| **Uso da FK** | Jacobiana por diferenças finitas: **29 avaliações** do conjunto de poses por iteração (1 + 28 perturbações) | 1 avaliação do conjunto de poses por partícula e por iteração |
| **Ponto de partida** | modelo nominal (`δ = 0`) ou o resultado do PSO | partículas em torno de `δ = 0`, limitadas por tolerâncias físicas |

### Configuração do PSO

- **Limites por tipo de parâmetro:** ±3° nos parâmetros angulares e ±5 mm nos lineares (tolerâncias realistas de montagem).
- **Inicialização gaussiana** centrada em `δ = 0` com σ = 10% do limite, em vez de uniforme (as partículas começam perto do modelo nominal).
- **Fator de constrição de Clerc** (c1 = c2 = 2,05), com 80 partículas e 800 iterações.

### Combinação dos dois métodos

O PSO explora o espaço de parâmetros sem precisar de gradiente. O LM refina localmente a partir de uma boa solução inicial e converge em poucas iterações. Os dois usam a mesma função de avaliação, então o mesmo IP atende a ambos.

### Custo computacional de cada método (estimativa só do core a 180 MHz)

| Método | Avaliações da FK | Tempo no core |
|---|---|---|
| PSO (80 partículas × 800 iterações × 550 poses) | 35,2 milhões | ≈ **7,9 min** |
| LM, por iteração (29 × 550 poses) | 15 950 | ≈ **0,21 s** |

Esses números não incluem o overhead do software por START. Como o IP processa **uma pose por START**, esse overhead tende a dominar (veja [8.4](#84-pontos-a-verificar) e o [Roadmap](#12-roadmap)).

### Resultados da calibração

_(preencher com os resultados do projeto)_

| | Erro inicial (δ = 0) | Erro final | Nº de avaliações | Tempo |
|---|---|---|---|---|
| PSO | | | | |
| LM | | | | |
| PSO → LM | | | | |

---

## 7. Metodologia de verificação

A verificação foi feita em camadas, da mais próxima do RTL até o sistema completo na placa.

### 7.1 Validação numérica no Octave/MATLAB (antes do AXI)

A saída do testbench do core (X, Y, Z) foi comparada com o modelo numérico em Octave/MATLAB para as mesmas entradas θ e δ. Essa etapa garantiu que o cálculo em hardware estava correto **antes** de se criar a interface AXI para a comunicação PS-PL.

_(inserir aqui o erro máximo e o erro médio obtidos nessa comparação, no conjunto de poses usado)_

### 7.2 Simulação do core (GHDL)

O testbench [`sim/tb_cinematica_ref.vhd`](sim/tb_cinematica_ref.vhd) roda 4 casos com START de 1 ciclo e imprime X, Y, Z em hexadecimal. O período do clock no testbench é 10 ns, e a contagem de ciclos não depende da frequência.

```bash
ghdl -a --std=93c -fsynopsys -fexplicit -frelaxed \
     fpupack.vhd matriz_types_pkg.vhd addsubfsm_v6.vhd multiplierfsm_v2.vhd decFP.vhd \
     cordic_sincos.vhd MatrizFull.vhd MatrizPadrao_DevenitH.vhd MatrizHayati.vhd \
     GeraMatrizes.vhd MulMatriz3x4.vhd CinematicaDireta_Top.vhd sim/tb_cinematica_ref.vhd
ghdl -e --std=93c -fsynopsys -fexplicit -frelaxed tb_cinematica_ref
ghdl -r --std=93c -fsynopsys -fexplicit -frelaxed tb_cinematica_ref --stop-time=1ms
```

Resultados de referência (todos em 2418 ciclos):

| Caso | θ (graus) | δ | X, Y, Z (hex) | X, Y, Z (mm) |
|---|---|---|---|---|
| A | 0, 0, 0, 0, 0, 0 | 0 | `43ED8A8E` `3E700D20` `C4003055` | 475,0825 · 0,2344 · −512,7552 |
| B | 10, 20, 30, 40, 50, 60 | 0 | `441E5952` `435F2359` `C3EE4B30` | 633,3956 · 223,1381 · −476,5874 |
| C | 10, 20, 30, 40, 50, 60 | 0,1 em todos | `441E2BF9` `43621061` `C3EE0990` | 632,6871 · 226,0640 · −476,0747 |
| D | 0, −90, 0, 0, 0, 0 | 0 | `4425AF62` `3E8B889C` `43A28D83` | 662,7404 · 0,2725 · 325,1056 |

### 7.3 Hardware (KR260)

Os 4 casos acima, executados no IP pela interface AXI, deram **resultado idêntico bit a bit** ao da simulação. Vinte execuções seguidas do caso C deram o mesmo resultado, e o STATUS final voltou a `done=1 busy=0`. Essa bateria foi executada nos testes de bancada com o PL a 100 MHz; o bitstream final opera a **180 MHz**, e vale repetir o mesmo notebook nessa frequência.

### 7.4 Comparação com o modelo em Python (float64)

Diferença absoluta máxima entre o hardware (float32) e `cinematica_sw_ref.py` em float64:

| Caso | Erro máx. (mm) |
|---|---|
| A | 0,017 |
| B | 0,031 |
| D | 0,023 |

Para conferir os 28 parâmetros, cada δᵢ foi perturbado individualmente em 1,0 (com θ = 10..60). O efeito no hardware ficou **dentro de 0,04 mm do efeito previsto pelo modelo para todos os 28 parâmetros**. O mapeamento da seção 2 está, portanto, consistente com o RTL.

> **Atenção ao caso C:** com δ = 0,1 em todos os parâmetros, o erro contra o modelo é de **2,6 mm** por causa do atalho do CORDIC descrito em [8.2](#82-cordic-zera-ângulos-pequenos). Com a correção sugerida, o erro cai para 0,23 mm.

---

## 8. Problemas conhecidos e pontos a verificar

### 8.1 `decFP`: `ready` nunca subia (corrigido)

No estado `output` do `decFP.vhd`, o `ready` era mantido em `'0'`. Esse estado é usado quando o argumento do CORDIC tem módulo menor que 1,0 (ângulo menor que 90°) ou muito grande. Nesses casos o CORDIC esperava para sempre, e o IP ficava preso com `STATUS = 0x22` (`busy`, `estado = 2`). Correção:

```vhdl
when output =>
    ready <= '1';        -- antes: '0'
    state <= waiting;
```

### 8.2 CORDIC zera ângulos pequenos

Em `cordic_sincos.vhd`, ângulos com expoente ≤ `bias_MIN` (|ângulo| menor que cerca de **0,11°**) retornam `sin = 0` e `cos = 1`. Isso afeta a calibração de duas formas:

- Para os parâmetros cujo ângulo é **só o δ** (δ0, δ1, δ2 e δ11), variações menores que ~0,11° **não têm nenhum efeito** em X, Y, Z (erro de até ~1 mm a 600 mm de braço).
- No **LM**, um passo de diferenças finitas pequeno (menor que ~0,1°) gera **colunas nulas na Jacobiana** para esses parâmetros, e o algoritmo não consegue atualizá-los. No PSO, o efeito é uma região plana da função objetivo.

Sugestão, validada em simulação: baixar o limiar do atalho.

```vhdl
-- antes:  if Ain(FP_WIDTH-2 DOWNTO FRAC_WIDTH) <= bias_MIN then
if Ain(FP_WIDTH-2 DOWNTO FRAC_WIDTH) <= "01101011" then      -- ~ 2^-20 rad
```

Com essa troca, o caso C passa a ter erro máximo de 0,23 mm contra o modelo (antes 2,6 mm), e os casos A, B e D não mudam. Sem a correção, use passos de diferenças finitas de pelo menos ~0,2° para os parâmetros angulares.

### 8.3 Precisão aritmética

Contra o modelo em float64, o hardware tem diferenças da ordem de **0,03 mm** em posições de ~600 mm. Para calibração com precisão sub-milimétrica isso é aceitável, mas vale monitorar.

### 8.4 Pontos a verificar

- **Unidade das constantes da ferramenta.** `C_A7_T0 = 0,082479` e `C_A7_T1 = −0,251255` (em `GeraMatrizes.vhd`) parecem estar em **metros**, enquanto todo o resto do modelo está em **mm**. Se a ferramenta deveria ter 82,479 mm e −251,255 mm, essas duas constantes estão 1000× menores. Confirme com o modelo nominal.
- **Uma pose por START.** O laço sobre as poses está no software. No PSO completo, o overhead por START (≈ 0,04 ms medidos) em 35,2 milhões de avaliações dá ≈ 23 min, contra ≈ 7,9 min só de core.
- **Sem interrupção e sem AXI-Stream.** O fim do cálculo é detectado por polling do STATUS.
- **`CTRL.RESET` não reinicia os masters.** Ele reinicia só o core e a FSM do IP. Se uma transação AXI travar, só o `aresetn` destrava.
- **Coerência de cache.** Sem `flush()`/`invalidate()` (ou sem HPC) o IP lê dados velhos e o PS lê resultados velhos.
- **Timing a 180 MHz.** Confirme no relatório de implementação que o WNS é não negativo nessa frequência.

---

## 9. Variante de 27 bits (experimental)

O código é parametrizado por `FRAC_WIDTH` e `EXP_WIDTH`. A variante de 27 bits usa **1 sinal + 8 expoente + 18 fração**: o mesmo alcance dinâmico do float32 (bias 127) com 5 bits a menos de mantissa. Não houve síntese, então **não há medida de área, e os resultados abaixo vêm só de simulação**.

Os arquivos já alterados estão em [`fp27/`](fp27). Eles devem ser usados no lugar dos originais de mesmo nome:

| Arquivo | Alteração |
|---|---|
| `fpupack.vhd` | `FRAC_WIDTH := 18`; todos os literais de 32 bits (π, 2/π, ganho do CORDIC, `Inf`, `NaN`…) convertidos para 27 bits; `OneM` com 19 bits |
| `cordic_sincos.vhd` | tabela `MEM` de arctan com 27 entradas de 27 bits |
| `matriz_types_pkg.vhd` | `DEG2RAD` em 27 bits |
| `GeraMatrizes.vhd` | constantes nominais (`C_90`, `C_M90`, `C_180`, `C_150`, `C_250`, `C_75`, `C_M290`, `C_M80`, `C_UM`, `C_M_UM`, `C_A7_T0..T2`) em 27 bits |
| `Cinematica_HW_Test.vhd` | **adaptador**: a interface externa continua em 32 bits |

Os demais arquivos (somador, multiplicador, `decFP`, `MatrizFull`, `MatrizHayati`, `MatrizPadrao_DevenitH`, `MulMatriz3x4`, `CinematicaDireta_Top` e todo o AXI) **não mudam**. Como a memória e o AXI continuam em float32, o software também não muda. O adaptador pega os **27 bits mais significativos** de cada palavra de entrada (trunca a fração) e preenche os 5 bits baixos da saída com zero.

Resultado em simulação (2418 ciclos, igual à versão de 32 bits):

| Caso | X, Y, Z (27 bits, mm) | Erro máx. contra float64 |
|---|---|---|
| A | 475,0820 · 0,2709 · −512,7344 | 0,021 mm |
| B | 633,3691 · 223,1821 · −476,5557 | 0,056 mm |
| D | 662,7422 · 0,2434 · 325,0596 | 0,023 mm |

Como o CORDIC continua com 23 iterações, vale reduzi-las para cerca de 18 e medir o ganho de latência.

---

## 10. Build no Vivado e diagnóstico

### Build

1. Adicione ao projeto todos os `.vhd` do core, o `Cinematica_Fanuc_IP32.vhd` (top do IP) e os três módulos AXI (`S_AXI_CTRL`, `M_AXI_IN`, `M_AXI_OUT`).
2. No block design, coloque o IP e ligue:
   - `s_axi_ctrl` ao interconnect a partir do `zynq_ultra_ps_e` (porta mestre do PS);
   - `m_axi_in` e `m_axi_out` a uma porta escrava HP ou HPC do PS (`S_AXI_HP0_FPD` ou `S_AXI_HPC0_FPD`);
   - **os três clocks (`s_axi_ctrl_aclk`, `m_axi_in_aclk`, `m_axi_out_aclk`) no mesmo clock**, configurado em **180 MHz**, e o reset correspondente.
3. No *Address Editor*, atribua o endereço do slave e o espaço da DDR para os masters.
4. *Validate Design*, *Create HDL Wrapper*, síntese, implementação e confira o **timing summary** (WNS ≥ 0 a 180 MHz) antes do *Generate Bitstream*.
5. Exporte `design_1.bit` e `design_1.hwh` com o mesmo nome base.

### Diagnóstico pelo STATUS

| Sintoma | Causa provável |
|---|---|
| `TimeoutError` com `estado = 1` | leitura travada: handshake do `ARVALID`, clock ou endereço do `m_axi_in` |
| `TimeoutError` com `estado = 2` | o core não gerou `done`: veja [8.1](#81-decfp-ready-nunca-subia-corrigido) e [8.2](#82-cordic-zera-ângulos-pequenos) |
| `TimeoutError` com `estado = 3` | escrita travada: handshake do `AWVALID` ou ligação do `m_axi_out` |
| `done = 1` mas X, Y, Z em `nan` | a escrita não chegou à DDR: confira o endereço do master e o `flush`/`invalidate` |
| X, Y, Z zerados com entradas reais | a leitura não trouxe os dados ou os ponteiros estão errados |
| execuções consecutivas diferentes | START do core mantido em 1 (deve ser pulso de 1 ciclo) |
| erro ao carregar o `Overlay` | descarregue o app padrão do Kria com `xmutil unloadapp` |

---

## 11. Estrutura do repositório

```
.
├── README.md
├── rtl/
│   ├── Cinematica_Fanuc_IP32.vhd                           # top do IP (FSM + instâncias)
│   ├── Cinematica_Fanuc_IP32_slave_lite_v1_0_S_AXI_CTRL.vhd
│   ├── Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_IN.vhd
│   ├── Cinematica_Fanuc_IP32_master_full_v1_0_M_AXI_OUT.vhd
│   ├── Cinematica_HW_Test.vhd                              # adaptador vetores planos → arrays
│   ├── CinematicaDireta_Top.vhd                            # core
│   ├── GeraMatrizes.vhd
│   ├── MatrizFull.vhd · MatrizPadrao_DevenitH.vhd · MatrizHayati.vhd
│   ├── MulMatriz3x4.vhd
│   ├── cordic_sincos.vhd · decFP.vhd · addsubfsm_v6.vhd · multiplierfsm_v2.vhd
│   └── fpupack.vhd · matriz_types_pkg.vhd · entities.vhd
├── fp27/                                                    # variante de 27 bits (5 arquivos)
├── sim/
│   └── tb_cinematica_ref.vhd                               # testbench com 4 vetores de referência
├── validacao/                                              # scripts Octave/MATLAB (HW vs SW)
├── sw/
│   └── cinematica_sw_ref.py                                # modelo em software (float64/float32)
└── notebooks/                                              # Jupyter: teste do IP, PSO e LM
```

---

## 12. Roadmap

- [ ] Corrigir o atalho de ângulos pequenos no CORDIC ([8.2](#82-cordic-zera-ângulos-pequenos)) e confirmar as constantes da ferramenta ([8.4](#84-pontos-a-verificar)).
- [ ] Laço sobre `num_poses` dentro do IP (leitura e escrita em rajada), eliminando o overhead por pose. É o maior ganho esperado para o PSO e para a Jacobiana do LM.
- [ ] Mais de uma instância do core em paralelo, para processar várias poses ao mesmo tempo.
- [ ] Porta de **interrupção** (`irq`) no fim do cálculo, no lugar do polling.
- [ ] Variante com **3 AXI-Stream master** (X, Y, Z) para uso com AXI DMA.
- [ ] Sintetizar a variante de 27 bits e medir área e frequência.
- [ ] Script de regressão (GHDL + comparação com o modelo em Octave/MATLAB e Python) para rodar a cada mudança no RTL.
- [ ] Relatório de utilização (LUT, FF, DSP, BRAM) e de potência do IP isolado.
- [ ] Medir o ganho real do PSO e do LM com o IP contra a CPU.

---

## 13. Referências

- Hayati, S.; Mirmirani, M. (1985). *Improving the absolute positioning accuracy of robot manipulators.* Journal of Robotic Systems.
- Levenberg, K. (1944). *A method for the solution of certain non-linear problems in least squares.* Quarterly of Applied Mathematics.
- Marquardt, D. W. (1963). *An algorithm for least-squares estimation of nonlinear parameters.* Journal of the Society for Industrial and Applied Mathematics.
- Clerc, M. (2006). *Particle Swarm Optimization.* ISTE.
- [PYNQ Documentation](https://pynq.readthedocs.io/)
- [Kria KR260 Robotics Starter Kit](https://www.amd.com/en/products/system-on-modules/kria/k26/kr260-robotics-starter-kit.html)
- [GHDL](https://ghdl.github.io/ghdl/)

---

**Autor:** Bienvenido Esono Mengue Ebang · Engenharia Eletrônica, Universidade de Brasília (UnB)
**Plataforma:** Xilinx Kria KR260 · **Ferramentas:** Vivado 2024.2, PYNQ/JupyterLab, GHDL, Octave/MATLAB