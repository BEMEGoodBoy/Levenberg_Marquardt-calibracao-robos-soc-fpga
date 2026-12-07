# Implementação Embarcada do Algoritmo Levenberg-Marquardt para Calibração de Robôs Industriais Usando SoC FPGA

Este repositório contém a implementação de co-design hardware/software para a calibração cinemática de robôs industriais utilizando os algoritmos de otimização **Levenberg-Marquardt (LM)** e **Particle Swarm Optimization (PSO)** em uma plataforma **SoC FPGA**.

---

## 📋 Visão Geral do Projeto

A calibração cinemática busca minimizar o erro de posicionamento do efetuador final de manipuladores robóticos (como o **Fanuc LR Mate 200i**), ajustando os parâmetros geométricos reais do robô (convenção de Denavit-Hartenberg).

Para atingir alto desempenho e execução embarcada, o processamento foi particionado em duas camadas:
* **Hardware (PL - Programmable Logic):** Aceleração em VHDL do cálculo da cinemática direta, operações matriciais e funções trigonométricas (CORDIC) em ponto flutuante (32 bits).
* **Software (PS - Processing System):** Execução dos laços iterativos dos algoritmos **Levenberg-Marquardt** e **PSO** em Python, gerenciando o controle da otimização e a comunicação via barramento AXI com o acelerador em hardware.

---

## 📁 Estrutura do Repositório

```text
├── Hardware32/       # Códigos-fonte em VHDL (.vhd) da lógica programável (PL) e interfaces AXI
├── Software32/       # Scripts Python (.py) e notebooks Jupyter (.ipynb) com os algoritmos LM e PSO
├── Validacao32/      # Testbench VHDL e scripts Octave/MATLAB para validação numérica
├── Resultados/       # Diagramas da arquitetura, gráficos comparativos e relatórios do Vivado
└── README.md         # Documentação principal do projeto
```

---

## 🛠️ Tecnologias e Ferramentas Utilizadas

* **Linguagens:** VHDL (Hardware) e Python (Software)
* **Plataforma Alvo:** SoC FPGA (Kria KR260 / Zynq UltraScale+)
* **Ambiente de Desenvolvimento Hardware:** AMD Xilinx Vivado
* **Ambiente de Execução Software:** PYNQ / Jupyter Notebook (`numpy`, `pynq`)
* **Validação Numérica:** GNU Octave / MATLAB

---

## 🚀 Como Executar

### 1. Hardware (FPGA)
1. Abra o **AMD Xilinx Vivado** e crie um novo projeto selecionando a placa alvo.
2. Adicione os arquivos `.vhd` localizados em `Hardware32/`.
3. Realize a síntese, implementação e gere os arquivos `.bit` (bitstream) e `.hwh` (hardware handoff).

### 2. Validação e Simulação (`Validacao32/`)
1. Execute `GeradorTeste.m` no **GNU Octave** ou **MATLAB** para gerar os vetores de teste binários (`poses.txt` e `deltas.txt`).
2. Rode a simulação comportamental no **Vivado** utilizando `tb_Cinematica_550.vhd` para gerar `saida_vivado.txt`.
3. Execute `Comparador.m` para calcular as métricas de erro (RMSE) e gerar os gráficos comparativos entre software e hardware.

### 3. Software (SoC / PYNQ)
1. Transfira os arquivos `.bit`, `.hwh` e o conteúdo da pasta `Software32/` para a placa SoC.
2. Abra o ambiente **Jupyter Notebook** na placa.
3. Execute o script/notebook principal para carregar o overlay no FPGA e rodar a calibração via Levenberg-Marquardt ou PSO.



---

## 📊 Resultados e Arquitetura

### 🧪 Validação do Hardware via Testbench (Octave vs. Vivado — 550 Poses)

Comparação numérica da cinemática direta entre o modelo de referência em software (**GNU Octave**) e o hardware sintetizável (**VHDL / Vivado**) para um conjunto de **550 poses** (`0` ocorrências de Overflow/NaN/Inf):

| Categoria | Métrica | Valor Obtido |
| :--- | :--- | :---: |
| **Erro Médio por Eixo** | Erro Médio em X | `0,0053 mm` |
| | Erro Médio em Y | `0,5723 mm` |
| | Erro Médio em Z | `0,4975 mm` |
| **RMSE (Raiz do Erro Quadrático Médio)** | RMSE em X | `0,0144 mm` |
| | RMSE em Y | `0,6652 mm` |
| | RMSE em Z | `0,6216 mm` |
| | **RMSE Euclidiano Total** | **`0,9106 mm`** |
| **Estatísticas Euclidianas** | Erro Euclidiano Médio | `0,8500 mm` |
| | Erro Euclidiano Máximo | `1,5544 mm` |
| | Desvio Padrão do Erro ($\sigma$) | `0,3267 mm` |
| **Erro Relativo** | Erro Relativo Médio | `0,1435 %` |
| | Erro Relativo Máximo | `0,3307 %` |
| **Taxa de Precisão** | **Poses com Erro < 1,0 mm** | **`351 de 550 (63,82 %)`** |

#### Análise Gráfica do Erro e Espaço de Trabalho 3D
![Gráficos de Validação Hardware vs Software](Resultados/grafico_validacao_vivado.png)

#### Tempo de execução de uma pose (start/ready)
![Validação de Iterações](Resultados/26iterr.png)

---

### 🏗️ Arquitetura do Sistema (PS + PL)
![Arquitetura SoC FPGA](Resultados/Bloc_Desing.png)

### 📈 Convergência do Erro de Posicionamento (Levenberg-Marquardt e PSO)
![Gráfico de Erro de Calibração](Resultados/Comparacao.png)

---

### 💻 Consumo de Recursos do Hardware (Utilization)
![Consumo de Recursos FPGA](Resultados/Pasted%20image%20(11).png)
![Consumo de Recursos SoC-FPGA](Resultados/Pasted%20image%20(16).png)

---

### ⏱️ Análise Temporal (Setup e Hold Timing)
![Análise de Timing](Resultados/Pasted%20image%20(13).png)

---

### ⚡ Consumo de Potência (SW, HW e Total no Dispositivo)
![Análise de Potência](Resultados/Pasted%20image%20(14).png)

---

## 👤 Autor

**Bienvenido Esono Mengue Ebang**  
Engenharia Eletrônica — Universidade de Brasília (UnB / FCTE)
